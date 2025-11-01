# Municipal Budget Transparency

## Overview

The Municipal Budget Transparency platform is a blockchain-based public spending tracking system that provides citizens with real-time visibility into local government expenditures and projects. By leveraging smart contracts and immutable records, this system enhances accountability, reduces corruption, and empowers citizens to monitor how their tax dollars are spent.

## Purpose

This platform addresses the critical need for government transparency and accountability by:

- **Real-time Tracking**: Monitor government spending as it happens
- **Project Oversight**: Track infrastructure and service projects from inception to completion
- **Citizen Engagement**: Enable public oversight of municipal budgets
- **Transparency Reports**: Generate accessible spending reports for all citizens
- **Accountability**: Create immutable records of all expenditures
- **Fraud Prevention**: Detect anomalies and potential misuse of funds

## Key Features

### Expenditure Recording
- Log all municipal spending with detailed categorization
- Record vendor information and contract details
- Track payment milestones and disbursements
- Link spending to approved budget line items

### Project Tracking
- Monitor capital projects and infrastructure investments
- Track project progress and completion status
- Record contractor performance and payments
- Document change orders and budget adjustments

### Citizen Oversight
- Public access to all spending records (excluding sensitive data)
- Search and filter expenditures by category, department, or vendor
- Subscribe to alerts for specific spending categories
- Download reports for community analysis

### Transparency Reporting
- Automated monthly and annual spending reports
- Budget vs. actual variance analysis
- Department-level spending breakdowns
- Top vendor and contractor summaries

### Accountability Measures
- Immutable audit trail for all transactions
- Multi-signature approval for large expenditures
- Flag unusual spending patterns
- Connect spending to budget authorization

## Smart Contract: budget-tracker

The `budget-tracker` contract implements core functionality:

- Record public expenditures with full details
- Track project spending and milestones
- Enable citizen oversight and queries
- Generate transparency reports
- Ensure accountability through immutable records
- Monitor budget compliance

## Benefits

**For Citizens:**
- Know how tax money is spent
- Hold officials accountable
- Participate in budget discussions with data
- Identify wasteful spending

**For Government Officials:**
- Demonstrate responsible stewardship
- Build public trust
- Simplify reporting requirements
- Improve budget planning with data

**For Auditors:**
- Complete transaction history
- Real-time monitoring capabilities
- Automated compliance checks
- Reduced audit preparation time

**For Media & Watchdogs:**
- Easy access to spending data
- Identify stories and trends
- Track promises vs. delivery
- Support investigative journalism

## Technology Stack

- **Blockchain Platform**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet

## Use Cases

1. **Infrastructure Projects**: Track road, bridge, and building construction spending
2. **Service Contracts**: Monitor ongoing service provider payments
3. **Emergency Spending**: Oversight of disaster response expenditures
4. **Payroll Transparency**: Public employee salary and benefits (aggregated)
5. **Grant Tracking**: Monitor how grant funds are allocated and spent

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/badekola/Municipal-budget-transparency.git

# Navigate to project directory
cd Municipal-budget-transparency

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Development

The smart contract provides functions for:

- `record-expenditure`: Log a new spending transaction
- `create-project`: Initialize capital project tracking
- `update-project-status`: Record project progress
- `approve-expenditure`: Multi-sig approval for large spending
- `get-expenditure`: Query spending details
- `get-project-info`: Retrieve project information
- `generate-report`: Create spending summaries
- `get-department-total`: Calculate department spending
- `search-by-vendor`: Find all payments to a vendor

## Data Categories

**Expenditure Types:**
- Personnel (salaries, benefits)
- Operations (utilities, supplies)
- Capital Projects (infrastructure, buildings)
- Services (contracts, consultants)
- Grants & Aid

**Project Status:**
- Proposed
- Approved
- In Progress
- Completed
- On Hold
- Cancelled

## Privacy & Security

- Sensitive personal information is redacted
- Vendor banking details are not exposed
- Access controls for administrative functions
- Public read access for transparency
- Immutable record creation

## Compliance

- Meets open government data standards
- Compatible with GASB accounting requirements
- Supports FOIA request fulfillment
- Enables citizen participation mandates

## Testing

```bash
# Run all tests
clarinet test

# Check contract
clarinet check
```

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- All tests pass
- Documentation is updated
- Privacy considerations addressed

## License

MIT License

## Contact

For questions or support, please open an issue on GitHub.

## Roadmap

- [ ] Mobile app for citizen access
- [ ] API for third-party analysis tools
- [ ] Visualization dashboard
- [ ] Budget comparison tools
- [ ] Alert system for anomalies
- [ ] Integration with accounting systems
