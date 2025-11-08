# Building Demolition Permitting System

A decentralized construction safety platform built on the Stacks blockchain for managing demolition permits, asbestos surveys, neighbor notifications, and debris disposal tracking.

## Overview

This smart contract system provides a comprehensive solution for managing the entire demolition permit lifecycle. It ensures compliance with safety regulations, proper environmental handling, and transparent communication with affected parties.

## Key Features

### Demolition Permit Management
- Submit and track demolition permit applications
- Automated status tracking (pending, approved, rejected, completed)
- Property-specific permit records with unique identifiers
- Timestamp-based audit trail for all permit activities

### Asbestos Survey Verification
- Submit asbestos survey results before permit approval
- Track survey status and compliance
- Maintain certified inspector information
- Link surveys directly to permit applications

### Neighbor Notification System
- Register affected neighbors for specific demolition projects
- Track notification delivery and acknowledgment
- Maintain notification history for compliance reporting
- Multi-neighbor support per permit

### Inspection Coordination
- Schedule pre-demolition and post-demolition inspections
- Track inspection results and inspector notes
- Pass/fail status tracking with detailed findings
- Complete inspection history per permit

### Debris Disposal Tracking
- Record debris disposal activities and quantities
- Track disposal facility information
- Monitor disposal dates and verification status
- Calculate total debris volume per project

## Contract: demolition-permit-coordinator

The main contract handles all core functionality including:
- Permit application submission and approval workflow
- Asbestos survey management and verification
- Neighbor notification tracking
- Inspection scheduling and result recording
- Debris disposal monitoring
- Administrative controls and permissions

### Data Types

**Permits** contain:
- Property owner information
- Property address
- Permit status
- Application and approval timestamps
- Property size and estimated completion date

**Asbestos Surveys** include:
- Survey result (detected/not-detected)
- Survey date and inspector name
- Certification number
- Link to associated permit

**Neighbor Notifications** track:
- Neighbor contact information
- Notification date
- Acknowledgment status
- Distance from demolition site

**Inspections** record:
- Inspection type (pre/post)
- Inspector name
- Pass/fail result
- Detailed findings and notes
- Inspection date

**Debris Disposal Records** contain:
- Disposal quantity and unit
- Disposal facility name and address
- Disposal date
- Verification status

## Usage

### For Property Owners
1. Submit demolition permit application with property details
2. Provide asbestos survey results from certified inspector
3. Wait for permit approval from authorized coordinator
4. Schedule and complete required inspections
5. Track debris disposal activities

### For Coordinators
1. Review permit applications
2. Verify asbestos survey compliance
3. Approve or reject permits based on regulations
4. Schedule and conduct inspections
5. Verify debris disposal records
6. Maintain system records and compliance

### For Neighbors
1. Receive notification of nearby demolition projects
2. Acknowledge receipt of notification
3. Access project information and timeline

## Technical Details

**Blockchain**: Stacks
**Language**: Clarity
**Contract Type**: Smart Contract

### Error Codes
- `u100`: Unauthorized access
- `u101`: Permit not found
- `u102`: Invalid permit status
- `u103`: Survey not found
- `u104`: Notification not found
- `u105`: Inspection not found
- `u106`: Disposal record not found
- `u107`: Survey already exists
- `u108`: Invalid data provided

## Security Features

- Role-based access control (coordinators vs. property owners)
- Read-only functions for public transparency
- Immutable record keeping on blockchain
- Authorization checks on all state-changing operations
- Sequential ID generation to prevent conflicts

## Compliance & Auditing

All activities are permanently recorded on the blockchain, providing:
- Complete audit trail for regulatory compliance
- Transparent permit status for public review
- Verifiable asbestos survey records
- Documented neighbor notification proof
- Comprehensive inspection history
- Tracked debris disposal verification

## Development

Built with Clarinet for local development and testing.

### Setup
```bash
clarinet new Building-demolition-permitting
cd Building-demolition-permitting
clarinet contract new demolition-permit-coordinator
```

### Testing
```bash
clarinet check
clarinet test
```

## License

MIT License

## Support

For questions or issues, please open a GitHub issue in this repository.
