# Municipal Storm Drain Stenciling Program

## Overview

The Municipal Storm Drain Stenciling Program is a blockchain-based platform designed to coordinate stormwater education initiatives by managing drain stenciling events, recruiting and tracking volunteers, documenting marked drain locations, and promoting water pollution prevention through community engagement.

## Purpose

Storm drains connect directly to local waterways, and many residents don't realize that anything entering these drains flows untreated into rivers, lakes, and oceans. This smart contract system enables municipalities to:

- Organize and schedule stenciling events across neighborhoods
- Recruit, register, and track volunteer participants
- Document the locations and status of stenciled drains
- Educate the public about stormwater pollution prevention
- Generate reports on program impact and volunteer engagement

## Key Features

### Event Management
- Create and schedule stenciling events in different zones
- Set event capacity and track volunteer signups
- Record event completion and drains marked per event

### Volunteer Coordination
- Register volunteers with contact information
- Track volunteer participation history
- Monitor total hours contributed and drains marked by each volunteer
- Recognize and reward active participants

### Drain Tracking
- Log each stenciled drain with GPS coordinates
- Record stenciling date and volunteer information
- Track drain status (stenciled, needs refresh, verified)
- Generate maps of program coverage

### Public Education
- Track educational materials distributed
- Monitor community engagement metrics
- Document before/after awareness measurements

## Smart Contract Architecture

### Core Data Structures

**Events**: Store event details including date, location, coordinator, registered volunteers, and completion status.

**Volunteers**: Maintain volunteer profiles with participation history, hours contributed, and certification level.

**Stenciled Drains**: Record drain locations, stenciling dates, volunteers involved, and current status.

**Educational Impact**: Track materials distributed and community reach metrics.

### Key Functions

- **Event Management**: Create events, register volunteers, mark completion
- **Volunteer Tracking**: Register volunteers, record participation, update certifications
- **Drain Documentation**: Log new stenciled drains, update status, verify work
- **Reporting**: Generate statistics on program impact and volunteer engagement

## Benefits

### For Municipalities
- Centralized tracking of stormwater education efforts
- Transparent volunteer management and recognition
- Data-driven program evaluation and improvement
- Grant reporting and compliance documentation

### For Volunteers
- Easy event registration and participation tracking
- Recognition for environmental contributions
- Skill development and certification opportunities
- Community connection and impact visibility

### For Communities
- Increased awareness of stormwater pollution
- Visual reminders at every storm drain
- Measurable environmental education impact
- Enhanced watershed protection

## Technical Implementation

Built on the Stacks blockchain using Clarity smart contracts, ensuring:
- **Transparency**: All program data publicly verifiable
- **Immutability**: Permanent record of environmental education efforts
- **Decentralization**: No single point of failure
- **Accessibility**: Easy integration with mobile apps and web platforms

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for contract deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Municipal-storm-drain-stenciling-program

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

## Contract Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Usage Examples

### Creating a Stenciling Event
```clarity
(contract-call? .drain-stenciling-coordinator create-event
  u20250215
  "Riverside Park Neighborhood"
  tx-sender
  u25)
```

### Registering a Volunteer
```clarity
(contract-call? .drain-stenciling-coordinator register-volunteer
  "Jane Smith"
  "jane@email.com"
  "555-0123")
```

### Logging a Stenciled Drain
```clarity
(contract-call? .drain-stenciling-coordinator log-stenciled-drain
  u1
  "40.7128,-74.0060"
  u1
  u20250215)
```

## Contributing

We welcome contributions from developers, environmental advocates, and municipal staff. Please see CONTRIBUTING.md for guidelines.

## License

MIT License - see LICENSE file for details

## Contact

For questions or support, please open an issue on GitHub or contact the project maintainers.

## Acknowledgments

This project supports municipal stormwater education programs and the thousands of volunteers working to protect local waterways from pollution.

---

*Protecting our water, one storm drain at a time* 🌊
