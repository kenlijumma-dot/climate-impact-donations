
A blockchain-based platform that connects donors with verified climate projects while providing transparent tracking of environmental outcomes and measurable results.

## Overview

This smart contract system allows donors to contribute funds toward climate initiatives and monitor the tangible environmental impact of their donations. Projects register with detailed metrics, report progress through verifiable milestones, and donors can track CO2 reductions, tree plantings, renewable energy installations, and other quantifiable results.

## Core Features

### Project Registration
- Climate projects register with comprehensive details including goals, budgets, and expected impact metrics
- Project owners define specific measurable outcomes (CO2 offset, trees planted, energy generated)
- Funding targets and timelines are set transparently on-chain

### Donation Management
- Donors contribute STX tokens to specific climate projects
- All donations are recorded with timestamps and donor information
- Funds are held in the contract until projects meet verification requirements
- Automatic refund mechanisms protect donors if projects fail to deliver

### Impact Tracking
- Projects submit periodic impact reports with measurable data
- CO2 reduction quantities tracked in metric tons
- Tree planting numbers, renewable energy generation, and other metrics recorded
- Each report includes verification status and timestamp

### Milestone-Based Disbursement
- Funds released incrementally as projects achieve verified milestones
- Independent verification process ensures authenticity of reported results
- Donors can see exactly what their contributions accomplished

### Transparency & Accountability
- Public ledger of all donations and impact metrics
- Project completion rates and effectiveness visible to all participants
- Historical data allows comparison of project performance

## Technical Architecture

### Data Structures

**Projects Map**: Stores comprehensive project information including owner, title, description, funding goals, raised amounts, and current status.

**Donations Map**: Records every contribution with donor address, project ID, amount, and timestamp.

**Impact Reports Map**: Tracks measurable outcomes for each project with CO2 reductions, trees planted, energy generated, and verification status.

**Project Milestones Map**: Defines achievement checkpoints with funding release percentages and completion tracking.

### Key Functions

**Project Creation**: Allows climate initiatives to register with detailed parameters and expected outcomes.

**Donation Processing**: Handles secure transfer of funds from donors to project escrow with complete audit trail.

**Impact Reporting**: Enables projects to submit verified data about achieved environmental results.

**Milestone Verification**: Validates project progress and triggers fund disbursement when criteria are met.

**Refund Processing**: Returns funds to donors if projects are cancelled or fail to meet obligations.

**Query Functions**: Provides read-only access to project details, donation history, and impact metrics.

## Use Cases

- **Individual Donors**: Support verified climate projects and track real-world impact of contributions
- **Climate Organizations**: Access transparent funding with built-in accountability mechanisms
- **Impact Investors**: Monitor environmental ROI with measurable data points
- **Carbon Offset Purchasers**: Verify actual CO2 reductions from funded projects
- **Reforestation Initiatives**: Track tree planting progress and secure funding based on results
- **Renewable Energy Projects**: Demonstrate energy generation milestones to unlock additional funding

## Security Features

- Funds remain in contract escrow until verification requirements are met
- Project owners cannot unilaterally withdraw funds
- Donors retain refund rights if projects fail to deliver
- Immutable record of all transactions and reports
- Role-based access controls for critical functions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for testing

### Installation

```bash
git clone <repository-url>
cd climate-impact-donations
clarinet check
```

### Testing

```bash
clarinet test
```

### Deployment

Deploy to Stacks testnet or mainnet using Clarinet deployment plans.

## Contract Interface

The contract exposes public functions for project creation, donation processing, impact reporting, milestone tracking, and comprehensive query capabilities. All state changes emit events for off-chain monitoring and analysis.

## Future Enhancements

- Multi-token support for stablecoin donations
- Oracle integration for automated impact verification
- DAO governance for dispute resolution
- NFT badges for donor recognition
- Integration with carbon credit registries
- Mobile app for real-time impact notifications

## License

MIT License - Open source for climate impact

## Contributing

Contributions welcome! This project aims to accelerate climate action through transparent funding mechanisms.
