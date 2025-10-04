;; incident-reporting-system
;; Anonymous crime and safety incident reporting system

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_NOT_FOUND (err u201))

;; Data Maps
(define-map incidents
  { incident-id: uint }
  { reporter: principal, category: (string-ascii 20), verified: bool }
)

;; Data Variables
(define-data-var next-incident-id uint u1)

;; Public Functions
(define-public (report-incident (category (string-ascii 20)))
  (let ((incident-id (var-get next-incident-id)))
    (map-set incidents 
      { incident-id: incident-id }
      { reporter: tx-sender, category: category, verified: false }
    )
    (var-set next-incident-id (+ incident-id u1))
    (ok incident-id)
  )
)

(define-public (verify-incident (incident-id uint))
  (match (map-get? incidents { incident-id: incident-id })
    incident (begin
      (map-set incidents 
        { incident-id: incident-id }
        (merge incident { verified: true })
      )
      (ok true)
    )
    (err ERR_NOT_FOUND)
  )
)

;; Read-only functions
(define-read-only (get-incident (incident-id uint))
  (map-get? incidents { incident-id: incident-id })
)