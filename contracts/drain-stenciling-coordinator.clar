;; Municipal Storm Drain Stenciling Coordinator
;; Manages stormwater education through drain marking events, volunteer coordination, and drain tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-event-full (err u104))
(define-constant err-event-completed (err u105))
(define-constant err-invalid-input (err u106))
(define-constant err-already-registered (err u107))

;; Data Variables
(define-data-var event-id-nonce uint u0)
(define-data-var volunteer-id-nonce uint u0)
(define-data-var drain-id-nonce uint u0)
(define-data-var total-drains-marked uint u0)
(define-data-var total-volunteer-hours uint u0)

;; Data Maps

;; Event Storage
(define-map events
  { event-id: uint }
  {
    date: uint,
    location: (string-ascii 100),
    coordinator: principal,
    max-volunteers: uint,
    registered-count: uint,
    completed: bool,
    drains-marked: uint,
    created-at: uint
  }
)

;; Event Volunteer Registration
(define-map event-registrations
  { event-id: uint, volunteer-id: uint }
  {
    registered-at: uint,
    attended: bool,
    hours-contributed: uint
  }
)

;; Volunteer Profiles
(define-map volunteers
  { volunteer-id: uint }
  {
    name: (string-ascii 50),
    email: (string-ascii 100),
    phone: (string-ascii 20),
    wallet: principal,
    total-events: uint,
    total-hours: uint,
    total-drains: uint,
    certification-level: uint,
    registered-at: uint,
    active: bool
  }
)

;; Volunteer Wallet to ID mapping
(define-map volunteer-wallets
  { wallet: principal }
  { volunteer-id: uint }
)

;; Stenciled Drains
(define-map stenciled-drains
  { drain-id: uint }
  {
    location: (string-ascii 100),
    coordinates: (string-ascii 50),
    event-id: uint,
    volunteer-id: uint,
    stenciled-date: uint,
    status: (string-ascii 20),
    verified: bool,
    last-inspection: uint
  }
)

;; Educational Impact Tracking
(define-map educational-metrics
  { metric-id: uint }
  {
    materials-distributed: uint,
    community-reach: uint,
    awareness-score: uint,
    period: uint
  }
)

;; Public Functions

