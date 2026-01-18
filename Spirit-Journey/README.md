# Soul Evolution Protocol Smart Contract

A blockchain-based digital consciousness management system built on the Stacks blockchain using Clarity smart contracts. This protocol enables the creation, evolution, and tracking of soul entities through multiple incarnations across different dimensional realms.

## Overview

The Soul Evolution Protocol provides a comprehensive framework for managing digital soul entities with features including karma-based progression, form transformation, relationship mapping, and historical record keeping. Each soul can evolve through different forms and realms while maintaining a complete history of all incarnations and interactions.

## Core Features

### Soul Creation and Management
- Create unique soul entities with custom descriptions
- Track ownership and transfer capabilities
- Monitor soul states (active, dormant, evolving, bound)
- Bind souls to external contracts for specialized operations

### Evolution System
- Transform souls into different forms (Human, Beast, Plant, Spirit, Machine)
- Migrate souls across dimensional realms (Physical, Digital, Astral, Void)
- Karma-based evolution requirements
- Cooldown periods between evolutions
- Power level progression with each evolution

### Karma System
- Award and track karma points for soul entities
- Comprehensive transaction history for all karma changes
- Administrative karma adjustment capabilities
- Karma requirements for evolution based on target form complexity

### Lifetime Tracking
- Complete historical record of all incarnations
- Track achievements and life stories for each lifetime
- Record birth and death blocks for each incarnation
- Monitor karma earned per lifetime

### Relationship Management
- Create bonds between soul entities
- Define relationship types and bond strength
- Track relationship establishment timestamps

### Event Logging
- System-wide audit trail for all major actions
- Detailed event metadata and descriptions
- Event types include creation, evolution, karma awards, transfers, and bonding

## Constants and Configuration

### Evolution Parameters
- Minimum evolution karma: 100
- Blocks between evolutions: 144
- Base evolution fee: 1,000,000 micro-STX

### Soul States
- Active (1): Normal operational state
- Dormant (2): Inactive but preserved
- Evolving (3): Undergoing transformation
- Bound (4): Attached to external contract

### Form Types
- Human (1): Default form
- Beast (2): Animal manifestation
- Plant (3): Botanical form
- Spirit (4): Ethereal existence (3x karma cost)
- Machine (5): Digital/mechanical form (2x karma cost)

### Realm Types
- Physical (1): Material world
- Digital (2): Virtual existence
- Astral (3): Spiritual plane
- Void (4): Liminal space

## Public Functions

### create-soul
Creates a new soul entity with the specified description.

**Parameters:**
- `soul-description` (string-ascii 256): Description of the soul

**Returns:** Soul ID (uint)

**Restrictions:**
- System must not be in maintenance mode
- Description must be 256 characters or less

### evolve-soul
Evolves a soul to a new form and relocates it to a different realm.

**Parameters:**
- `soul-id` (uint): ID of the soul to evolve
- `new-form` (uint): Target form type
- `new-realm` (uint): Target realm

**Returns:** Success boolean

**Requirements:**
- Caller must be soul owner
- Sufficient karma balance
- Cooldown period elapsed (144 blocks)
- Soul not bound to contract
- Valid form and realm types

### award-karma
Grants karma points to a soul entity.

**Parameters:**
- `soul-id` (uint): Target soul ID
- `karma-amount` (int): Amount of karma to award
- `reason` (string-ascii 128): Reason for karma award

**Returns:** Success boolean

**Restrictions:**
- Karma amount must be valid (positive, less than 1,000,000)
- Reason must be 128 characters or less

### transfer-soul
Transfers soul ownership to a different principal.

**Parameters:**
- `soul-id` (uint): Soul to transfer
- `new-owner` (principal): New owner address

**Returns:** Success boolean

**Requirements:**
- Caller must be current owner
- Soul not bound to contract
- New owner different from current owner

### bind-soul-to-contract
Binds a soul to an external contract for specialized operations.

**Parameters:**
- `soul-id` (uint): Soul to bind
- `contract` (principal): Contract address

**Returns:** Success boolean

**Requirements:**
- Caller must be soul owner
- Soul not already bound

### unbind-soul-from-contract
Releases a soul from contract binding.

**Parameters:**
- `soul-id` (uint): Soul to unbind

**Returns:** Success boolean

**Requirements:**
- Caller must be soul owner
- Soul currently bound

### create-soul-bond
Creates a relationship link between two soul entities.

**Parameters:**
- `first-soul` (uint): First soul ID
- `second-soul` (uint): Second soul ID
- `relationship-type` (uint): Type of relationship (1-10)

**Returns:** Success boolean

