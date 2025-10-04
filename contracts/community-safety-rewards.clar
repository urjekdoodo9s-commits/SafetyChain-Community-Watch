;; community-safety-rewards
;; Token incentives for community safety participation

;; Token definition
(define-fungible-token safety-token)

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u400))
(define-constant ERR_INSUFFICIENT_BALANCE (err u401))
(define-constant TOTAL_SUPPLY u100000000)

;; Data Maps
(define-map user-balances
  { user: principal }
  { balance: uint }
)

;; Public Functions
(define-public (mint-tokens (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (try! (ft-mint? safety-token amount recipient))
    (map-set user-balances { user: recipient } { balance: amount })
    (ok true)
  )
)

(define-public (transfer-tokens (amount uint) (recipient principal))
  (let ((sender-balance (get balance (default-to { balance: u0 } (map-get? user-balances { user: tx-sender })))))
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
    (try! (ft-transfer? safety-token amount tx-sender recipient))
    (map-set user-balances { user: tx-sender } { balance: (- sender-balance amount) })
    (let ((recipient-balance (get balance (default-to { balance: u0 } (map-get? user-balances { user: recipient })))))
      (map-set user-balances { user: recipient } { balance: (+ recipient-balance amount) })
    )
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-balance (user principal))
  (get balance (default-to { balance: u0 } (map-get? user-balances { user: user })))
)

(define-read-only (get-total-supply)
  TOTAL_SUPPLY
)