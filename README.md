# Side Project Cemetery Tracker

Memorial service for all repos with 3 commits, last updated 'initial commit - 2 years ago'.

## Overview

The Side Project Cemetery Tracker is a blockchain-based smart contract system built on the Stacks blockchain using Clarity. This project humorously tracks abandoned side projects while providing useful functionality for measuring developer enthusiasm decay and detecting new framework distractions.

## Purpose

Every developer has experienced the cycle of weekend warrior enthusiasm followed by the inevitable abandonment of a promising project. This system provides a transparent, immutable record of these patterns through two specialized smart contracts.

## Smart Contracts

### 1. Weekend Warrior Enthusiasm Decay

This contract measures the exponential drop-off between 'This will change everything!' and an abandoned README. It tracks:

- Project registration with initial enthusiasm scores
- Time-based decay calculations
- Milestone tracking (commits, updates, activity)
- Enthusiasm level assessments
- Project status monitoring

**Key Features:**
- Register new side projects with metadata
- Track commit activity over time
- Calculate enthusiasm decay rates
- View project statistics and health metrics
- Community voting on project viability

### 2. New Framework Distraction Detector

This contract alerts when you start a new project to learn a shiny framework instead of finishing the old one. It monitors:

- Active project counts per developer
- Framework adoption patterns
- Project abandonment triggers
- Distraction alerts and warnings
- Completion rate tracking

**Key Features:**
- Multi-project tracking per developer
- Framework trend analysis
- Automated distraction alerts
- Project completion incentives
- Historical pattern recognition

## Technical Architecture

### Built With
- **Clarity**: Smart contract programming language for Stacks blockchain
- **Clarinet**: Development environment and testing framework
- **Stacks Blockchain**: Layer-1 blockchain that settles to Bitcoin

### Contract Design Principles
- No cross-contract calls for simplicity
- Self-contained functionality in each contract
- Read-only functions for data queries
- Public functions for state modifications
- Error handling with descriptive codes

## Getting Started

### Prerequisites
- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm (for testing)
- Git for version control

### Installation

1. Clone the repository:
```bash
git clone https://github.com/abdullahiloko6915-sketch/Side-Project-Cemetery-Tracker.git
cd Side-Project-Cemetery-Tracker
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

### Usage

#### Deploying Contracts

Use Clarinet console to interact with contracts locally:
```bash
clarinet console
```

#### Interacting with Contracts

Examples will be provided after contract deployment.

## Project Structure

```
Side-Project-Cemetery-Tracker/
├── contracts/
│   ├── weekend-warrior-enthusiasm-decay.clar
│   └── new-framework-distraction-detector.clar
├── tests/
│   ├── weekend-warrior-enthusiasm-decay.test.ts
│   └── new-framework-distraction-detector.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

### Contract Development Workflow

1. Create new contracts: `clarinet contract new <contract-name>`
2. Write Clarity code in `contracts/` directory
3. Run syntax checks: `clarinet check`
4. Write tests in `tests/` directory
5. Run tests: `clarinet test`
6. Deploy to testnet/mainnet when ready

### Testing

All contracts include comprehensive test suites covering:
- Happy path scenarios
- Edge cases
- Error conditions
- Access control
- Data integrity

Run tests with:
```bash
npm test
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## Roadmap

- [ ] Deploy to Stacks testnet
- [ ] Add web interface for contract interaction
- [ ] Implement achievement/badge system
- [ ] Create developer leaderboards
- [ ] Add social features for project accountability
- [ ] Integration with GitHub API for automated tracking

## License

MIT License - See LICENSE file for details

## Acknowledgments

- Built on the Stacks blockchain
- Powered by Clarity smart contracts
- Inspired by every abandoned `TODO.md` file

## Contact

For questions, issues, or suggestions:
- GitHub: [@abdullahiloko6915-sketch](https://github.com/abdullahiloko6915-sketch)
- Project Link: [https://github.com/abdullahiloko6915-sketch/Side-Project-Cemetery-Tracker](https://github.com/abdullahiloko6915-sketch/Side-Project-Cemetery-Tracker)

---

*"In memory of all the projects that could have been..."* 🪦
