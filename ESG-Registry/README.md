# Sustainable Impact Project Registry

A decentralized governance system for evaluating, approving, and managing sustainability-focused impact projects through automated ESG validation and community-driven committee oversight.

## Overview

The Sustainable Impact Project Registry is a smart contract built on the Stacks blockchain using Clarity. It provides a transparent and decentralized framework for submitting, reviewing, and managing environmental, social, and governance (ESG) focused projects. The contract incorporates automated compliance checks, committee-based voting mechanisms, and comprehensive audit trails.

## Key Features

- **Project Registration**: Submit sustainability impact projects with detailed information including ESG scores, funding requirements, and verification documentation
- **Automated ESG Validation**: Automatic compliance checking based on configurable ESG score thresholds
- **Committee Governance**: Decentralized committee-based voting system for project evaluation
- **Multi-Stage Project Lifecycle**: Track projects from submission through completion
- **Audit Trail**: Comprehensive logging of all governance actions and state changes
- **Access Control**: Role-based permissions for administrators and committee members

## Contract Architecture

### Data Structures

#### Impact Project Registry
Stores comprehensive information about each submitted project including:
- Project applicant address
- Project title and detailed description
- Objectives and sustainability impact metrics
- Team composition information
- ESG score (0-100)
- Verification documentation hash
- Funding amount requested
- Current status
- Block height timestamps

#### Vetting Committee Roster
Maintains records of committee members with:
- Active status
- Registration block
- Domain expertise description

#### Committee Voting Rounds
Tracks voting sessions for each project:
- Voting period start and end block heights
- Approval and rejection vote counts
- Total votes submitted
- Voting session status

#### Individual Committee Votes
Records individual vote decisions with:
- Vote decision (approve/reject)
- Vote submission block
- Rationale comments

#### Governance Audit Trail
Logs all governance actions with:
- Related project identifier
- Action type description
- Executor address
- Action details
- Execution block height

## Project Status Flow

Projects progress through the following states:

1. **Pending** (0): Initial submission state
2. **Under Review** (1): Committee review initiated
3. **Approved** (2): Committee approved the project
4. **Rejected** (3): Committee rejected the project
5. **Active** (4): Project is actively being implemented
6. **Completed** (5): Project has been completed

## Core Functions

### Public Functions

#### Project Management

**register-new-impact-project**
```clarity
(register-new-impact-project
  project-title
  detailed-description
  project-objectives
  sustainability-impact-metrics
  team-composition-info
  environmental-social-governance-score
  verification-documentation-hash
  total-funding-amount-requested)
```
Submits a new impact project for evaluation. Automatically triggers compliance checking.

**transition-project-to-active-state**
```clarity
(transition-project-to-active-state project-id)
```
Moves an approved project to active status. Can be called by project applicant or administrator.

**mark-project-as-completed**
```clarity
(mark-project-as-completed project-id)
```
Marks an active project as completed. Can be called by project applicant or administrator.

#### Committee Operations

**register-committee-member**
```clarity
(register-committee-member member-address domain-expertise-description)
```
Registers a new committee member. Requires administrator privileges.

**deactivate-committee-member**
```clarity
(deactivate-committee-member member-address)
```
Deactivates a committee member. Requires administrator privileges.

**initiate-committee-evaluation**
```clarity
(initiate-committee-evaluation project-id)
```
Initiates the committee voting process for a project. Requires administrator privileges.

**submit-committee-vote**
```clarity
(submit-committee-vote project-id approval-vote vote-rationale-comments)
```
Allows committee members to cast votes during active voting periods.

**conclude-voting-and-determine-outcome**
```clarity
(conclude-voting-and-determine-outcome project-id)
```
Finalizes voting after the voting period ends and determines project approval status.

#### Configuration

**adjust-minimum-esg-threshold**
```clarity
(adjust-minimum-esg-threshold updated-score-requirement)
```
Updates the minimum required ESG score. Requires administrator privileges.

### Read-Only Functions

- **retrieve-project-details**: Get comprehensive project information
- **retrieve-voting-session-data**: Get voting round details
- **retrieve-committee-member-profile**: Get committee member information
- **retrieve-individual-vote-record**: Get specific vote details
- **retrieve-audit-log-entry**: Get governance action details
- **get-total-projects-submitted**: Get total project count
- **get-active-committee-size**: Get active committee member count
- **get-current-minimum-esg-requirement**: Get current ESG threshold
- **check-project-current-status**: Get project status

## Error Codes

- **ERR-UNAUTHORIZED-ACCESS (100)**: Caller lacks required permissions
- **ERR-PROJECT-DOES-NOT-EXIST (101)**: Referenced project not found
- **ERR-INVALID-PROJECT-STATUS (102)**: Invalid status for requested operation
- **ERR-DUPLICATE-VOTE-SUBMISSION (103)**: Committee member already voted
- **ERR-VOTING-PERIOD-CLOSED (104)**: Voting period has ended or not started
- **ERR-INSUFFICIENT-COMMITTEE-SIZE (105)**: Not enough active committee members
- **ERR-ESG-SCORE-OUT-OF-RANGE (106)**: ESG score must be between 0-100
- **ERR-VERIFICATION-DOCUMENTS-MISSING (107)**: Required fields are empty

## Configuration Parameters

- **Minimum Required ESG Score**: Default 70 (configurable)
- **Committee Voting Duration**: Default 1008 blocks (configurable)
- **Contract Administrator**: Set at deployment (tx-sender)

## Automated Compliance

The contract includes automated ESG compliance checking that:
- Validates ESG scores against the minimum threshold
- Automatically transitions eligible projects to under-review status
- Maintains comprehensive audit trails of automated decisions

## Security Features

- Role-based access control (administrator vs committee members)
- Validation of all input parameters
- Prevention of duplicate votes
- Enforcement of voting period constraints
- Comprehensive audit logging for transparency
- Verification document hash storage for integrity