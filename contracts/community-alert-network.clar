;; community-alert-network
;; Real-time safety alerts for community threats

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_NOT_FOUND (err u301))

;; Data Maps
(define-map alerts
  { alert-id: uint }
  { creator: principal, title: (string-ascii 100), active: bool }
)

;; Data Variables
(define-data-var next-alert-id uint u1)

;; Public Functions
(define-public (create-alert (title (string-ascii 100)))
  (let ((alert-id (var-get next-alert-id)))
    (map-set alerts 
      { alert-id: alert-id }
      { creator: tx-sender, title: title, active: true }
    )
    (var-set next-alert-id (+ alert-id u1))
    (ok alert-id)
  )
)

(define-public (resolve-alert (alert-id uint))
  (match (map-get? alerts { alert-id: alert-id })
    alert (begin
      (map-set alerts 
        { alert-id: alert-id }
        (merge alert { active: false })
      )
      (ok true)
    )
    (err ERR_NOT_FOUND)
  )
)

;; Read-only functions
(define-read-only (get-alert (alert-id uint))
  (map-get? alerts { alert-id: alert-id })
)