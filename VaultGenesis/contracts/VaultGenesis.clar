;; VaultGenesis - A Bitcoin-native savings and yield farming platform on Stacks
;; This contract manages depositor accounts, vault strategies, and distribution rewards

(define-constant VAULT-ADMIN tx-sender)
(define-constant ERR-NOT-ADMIN (err u401))
(define-constant ERR-INSUFFICIENT-DEPOSIT (err u402))
(define-constant ERR-INVALID-STRATEGY (err u403))
(define-constant ERR-ALREADY-CLAIMED (err u404))
(define-constant ERR-STRATEGY-INACTIVE (err u405))

;; Data structures
(define-map depositors
  { depositor: principal }
  {
    tier-level: uint,
    loyalty-points: uint,
    vault-balance: uint,
    deposits-total: uint,
    last-withdrawal: uint
  }
)

(define-map strategies
  { strategy-id: uint }
  {
    name: (string-ascii 50),
    yield-rate: uint,
    risk-profile: uint,
    is-enabled: bool
  }
)

(define-map depositor-strategy-record
  { depositor: principal, strategy-id: uint }
  {
    allocation-amount: uint,
    yield-earned: bool,
    claim-block: uint
  }
)

(define-data-var strategy-index uint u0)
(define-data-var total-yield-distributed uint u0)

;; Initialize a new depositor
(define-public (initialize-depositor)
  (let ((depositor-exists (map-get? depositors { depositor: tx-sender })))
    (if (is-some depositor-exists)
      (err u406) ;; Depositor already registered
      (ok (map-set depositors
        { depositor: tx-sender }
        {
          tier-level: u1,
          loyalty-points: u0,
          vault-balance: u0,
          deposits-total: u0,
          last-withdrawal: u0
        }
      ))
    )
  )
)

;; Create a new strategy (admin only)
(define-public (create-strategy (name (string-ascii 50)) (yield-rate uint) (risk-profile uint))
  (if (is-eq tx-sender VAULT-ADMIN)
    (let ((new-strategy-id (var-get strategy-index)))
      (map-set strategies
        { strategy-id: new-strategy-id }
        {
          name: name,
          yield-rate: yield-rate,
          risk-profile: risk-profile,
          is-enabled: true
        }
      )
      (var-set strategy-index (+ new-strategy-id u1))
      (ok new-strategy-id)
    )
    ERR-NOT-ADMIN
  )
)

;; Allocate funds to strategy
(define-public (allocate-to-strategy (strategy-id uint))
  (let ((strategy (map-get? strategies { strategy-id: strategy-id })))
    (if (is-none strategy)
      ERR-INVALID-STRATEGY
      (if (not (get is-enabled (unwrap! strategy ERR-INVALID-STRATEGY)))
        ERR-STRATEGY-INACTIVE
        (ok (map-set depositor-strategy-record
          { depositor: tx-sender, strategy-id: strategy-id }
          {
            allocation-amount: u0,
            yield-earned: false,
            claim-block: u0
          }
        ))
      )
    )
  )
)

;; Harvest yield and earn rewards
(define-public (harvest-yield (strategy-id uint) (harvest-amount uint))
  (let (
    (strategy (map-get? strategies { strategy-id: strategy-id }))
    (depositor (map-get? depositors { depositor: tx-sender }))
    (record (map-get? depositor-strategy-record { depositor: tx-sender, strategy-id: strategy-id }))
  )
    (if (is-none strategy)
      ERR-INVALID-STRATEGY
      (if (is-none depositor)
        (err u407) ;; Depositor not registered
        (if (is-none record)
          (err u408) ;; Not allocated to strategy
          (if (get yield-earned (unwrap! record ERR-STRATEGY-INACTIVE))
            ERR-ALREADY-CLAIMED
            (let (
              (payout (get yield-rate (unwrap! strategy ERR-INVALID-STRATEGY)))
              (current-depositor (unwrap! depositor (err u407)))
              (new-loyalty (+ (get loyalty-points current-depositor) u30))
              (new-balance (+ (get vault-balance current-depositor) payout))
              (new-tier (/ new-loyalty u100))
            )
              (map-set depositor-strategy-record
                { depositor: tx-sender, strategy-id: strategy-id }
                {
                  allocation-amount: u100,
                  yield-earned: true,
                  claim-block: u1
                }
              )
              (map-set depositors
                { depositor: tx-sender }
                {
                  tier-level: (if (> new-tier (get tier-level current-depositor)) new-tier (get tier-level current-depositor)),
                  loyalty-points: new-loyalty,
                  vault-balance: new-balance,
                  deposits-total: (+ (get deposits-total current-depositor) u1),
                  last-withdrawal: u0
                }
              )
              (var-set total-yield-distributed (+ (var-get total-yield-distributed) payout))
              (ok { payout: payout, new-tier: new-tier })
            )
          )
        )
      )
    )
  )
)

;; Withdraw vault balance
(define-public (withdraw-vault-funds)
  (let ((depositor (map-get? depositors { depositor: tx-sender })))
    (if (is-none depositor)
      (err u407)
      (let ((available-balance (get vault-balance (unwrap! depositor (err u407)))))
        (if (> available-balance u0)
          (ok {
            withdrawn-amount: available-balance,
            remaining-balance: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-depositor-profile (depositor principal))
  (map-get? depositors { depositor: depositor })
)

(define-read-only (get-strategy-details (strategy-id uint))
  (map-get? strategies { strategy-id: strategy-id })
)

(define-read-only (get-depositor-strategy-record (depositor principal) (strategy-id uint))
  (map-get? depositor-strategy-record { depositor: depositor, strategy-id: strategy-id })
)

(define-read-only (get-total-yield-distributed)
  (var-get total-yield-distributed)
)