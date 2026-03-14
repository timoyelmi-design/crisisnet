
CrisisNet is a decentralized platform for coordinating disaster relief supply chains on the blockchain. It enables transparent tracking of aid supplies from donors through distribution centers to final recipients, ensuring accountability and efficient resource allocation during crisis situations.

## Overview

CrisisNet provides a transparent, tamper-proof system for managing disaster relief operations by tracking:
- Supply donations and inventory
- Distribution center operations
- Aid delivery to affected populations
- Supply chain movements and status updates

## Features

### Supply Management
- Register new supply items with detailed metadata (type, quantity, location)
- Track supply status throughout the distribution pipeline
- Update supply quantities and locations in real-time

### Distribution Centers
- Register and manage distribution centers
- Track inventory at each location
- Monitor center capacity and operational status

### Aid Recipients
- Register individuals or families needing assistance
- Track aid requirements and priority levels
- Record distribution history

### Supply Movements
- Create transparent supply transfer records
- Track supply chain from donor to recipient
- Verify delivery confirmations

### Transparency & Accountability
- Immutable record of all transactions
- Public verification of aid distribution
- Audit trail for donors and oversight organizations

## Smart Contract Architecture

The system is built on a single, comprehensive smart contract that manages:
- Supply inventory tracking
- Distribution center registry
- Recipient management
- Supply movement coordination
- Authorization and access control

## Use Cases

1. **Disaster Relief Organizations**: Coordinate multi-location aid distribution
2. **Government Agencies**: Transparent public resource allocation
3. **Donor Organizations**: Verify aid reaches intended recipients
4. **International Aid**: Cross-border supply coordination
5. **Audit & Compliance**: Immutable records for accountability

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
cd crisisnet
clarinet check
```

### Testing

```bash
clarinet test
```

## Contract Functions

### Administrative Functions
- `register-admin`: Add authorized administrators
- `remove-admin`: Remove administrator privileges

### Supply Functions
- `register-supply`: Add new supply to inventory
- `update-supply-status`: Change supply status
- `update-supply-quantity`: Modify supply quantities
- `transfer-supply`: Move supply between locations

### Distribution Center Functions
- `register-distribution-center`: Add new distribution point
- `update-center-status`: Modify center operational status
- `update-center-capacity`: Adjust center capacity

### Recipient Functions
- `register-recipient`: Add aid recipient
- `update-recipient-status`: Modify recipient status
- `record-distribution`: Log aid delivery

### Query Functions
- `get-supply-details`: Retrieve supply information
- `get-center-details`: Get distribution center data
- `get-recipient-details`: View recipient information
- `get-supply-movement`: Track supply transfers

## Data Privacy

While blockchain provides transparency, sensitive recipient data is stored with appropriate access controls to protect individual privacy while maintaining operational accountability.

## Future Enhancements

- Integration with IoT sensors for real-time tracking
- Multi-signature approval for high-value transfers
- Analytics dashboard for supply chain optimization
- Mobile app for field workers

## License

MIT License

## Contributing

Contributions are welcome! Please ensure all contracts pass `clarinet check` before submitting.

## Support

For issues or questions, please open a GitHub issue.
