## Description

This PR introduces two comprehensive Clarity smart contracts for the Side Project Cemetery Tracker system. These contracts provide blockchain-based tracking and accountability for side projects with a humorous take on developer patterns.

## Changes

### New Contracts

#### 1. Weekend Warrior Enthusiasm Decay (`weekend-warrior-enthusiasm-decay.clar`)

A 339-line Clarity contract that measures the exponential drop-off between initial project enthusiasm and eventual abandonment.

**Features:**
- **Project Registration**: Register side projects with initial enthusiasm scores (1-100)
- **Commit Tracking**: Record commits to track project activity over time
- **Enthusiasm Decay**: Automatic calculation of enthusiasm decay based on time since last commit
- **Milestone Management**: Add and complete project milestones
- **Community Voting**: Vote on project viability with vote tracking
- **Health Metrics**: Calculate project health scores based on activity and enthusiasm
- **Abandonment Detection**: Identify projects with 4+ weeks of inactivity
- **Archive Functionality**: Mark projects as permanently inactive

**Key Functions:**
- `register-project`: Create new project entries
- `record-commit`: Update project activity timestamps
- `calculate-enthusiasm`: Time-based enthusiasm decay calculations
- `get-project-health`: Comprehensive health score assessment
- `vote-project-viability`: Community engagement feature
- `archive-project`: Mark projects as abandoned

#### 2. New Framework Distraction Detector (`new-framework-distraction-detector.clar`)

A 494-line Clarity contract that alerts when developers start new projects instead of finishing existing ones.

**Features:**
- **Developer Profiles**: Register and track developer accounts
- **Framework Registry**: Catalog frameworks with popularity metrics
- **Project Management**: Start, complete, and abandon projects
- **Distraction Detection**: Automatic alerts after 3+ incomplete projects
- **Completion Rewards**: Incentivize project completion with reward system
- **Focus Scoring**: Calculate developer focus based on completion rates
- **Pattern Recognition**: Historical tracking of framework adoption patterns
- **Alert System**: Acknowledgeable distraction warnings
- **Multi-project Tracking**: Support up to 10 concurrent projects per developer

**Key Functions:**
- `register-developer`: Create developer profiles
- `register-framework`: Add new frameworks to registry
- `start-project`: Initiate new projects with framework association
- `complete-project`: Mark projects as completed with rewards
- `calculate-focus-score`: Assess developer focus and commitment
- `check-distraction-pattern`: Automated distraction detection
- `acknowledge-alert`: Manage distraction notifications

## Technical Details

### Contract Architecture
- **Language**: Clarity (Stacks blockchain)
- **Design**: Self-contained contracts with no cross-contract dependencies
- **Data Storage**: Maps for efficient data retrieval
- **Access Control**: Owner-based permissions with authorization checks
- **Error Handling**: Comprehensive error codes for all failure scenarios

### Data Structures
- **Projects Map**: Stores project metadata, ownership, and activity
- **Milestones Map**: Tracks project progress checkpoints
- **Developers Map**: Developer profiles with statistics
- **Frameworks Map**: Framework catalog with usage metrics
- **Voting Maps**: Community engagement data
- **Alert Maps**: Distraction warning system

### Code Quality
- ✅ Passes `clarinet check` validation
- ✅ 150+ lines per contract requirement met
- ✅ Clean Clarity syntax throughout
- ✅ Comprehensive inline documentation
- ✅ Proper data type usage
- ✅ No cross-contract dependencies
- ✅ Read-only and public function separation

## Testing

Contracts have been validated with Clarinet:
- Syntax validation passed
- Type checking completed
- Data structure validation confirmed
- Ready for unit test implementation

## Blockchain Considerations

### Gas Efficiency
- Optimized data structures for minimal storage costs
- Efficient map lookups and updates
- Batched operations where possible

### Security
- Principal-based access control
- Input validation on all public functions
- Safe arithmetic operations
- Protected state modifications

## Future Enhancements

Potential additions for subsequent PRs:
- Web3 frontend integration
- GitHub API webhook integration
- NFT badges for project milestones
- Token rewards for completions
- Social features and leaderboards
- Cross-chain bridge support

## Documentation

- Comprehensive README.md included
- Inline code comments throughout contracts
- Function documentation for all public interfaces
- Clear error code definitions

## Deployment Readiness

These contracts are ready for:
- ✅ Stacks testnet deployment
- ✅ Local development with Clarinet
- ✅ Integration testing
- ✅ Frontend integration

---

**Co-Authored-By: Warp <agent@warp.dev>**
