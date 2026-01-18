;; Soul Evolution Protocol Smart Contract
;; A blockchain-based digital consciousness management system that enables the creation,
;; evolution, and tracking of soul entities through multiple incarnations across different
;; dimensional realms. Features include karma-based progression, form transformation,
;; relationship mapping, and comprehensive historical record keeping.

;; Error codes for validation and authorization failures
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-SOUL-NOT-FOUND (err u101))
(define-constant ERR-ENTITY-ALREADY-EXISTS (err u102))
(define-constant ERR-INSUFFICIENT-KARMA (err u103))
(define-constant ERR-INVALID-FORM-TYPE (err u104))
(define-constant ERR-EVOLUTION-ON-COOLDOWN (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-SOUL-IS-BOUND (err u107))
(define-constant ERR-INVALID-REALM (err u108))
(define-constant ERR-INVALID-PARAMETERS (err u109))

;; Contract ownership and core configuration
(define-constant contract-owner tx-sender)
(define-constant minimum-evolution-karma u100)
(define-constant blocks-between-evolutions u144)

;; Soul entity states
(define-constant state-active u1)
(define-constant state-dormant u2)
(define-constant state-evolving u3)
(define-constant state-bound u4)

;; Available form types for soul manifestation
(define-constant form-human u1)
(define-constant form-beast u2)
(define-constant form-plant u3)
(define-constant form-spirit u4)
(define-constant form-machine u5)

;; Dimensional realm classifications
(define-constant realm-physical u1)
(define-constant realm-digital u2)
(define-constant realm-astral u3)
(define-constant realm-void u4)

;; Global state management variables
(define-data-var maintenance-mode-enabled bool false)
(define-data-var souls-created-count uint u0)
(define-data-var evolution-fee uint u1000000)
(define-data-var event-counter uint u0)

;; Core soul entity data structure with comprehensive tracking
(define-map soul-entities
  { soul-id: uint }
  {
    owner: principal,
    birth-block: uint,
    current-form: uint,
    lifetime-count: uint,
    karma-balance: int,
    current-state: uint,
    last-evolution-block: uint,
    current-realm: uint,
    power-level: uint,
    bound-contract: (optional principal),
    description: (string-ascii 256)
  }
)

;; Historical incarnation tracking for each soul lifecycle
(define-map lifetime-history
  { soul-id: uint, incarnation-number: uint }
  {
    form-type: uint,
    birth-block: uint,
    death-block: (optional uint),
    karma-earned: int,
    realm-location: uint,
    achievements: (list 10 (string-ascii 64)),
    life-story: (string-ascii 512)
  }
)

;; Comprehensive karma transaction history
(define-map karma-transactions
  { soul-id: uint, transaction-id: uint }
  {
    amount: int,
    reason: (string-ascii 128),
    block-height: uint,
    initiator: principal
  }
)

;; Soul-to-soul relationship database
(define-map soul-bonds
  { first-soul: uint, second-soul: uint }
  {
    relationship-type: uint,
    bond-strength: uint,
    established-at: uint
  }
)

;; Transaction ID sequencing per soul entity
(define-map soul-tx-counters
  { soul-id: uint }
  { next-id: uint }
)

;; Owner's soul collection indexing
(define-map principal-soul-list
  { owner: principal }
  { soul-list: (list 100 uint) }
)

;; System-wide event audit trail
(define-map system-events
  { event-id: uint }
  {
    soul-id: uint,
    event-type: (string-ascii 64),
    event-description: (string-ascii 256),
    block-height: uint,
    metadata: (string-ascii 512)
  }
)

;; Check if system is in maintenance mode
(define-private (is-maintenance-active)
  (var-get maintenance-mode-enabled)
)

;; Generate unique soul identifier
(define-private (generate-soul-id)
  (let ((current-count (var-get souls-created-count)))
    (var-set souls-created-count (+ current-count u1))
    (+ current-count u1)
  )
)

;; Validate soul ID exists in system
(define-private (soul-id-exists (soul-id uint))
  (and (> soul-id u0) (<= soul-id (var-get souls-created-count)))
)

;; Validate form type is within acceptable range
(define-private (valid-form-type (form-type uint))
  (and 
    (>= form-type form-human)
    (<= form-type form-machine)
  )
)

;; Validate realm type is recognized
(define-private (valid-realm-type (realm uint))
  (and 
    (>= realm realm-physical)
    (<= realm realm-void)
  )
)

;; Validate relationship type code
(define-private (valid-relationship-type (relationship-type uint))
  (and (>= relationship-type u1) (<= relationship-type u10))
)

;; Validate karma amount is reasonable
(define-private (valid-karma-value (karma-amount int))
  (and (> karma-amount 0) (< karma-amount 1000000))
)

;; Validate fee amount is acceptable
(define-private (valid-fee-value (fee-amount uint))
  (and (>= fee-amount u0) (<= fee-amount u100000000))
)

;; Calculate evolution cost based on target form complexity
(define-private (compute-evolution-cost (target-form uint))
  (to-int
    (if (is-eq target-form form-spirit)
      (* minimum-evolution-karma u3)
      (if (is-eq target-form form-machine)
        (* minimum-evolution-karma u2)
        minimum-evolution-karma
      )
    )
  )
)

;; Retrieve transaction counter for soul
(define-private (fetch-tx-counter (soul-id uint))
  (default-to u0 (get next-id (map-get? soul-tx-counters { soul-id: soul-id })))
)

;; Increment transaction counter and return new ID
(define-private (increment-tx-counter (soul-id uint))
  (let ((current-counter (fetch-tx-counter soul-id)))
    (map-set soul-tx-counters 
      { soul-id: soul-id }
      { next-id: (+ current-counter u1) }
    )
    (+ current-counter u1)
  )
)

;; Add soul to principal's collection
(define-private (register-soul-to-principal (owner principal) (soul-id uint))
  (let ((existing-souls (default-to (list) (get soul-list (map-get? principal-soul-list { owner: owner })))))
    (map-set principal-soul-list
      { owner: owner }
      { soul-list: (unwrap-panic (as-max-len? (append existing-souls soul-id) u100)) }
    )
  )
)

;; Log system event for audit purposes
(define-private (log-system-event (soul-id uint) (event-type (string-ascii 64)) (description (string-ascii 256)) (metadata (string-ascii 512)))
  (let ((next-event-id (+ (var-get event-counter) u1)))
    (if (soul-id-exists soul-id)
      (begin
        (var-set event-counter next-event-id)
        (map-set system-events
          { event-id: next-event-id }
          {
            soul-id: soul-id,
            event-type: event-type,
            event-description: description,
            block-height: block-height,
            metadata: metadata
          }
        )
        next-event-id
      )
      u0
    )
  )
)

;; Initialize new soul entity in the system
(define-public (create-soul (soul-description (string-ascii 256)))
  (let ((new-soul-id (generate-soul-id))
        (safe-description (if (> (len soul-description) u0) soul-description "A newly awakened soul")))
    (asserts! (not (is-maintenance-active)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (<= (len soul-description) u256) ERR-INVALID-PARAMETERS)
    
    (map-set soul-entities
      { soul-id: new-soul-id }
      {
        owner: tx-sender,
        birth-block: block-height,
        current-form: form-human,
        lifetime-count: u1,
        karma-balance: 0,
        current-state: state-active,
        last-evolution-block: block-height,
        current-realm: realm-physical,
        power-level: u100,
        bound-contract: none,
        description: safe-description
      }
    )
    
    (register-soul-to-principal tx-sender new-soul-id)
    (log-system-event new-soul-id "soul-created" "New soul entity initialized" safe-description)
    (ok new-soul-id)
  )
)

;; Transform soul to new form and relocate to different realm
(define-public (evolve-soul (soul-id uint) (new-form uint) (new-realm uint))
  (let ((soul-record (unwrap! (map-get? soul-entities { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (required-karma (compute-evolution-cost new-form)))
    (asserts! (not (is-maintenance-active)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (soul-id-exists soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner soul-record) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (valid-form-type new-form) ERR-INVALID-FORM-TYPE)
    (asserts! (valid-realm-type new-realm) ERR-INVALID-REALM)
    (asserts! (>= (get karma-balance soul-record) required-karma) ERR-INSUFFICIENT-KARMA)
    (asserts! (>= block-height (+ (get last-evolution-block soul-record) blocks-between-evolutions)) ERR-EVOLUTION-ON-COOLDOWN)
    (asserts! (is-none (get bound-contract soul-record)) ERR-SOUL-IS-BOUND)
    
    ;; Finalize current incarnation
    (match (map-get? lifetime-history { soul-id: soul-id, incarnation-number: (get lifetime-count soul-record) })
      current-lifetime
      (map-set lifetime-history
        { soul-id: soul-id, incarnation-number: (get lifetime-count soul-record) }
        (merge current-lifetime { death-block: (some block-height) })
      )
      true
    )
    
    ;; Update soul with evolved attributes
    (map-set soul-entities
      { soul-id: soul-id }
      (merge soul-record {
        current-form: new-form,
        lifetime-count: (+ (get lifetime-count soul-record) u1),
        karma-balance: (- (get karma-balance soul-record) required-karma),
        current-state: state-active,
        last-evolution-block: block-height,
        current-realm: new-realm,
        power-level: (+ (get power-level soul-record) u10)
      })
    )
    
    ;; Initialize new incarnation record
    (map-set lifetime-history
      { soul-id: soul-id, incarnation-number: (+ (get lifetime-count soul-record) u1) }
      {
        form-type: new-form,
        birth-block: block-height,
        death-block: none,
        karma-earned: 0,
        realm-location: new-realm,
        achievements: (list),
        life-story: ""
      }
    )
    
    (log-system-event soul-id "soul-evolved" "Soul evolved to new form" 
      (concat (concat "Form: " (convert-uint-to-string new-form)) 
              (concat ", Realm: " (convert-uint-to-string new-realm))))
    (ok true)
  )
)

;; Grant karma points to soul entity
(define-public (award-karma (soul-id uint) (karma-amount int) (reason (string-ascii 128)))
  (let ((soul-record (unwrap! (map-get? soul-entities { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (safe-reason (if (> (len reason) u0) reason "Karma awarded"))
        (transaction-id (increment-tx-counter soul-id)))
    (asserts! (not (is-maintenance-active)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (soul-id-exists soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (valid-karma-value karma-amount) ERR-INVALID-AMOUNT)
    (asserts! (<= (len reason) u128) ERR-INVALID-PARAMETERS)
    
    ;; Update karma balance
    (map-set soul-entities
      { soul-id: soul-id }
      (merge soul-record {
        karma-balance: (+ (get karma-balance soul-record) karma-amount)
      })
    )
    
    ;; Record transaction in ledger
    (map-set karma-transactions
      { soul-id: soul-id, transaction-id: transaction-id }
      {
        amount: karma-amount,
        reason: safe-reason,
        block-height: block-height,
        initiator: tx-sender
      }
    )
    
    ;; Update current lifetime karma tracking
    (match (map-get? lifetime-history { soul-id: soul-id, incarnation-number: (get lifetime-count soul-record) })
      current-lifetime
      (map-set lifetime-history
        { soul-id: soul-id, incarnation-number: (get lifetime-count soul-record) }
        (merge current-lifetime { karma-earned: (+ (get karma-earned current-lifetime) karma-amount) })
      )
      true
    )
    
    (log-system-event soul-id "karma-awarded" safe-reason (convert-int-to-string karma-amount))
    (ok true)
  )
)

;; Transfer soul ownership to different principal
(define-public (transfer-soul (soul-id uint) (new-owner principal))
  (let ((soul-record (unwrap! (map-get? soul-entities { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (is-maintenance-active)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (soul-id-exists soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner soul-record) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-none (get bound-contract soul-record)) ERR-SOUL-IS-BOUND)
    (asserts! (not (is-eq new-owner tx-sender)) ERR-INVALID-PARAMETERS)
    
    (map-set soul-entities
      { soul-id: soul-id }
      (merge soul-record { owner: new-owner })
    )
    
    (register-soul-to-principal new-owner soul-id)
    (log-system-event soul-id "ownership-transferred" "Soul transferred to new owner" 
      (convert-principal-to-string new-owner))
    (ok true)
  )
)

;; Bind soul to external contract for special operations
(define-public (bind-soul-to-contract (soul-id uint) (contract principal))
  (let ((soul-record (unwrap! (map-get? soul-entities { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (is-maintenance-active)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (soul-id-exists soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner soul-record) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-none (get bound-contract soul-record)) ERR-SOUL-IS-BOUND)
    (asserts! (not (is-eq contract tx-sender)) ERR-INVALID-PARAMETERS)
    
    (map-set soul-entities
      { soul-id: soul-id }
      (merge soul-record { 
        bound-contract: (some contract),
        current-state: state-bound
      })
    )
    
    (log-system-event soul-id "soul-bound" "Soul bound to contract" 
      (convert-principal-to-string contract))
    (ok true)
  )
)

;; Release soul from contract binding
(define-public (unbind-soul-from-contract (soul-id uint))
  (let ((soul-record (unwrap! (map-get? soul-entities { soul-id: soul-id }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (is-maintenance-active)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (soul-id-exists soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (get owner soul-record) tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-some (get bound-contract soul-record)) ERR-SOUL-NOT-FOUND)
    
    (map-set soul-entities
      { soul-id: soul-id }
      (merge soul-record { 
        bound-contract: none,
        current-state: state-active
      })
    )
    
    (log-system-event soul-id "soul-unbound" "Soul released from contract" "")
    (ok true)
  )
)

;; Create relationship link between two soul entities
(define-public (create-soul-bond (first-soul uint) (second-soul uint) (relationship-type uint))
  (let ((first-record (unwrap! (map-get? soul-entities { soul-id: first-soul }) ERR-SOUL-NOT-FOUND))
        (second-record (unwrap! (map-get? soul-entities { soul-id: second-soul }) ERR-SOUL-NOT-FOUND)))
    (asserts! (not (is-maintenance-active)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (soul-id-exists first-soul) ERR-INVALID-PARAMETERS)
    (asserts! (soul-id-exists second-soul) ERR-INVALID-PARAMETERS)
    (asserts! (not (is-eq first-soul second-soul)) ERR-INVALID-PARAMETERS)
    (asserts! (valid-relationship-type relationship-type) ERR-INVALID-PARAMETERS)
    (asserts! (or (is-eq (get owner first-record) tx-sender) (is-eq (get owner second-record) tx-sender)) ERR-UNAUTHORIZED-ACCESS)
    
    (map-set soul-bonds
      { first-soul: first-soul, second-soul: second-soul }
      {
        relationship-type: relationship-type,
        bond-strength: u1,
        established-at: block-height
      }
    )
    
    (log-system-event first-soul "bond-created" "Soul relationship established" 
      (concat "Connected to soul: " (convert-uint-to-string second-soul)))
    (ok true)
  )
)

;; Retrieve complete soul entity data
(define-read-only (get-soul (soul-id uint))
  (if (soul-id-exists soul-id)
    (map-get? soul-entities { soul-id: soul-id })
    none
  )
)

;; Retrieve specific lifetime incarnation record
(define-read-only (get-incarnation (soul-id uint) (incarnation-number uint))
  (if (and (soul-id-exists soul-id) (> incarnation-number u0))
    (map-get? lifetime-history { soul-id: soul-id, incarnation-number: incarnation-number })
    none
  )
)

;; Retrieve karma transaction details
(define-read-only (get-karma-transaction (soul-id uint) (transaction-id uint))
  (if (and (soul-id-exists soul-id) (> transaction-id u0))
    (map-get? karma-transactions { soul-id: soul-id, transaction-id: transaction-id })
    none
  )
)

;; Retrieve soul relationship bond data
(define-read-only (get-soul-bond (first-soul uint) (second-soul uint))
  (if (and (soul-id-exists first-soul) (soul-id-exists second-soul))
    (map-get? soul-bonds { first-soul: first-soul, second-soul: second-soul })
    none
  )
)

;; Retrieve all souls owned by principal
(define-read-only (get-owner-souls (owner principal))
  (map-get? principal-soul-list { owner: owner })
)

;; Retrieve event log entry by ID
(define-read-only (get-event (event-id uint))
  (if (> event-id u0)
    (map-get? system-events { event-id: event-id })
    none
  )
)

;; Retrieve system-wide statistics
(define-read-only (get-system-stats)
  {
    total-souls: (var-get souls-created-count),
    evolution-fee: (var-get evolution-fee),
    maintenance-mode: (var-get maintenance-mode-enabled),
    total-events: (var-get event-counter)
  }
)

;; Check evolution eligibility and requirements
(define-read-only (check-evolution-eligibility (soul-id uint) (target-form uint))
  (if (and (soul-id-exists soul-id) (valid-form-type target-form))
    (match (map-get? soul-entities { soul-id: soul-id })
      soul-record
      (let ((required-karma (compute-evolution-cost target-form)))
        {
          is-eligible: (and 
            (>= (get karma-balance soul-record) required-karma)
            (>= block-height (+ (get last-evolution-block soul-record) blocks-between-evolutions))
            (is-none (get bound-contract soul-record))
          ),
          karma-required: required-karma,
          karma-available: (get karma-balance soul-record),
          blocks-remaining: (if (>= block-height (+ (get last-evolution-block soul-record) blocks-between-evolutions))
            u0
            (- (+ (get last-evolution-block soul-record) blocks-between-evolutions) block-height)
          )
        }
      )
      { is-eligible: false, karma-required: 0, karma-available: 0, blocks-remaining: u0 }
    )
    { is-eligible: false, karma-required: 0, karma-available: 0, blocks-remaining: u0 }
  )
)

;; Toggle maintenance mode on or off
(define-public (set-maintenance-mode (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (var-set maintenance-mode-enabled enabled)
    (ok true)
  )
)

;; Update evolution fee amount
(define-public (set-evolution-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (valid-fee-value new-fee) ERR-INVALID-AMOUNT)
    (var-set evolution-fee new-fee)
    (ok true)
  )
)

;; Administrative karma adjustment for soul entity
(define-public (admin-adjust-karma (soul-id uint) (karma-adjustment int) (reason (string-ascii 128)))
  (let ((soul-record (unwrap! (map-get? soul-entities { soul-id: soul-id }) ERR-SOUL-NOT-FOUND))
        (safe-reason (if (> (len reason) u0) reason "Admin karma adjustment"))
        (transaction-id (increment-tx-counter soul-id)))
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (soul-id-exists soul-id) ERR-INVALID-PARAMETERS)
    (asserts! (and (>= karma-adjustment -1000000) (<= karma-adjustment 1000000)) ERR-INVALID-AMOUNT)
    (asserts! (<= (len reason) u128) ERR-INVALID-PARAMETERS)
    
    (map-set soul-entities
      { soul-id: soul-id }
      (merge soul-record {
        karma-balance: (+ (get karma-balance soul-record) karma-adjustment)
      })
    )
    
    (map-set karma-transactions
      { soul-id: soul-id, transaction-id: transaction-id }
      {
        amount: karma-adjustment,
        reason: safe-reason,
        block-height: block-height,
        initiator: tx-sender
      }
    )
    
    (log-system-event soul-id "admin-karma-adjustment" safe-reason (convert-int-to-string karma-adjustment))
    (ok true)
  )
)

;; Convert unsigned integer to string representation
(define-private (convert-uint-to-string (value uint))
  (if (is-eq value u0) "0"
    (if (is-eq value u1) "1"
      (if (is-eq value u2) "2"
        (if (is-eq value u3) "3"
          (if (is-eq value u4) "4"
            (if (is-eq value u5) "5"
              (if (is-eq value u6) "6"
                (if (is-eq value u7) "7"
                  (if (is-eq value u8) "8"
                    (if (is-eq value u9) "9"
                      "NUMBER"
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Convert signed integer to string representation
(define-private (convert-int-to-string (value int))
  (if (> value 0)
    (convert-uint-to-string (to-uint value))
    (concat "-" (convert-uint-to-string (to-uint (- value))))
  )
)

;; Convert principal to string representation
(define-private (convert-principal-to-string (address principal))
  "ADDRESS"
)