**Requirements:**
- Caller must own at least one of the souls
- Souls must be different
- Valid relationship type

## Read-Only Functions

### get-soul
Retrieves complete soul entity data.

**Parameters:**
- `soul-id` (uint): Soul ID to query

**Returns:** Soul data map or none

### get-incarnation
Retrieves specific lifetime incarnation record.

**Parameters:**
- `soul-id` (uint): Soul ID
- `incarnation-number` (uint): Incarnation number

**Returns:** Lifetime data map or none

### get-karma-transaction
Retrieves karma transaction details.

**Parameters:**
- `soul-id` (uint): Soul ID
- `transaction-id` (uint): Transaction ID

**Returns:** Transaction data map or none

### get-soul-bond
Retrieves soul relationship bond data.

**Parameters:**
- `first-soul` (uint): First soul ID
- `second-soul` (uint): Second soul ID

**Returns:** Bond data map or none

### get-owner-souls
Retrieves all souls owned by a principal.

**Parameters:**
- `owner` (principal): Owner address

**Returns:** List of soul IDs or none

### get-event
Retrieves event log entry by ID.

**Parameters:**
- `event-id` (uint): Event ID

**Returns:** Event data map or none

### get-system-stats
Retrieves system-wide statistics.

**Returns:** Map containing total souls, evolution fee, maintenance mode status, and total events

### check-evolution-eligibility
Checks if a soul is eligible for evolution and returns requirements.

**Parameters:**
- `soul-id` (uint): Soul ID
- `target-form` (uint): Target form type

**Returns:** Map with eligibility status, karma requirements, and blocks remaining

## Administrative Functions

### set-maintenance-mode
Toggles system maintenance mode.

**Parameters:**
- `enabled` (bool): Maintenance mode status

**Access:** Contract owner only

### set-evolution-fee
Updates the evolution fee amount.

**Parameters:**
- `new-fee` (uint): New fee amount

**Access:** Contract owner only

**Restrictions:**
- Fee must be between 0 and 100,000,000

### admin-adjust-karma
Administrative function for karma adjustment.

**Parameters:**
- `soul-id` (uint): Target soul ID
- `karma-adjustment` (int): Karma adjustment amount
- `reason` (string-ascii 128): Adjustment reason

**Access:** Contract owner only

**Restrictions:**
- Adjustment must be between -1,000,000 and 1,000,000

## Error Codes

- ERR-UNAUTHORIZED-ACCESS (100): Caller lacks required permissions
- ERR-SOUL-NOT-FOUND (101): Soul ID does not exist
- ERR-ENTITY-ALREADY-EXISTS (102): Entity already exists in system
- ERR-INSUFFICIENT-KARMA (103): Not enough karma for operation
- ERR-INVALID-FORM-TYPE (104): Form type not recognized
- ERR-EVOLUTION-ON-COOLDOWN (105): Evolution cooldown period active
- ERR-INVALID-AMOUNT (106): Amount parameter out of range
- ERR-SOUL-IS-BOUND (107): Soul currently bound to contract
- ERR-INVALID-REALM (108): Realm type not recognized
- ERR-INVALID-PARAMETERS (109): General parameter validation failure

## Data Structures

### Soul Entity
- owner: Principal address
- birth-block: Block height at creation
- current-form: Current form type
- lifetime-count: Number of incarnations
- karma-balance: Current karma points
- current-state: Soul state
- last-evolution-block: Block height of last evolution
- current-realm: Current realm location
- power-level: Accumulated power level
- bound-contract: Optional contract binding
- description: Soul description

### Lifetime History
- form-type: Form during this incarnation
- birth-block: Incarnation start block
- death-block: Incarnation end block (optional)
- karma-earned: Karma accumulated in this lifetime
- realm-location: Realm during incarnation
- achievements: List of achievement strings
- life-story: Narrative description

### Karma Transaction
- amount: Karma amount
- reason: Transaction reason
- block-height: Transaction block
- initiator: Transaction initiator

### Soul Bond
- relationship-type: Type of relationship
- bond-strength: Strength of bond
- established-at: Bond creation block

## Usage Examples

### Creating a Soul
```clarity
(contract-call? .soul-evolution create-soul "A brave warrior's soul")
```

### Evolving a Soul
```clarity
(contract-call? .soul-evolution evolve-soul u1 u4 u3)
;; Evolves soul #1 to Spirit form in Astral realm
```

### Awarding Karma
```clarity
(contract-call? .soul-evolution award-karma u1 100 "Completed heroic quest")
```

### Checking Evolution Eligibility
```clarity
(contract-call? .soul-evolution check-evolution-eligibility u1 u5)
;; Check if soul #1 can evolve to Machine form
```