;; Create a new stenciling event
(define-public (create-event (date uint) (location (string-ascii 100)) (coordinator principal) (max-volunteers uint))
  (let
    (
      (new-event-id (+ (var-get event-id-nonce) u1))
    )
    (asserts! (> max-volunteers u0) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    (map-set events
      { event-id: new-event-id }
      {
        date: date,
        location: location,
        coordinator: coordinator,
        max-volunteers: max-volunteers,
        registered-count: u0,
        completed: false,
        drains-marked: u0,
        created-at: block-height
      }
    )
    (var-set event-id-nonce new-event-id)
    (ok new-event-id)
  )
)

;; Register a new volunteer
(define-public (register-volunteer (name (string-ascii 50)) (email (string-ascii 100)) (phone (string-ascii 20)))
  (let
    (
      (new-volunteer-id (+ (var-get volunteer-id-nonce) u1))
      (existing (map-get? volunteer-wallets { wallet: tx-sender }))
    )
    (asserts! (is-none existing) err-already-registered)
    (asserts! (> (len name) u0) err-invalid-input)
    (map-set volunteers
      { volunteer-id: new-volunteer-id }
      {
        name: name,
        email: email,
        phone: phone,
        wallet: tx-sender,
        total-events: u0,
        total-hours: u0,
        total-drains: u0,
        certification-level: u1,
        registered-at: block-height,
        active: true
      }
    )
    (map-set volunteer-wallets
      { wallet: tx-sender }
      { volunteer-id: new-volunteer-id }
    )
    (var-set volunteer-id-nonce new-volunteer-id)
    (ok new-volunteer-id)
  )
)

;; Register volunteer for an event
(define-public (register-for-event (event-id uint) (volunteer-id uint))
  (let
    (
      (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
      (volunteer (unwrap! (map-get? volunteers { volunteer-id: volunteer-id }) err-not-found))
      (existing-registration (map-get? event-registrations { event-id: event-id, volunteer-id: volunteer-id }))
    )
    (asserts! (is-eq (get wallet volunteer) tx-sender) err-unauthorized)
    (asserts! (not (get completed event)) err-event-completed)
    (asserts! (< (get registered-count event) (get max-volunteers event)) err-event-full)
    (asserts! (is-none existing-registration) err-already-exists)
    (map-set event-registrations
      { event-id: event-id, volunteer-id: volunteer-id }
      {
        registered-at: block-height,
        attended: false,
        hours-contributed: u0
      }
    )
    (map-set events
      { event-id: event-id }
      (merge event { registered-count: (+ (get registered-count event) u1) })
    )
    (ok true)
  )
)

;; Mark event as completed
(define-public (complete-event (event-id uint) (drains-marked uint))
  (let
    (
      (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
    )
    (asserts! (is-eq (get coordinator event) tx-sender) err-unauthorized)
    (asserts! (not (get completed event)) err-event-completed)
    (map-set events
      { event-id: event-id }
      (merge event {
        completed: true,
        drains-marked: drains-marked
      })
    )
    (var-set total-drains-marked (+ (var-get total-drains-marked) drains-marked))
    (ok true)
  )
)

;; Log a stenciled drain
(define-public (log-stenciled-drain (event-id uint) (coordinates (string-ascii 50)) (volunteer-id uint) (stenciled-date uint))
  (let
    (
      (new-drain-id (+ (var-get drain-id-nonce) u1))
      (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
      (volunteer (unwrap! (map-get? volunteers { volunteer-id: volunteer-id }) err-not-found))
    )
    (asserts! (> (len coordinates) u0) err-invalid-input)
    (map-set stenciled-drains
      { drain-id: new-drain-id }
      {
        location: (get location event),
        coordinates: coordinates,
        event-id: event-id,
        volunteer-id: volunteer-id,
        stenciled-date: stenciled-date,
        status: "stenciled",
        verified: false,
        last-inspection: block-height
      }
    )
    (map-set volunteers
      { volunteer-id: volunteer-id }
      (merge volunteer {
        total-drains: (+ (get total-drains volunteer) u1)
      })
    )
    (var-set drain-id-nonce new-drain-id)
    (ok new-drain-id)
  )
)

;; Record volunteer attendance and hours
(define-public (record-attendance (event-id uint) (volunteer-id uint) (hours uint))
  (let
    (
      (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
      (volunteer (unwrap! (map-get? volunteers { volunteer-id: volunteer-id }) err-not-found))
      (registration (unwrap! (map-get? event-registrations { event-id: event-id, volunteer-id: volunteer-id }) err-not-found))
    )
    (asserts! (is-eq (get coordinator event) tx-sender) err-unauthorized)
    (map-set event-registrations
      { event-id: event-id, volunteer-id: volunteer-id }
      (merge registration {
        attended: true,
        hours-contributed: hours
      })
    )
    (map-set volunteers
      { volunteer-id: volunteer-id }
      (merge volunteer {
        total-hours: (+ (get total-hours volunteer) hours),
        total-events: (+ (get total-events volunteer) u1)
      })
    )
    (var-set total-volunteer-hours (+ (var-get total-volunteer-hours) hours))
    (ok true)
  )
)

;; Update drain status
(define-public (update-drain-status (drain-id uint) (new-status (string-ascii 20)) (verified bool))
  (let
    (
      (drain (unwrap! (map-get? stenciled-drains { drain-id: drain-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set stenciled-drains
      { drain-id: drain-id }
      (merge drain {
        status: new-status,
        verified: verified,
        last-inspection: block-height
      })
    )
    (ok true)
  )
)

;; Update volunteer certification level
(define-public (update-certification (volunteer-id uint) (new-level uint))
  (let
    (
      (volunteer (unwrap! (map-get? volunteers { volunteer-id: volunteer-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set volunteers
      { volunteer-id: volunteer-id }
      (merge volunteer { certification-level: new-level })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get event details
(define-read-only (get-event (event-id uint))
  (map-get? events { event-id: event-id })
)

;; Get volunteer details
(define-read-only (get-volunteer (volunteer-id uint))
  (map-get? volunteers { volunteer-id: volunteer-id })
)

;; Get volunteer ID by wallet
(define-read-only (get-volunteer-by-wallet (wallet principal))
  (map-get? volunteer-wallets { wallet: wallet })
)

;; Get drain details
(define-read-only (get-drain (drain-id uint))
  (map-get? stenciled-drains { drain-id: drain-id })
)

;; Get event registration
(define-read-only (get-registration (event-id uint) (volunteer-id uint))
  (map-get? event-registrations { event-id: event-id, volunteer-id: volunteer-id })
)

;; Get total drains marked
(define-read-only (get-total-drains-marked)
  (ok (var-get total-drains-marked))
)

;; Get total volunteer hours
(define-read-only (get-total-volunteer-hours)
  (ok (var-get total-volunteer-hours))
)

;; Get current event ID nonce
(define-read-only (get-event-count)
  (ok (var-get event-id-nonce))
)

;; Get current volunteer count
(define-read-only (get-volunteer-count)
  (ok (var-get volunteer-id-nonce))
)

;; Get current drain count
(define-read-only (get-drain-count)
  (ok (var-get drain-id-nonce))
)

