# Galactic Council Smart Contract

A sophisticated multi-signature governance system designed for interplanetary decision-making on the Stacks blockchain. This smart contract enables decentralized governance through council-based consensus mechanisms with built-in security features and resource management capabilities.

## 🌟 Overview

The Galactic Council Smart Contract implements a democratic governance system where council members can propose, vote on, and execute resolutions through a consensus-based approach. The contract features role-based permissions, automated vote tracking, and secure resource transfer capabilities.

## 🏗️ Architecture

### Core Components

- **Supreme Commander**: The contract deployer with administrative privileges
- **Council Members**: Authorized participants who can create and vote on resolutions
- **Resolutions**: Proposals that require council consensus to be enacted
- **Multi-signature System**: Configurable consensus requirements for proposal execution

### Key Features

- ✅ Role-based access control
- ✅ Configurable consensus requirements
- ✅ Automatic vote tallying
- ✅ Resolution expiration system
- ✅ Resource transfer capabilities
- ✅ Participation tracking
- ✅ Emergency lockdown functionality

## 📋 Constants & Error Codes

### Error Codes
| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-commander-only` | Action restricted to Supreme Commander |
| u101 | `err-not-council-member` | Caller is not a council member |
| u102 | `err-invalid-consensus` | Invalid consensus requirement |
| u103 | `err-already-voted` | Member already voted on this resolution |
| u104 | `err-invalid-resolution` | Resolution doesn't exist or is invalid |
| u105 | `err-insufficient-votes` | Not enough votes to enact resolution |
| u106 | `err-resolution-expired` | Resolution has expired |
| u107 | `err-resolution-enacted` | Resolution already enacted |
| u108 | `err-member-exists` | Member already exists |
| u109 | `err-member-not-found` | Member not found |

## 📊 Data Structure

### Resolution Schema
```clarity
{
    sponsor: principal,           // Who created the resolution
    directive: string-ascii 50,   // Resolution description/type
    recipient: optional principal, // Target for resource transfers
    resource-allocation: optional uint, // Amount to transfer
    initiated-at: uint,          // Block height when created
    enacted: bool,               // Whether resolution is executed
    vote-tally: uint            // Current vote count
}
```

## 🔧 Functions

### Administrative Functions (Supreme Commander Only)

#### `appoint-council-member`
Adds a new member to the council.
```clarity
(appoint-council-member (new-member principal))
```

#### `dismiss-council-member`
Removes a member from the council.
```clarity
(dismiss-council-member (member-to-remove principal))
```

#### `set-consensus-requirement`
Updates the number of votes required for resolution enactment.
```clarity
(set-consensus-requirement (new-requirement uint))
```

#### `initiate-lockdown`
Emergency function to lock down the system.
```clarity
(initiate-lockdown)
```

### Council Member Functions

#### `sponsor-resolution`
Creates a new resolution for council voting.
```clarity
(sponsor-resolution 
    (directive (string-ascii 50)) 
    (recipient (optional principal)) 
    (resource-allocation (optional uint)))
```

#### `cast-vote`
Vote on an existing resolution.
```clarity
(cast-vote (resolution-id uint))
```

#### `enact-resolution`
Mark a resolution as enacted once consensus is reached.
```clarity
(enact-resolution (resolution-id uint))
```

#### `execute-resource-transfer`
Execute approved resource transfers.
```clarity
(execute-resource-transfer (resolution-id uint))
```

### Read-Only Functions

#### `get-consensus-requirement`
Returns the current consensus requirement.

#### `is-council-member`
Checks if a principal is a council member.

#### `get-member-participation`
Returns participation count for a member.

#### `get-resolution`
Retrieves resolution details by ID.

#### `has-voted`
Checks if a member has voted on a specific resolution.

#### `get-active-resolutions`
Returns the total number of resolutions created.

#### `is-resolution-expired`
Checks if a resolution has expired.

## 🚀 Usage Examples

### 1. Setting Up the Council

```clarity
;; Appoint council members (Supreme Commander only)
(contract-call? .galactic-council appoint-council-member 'SP1A2B3C4D5E6F7G8H9I0J1K2L3M4N5O6P7Q8R9S0T)
(contract-call? .galactic-council appoint-council-member 'SP2B3C4D5E6F7G8H9I0J1K2L3M4N5O6P7Q8R9S0T1U)

;; Set consensus requirement
(contract-call? .galactic-council set-consensus-requirement u3)
```

### 2. Creating and Voting on Resolutions

```clarity
;; Sponsor a resource transfer resolution
(contract-call? .galactic-council sponsor-resolution 
    "transfer" 
    (some 'SP3C4D5E6F7G8H9I0J1K2L3M4N5O6P7Q8R9S0T1U2V) 
    (some u1000000))

;; Vote on resolution ID 1
(contract-call? .galactic-council cast-vote u1)

;; Enact the resolution once consensus is reached
(contract-call? .galactic-council enact-resolution u1)
```

### 3. Executing Resource Transfers

```clarity
;; Execute approved transfer resolution
(contract-call? .galactic-council execute-resource-transfer u1)
```

## ⚙️ Configuration

### Default Settings
- **Consensus Requirement**: 3 votes
- **Resolution Lifespan**: 1440 blocks (~24 hours)
- **Initial Supreme Commander**: Contract deployer

### Customization
The consensus requirement can be adjusted by the Supreme Commander to accommodate different council sizes and governance needs.

## 🔒 Security Features

### Access Control
- **Role-based permissions** ensure only authorized members can perform specific actions
- **Supreme Commander privileges** for administrative functions
- **Council member verification** for all governance actions

### Voting Integrity
- **Double-vote prevention** ensures members can only vote once per resolution
- **Automatic vote tallying** maintains accurate counts
- **Resolution expiration** prevents indefinite pending proposals

### Resource Protection
- **Consensus requirements** for all resource transfers
- **Verification checks** before executing transfers
- **Emergency lockdown** capability for crisis situations

## 🔄 Workflow

1. **Setup**: Supreme Commander appoints council members and sets consensus requirements
2. **Proposal**: Council members create resolutions with specific directives
3. **Voting**: Council members cast votes on active resolutions
4. **Enactment**: Resolutions with sufficient votes are marked as enacted
5. **Execution**: Resource transfers are executed for approved resolutions

## ⚠️ Important Notes

- Resolutions expire after the configured lifespan (default: 1440 blocks)
- Only council members can create and vote on resolutions
- Resource transfers require the directive to be exactly "transfer"
- The Supreme Commander retains administrative control over council membership
- Emergency lockdown functionality is available for crisis situations

## 🧪 Testing Recommendations

1. Test council member appointment and dismissal
2. Verify consensus requirement changes
3. Test resolution creation with various parameters
4. Validate voting restrictions and double-vote prevention
5. Test resolution expiration functionality
6. Verify resource transfer execution
7. Test emergency lockdown functionality