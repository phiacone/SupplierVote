
;; title: SupplierVote
;; version: 1.0.0
;; summary: A voting system smart contract for supplier and vendor selection
;; description: This contract allows authorized voters to register suppliers and vote on them for selection

;; traits
;;

;; token definitions
;;

;; constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_SUPPLIER_EXISTS (err u101))
(define-constant ERR_SUPPLIER_NOT_FOUND (err u102))
(define-constant ERR_VOTING_CLOSED (err u103))
(define-constant ERR_ALREADY_VOTED (err u104))
(define-constant ERR_INVALID_VOTE (err u105))

;; data vars
(define-data-var contract-owner principal tx-sender)
(define-data-var voting-active bool true)
(define-data-var next-supplier-id uint u1)

;; data maps
;; Map to store supplier information
(define-map suppliers
  uint
  {
    name: (string-ascii 64),
    description: (string-ascii 256),
    registered-by: principal,
    vote-count: uint,
    active: bool
  }
)

;; Map to track which principals have voted for which suppliers
(define-map votes
  { voter: principal, supplier-id: uint }
  bool
)

;; Map to track if a voter has voted (to prevent multiple votes per person)
(define-map voter-participated
  principal
  bool
)

;; Map to store authorized voters
(define-map authorized-voters
  principal
  bool
)

;; public functions

;; Initialize contract with owner as authorized voter
(define-public (initialize)
  (begin
    (map-set authorized-voters tx-sender true)
    (ok true)
  )
)

;; Add an authorized voter (only contract owner)
(define-public (add-authorized-voter (voter principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (map-set authorized-voters voter true)
    (ok true)
  )
)

;; Remove an authorized voter (only contract owner)
(define-public (remove-authorized-voter (voter principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (map-delete authorized-voters voter)
    (ok true)
  )
)

;; Register a new supplier (only authorized voters)
(define-public (register-supplier (name (string-ascii 64)) (description (string-ascii 256)))
  (let
    (
      (supplier-id (var-get next-supplier-id))
    )
    (begin
      (asserts! (default-to false (map-get? authorized-voters tx-sender)) ERR_UNAUTHORIZED)
      (asserts! (var-get voting-active) ERR_VOTING_CLOSED)

      (map-set suppliers supplier-id
        {
          name: name,
          description: description,
          registered-by: tx-sender,
          vote-count: u0,
          active: true
        }
      )

      (var-set next-supplier-id (+ supplier-id u1))
      (ok supplier-id)
    )
  )
)

;; Vote for a supplier (only authorized voters, one vote per voter)
(define-public (vote-for-supplier (supplier-id uint))
  (let
    (
      (supplier-data (map-get? suppliers supplier-id))
      (voter-key { voter: tx-sender, supplier-id: supplier-id })
    )
    (begin
      (asserts! (default-to false (map-get? authorized-voters tx-sender)) ERR_UNAUTHORIZED)
      (asserts! (var-get voting-active) ERR_VOTING_CLOSED)
      (asserts! (is-some supplier-data) ERR_SUPPLIER_NOT_FOUND)
      (asserts! (not (default-to false (map-get? voter-participated tx-sender))) ERR_ALREADY_VOTED)

      (let
        (
          (current-supplier (unwrap! supplier-data ERR_SUPPLIER_NOT_FOUND))
        )
        (begin
          (asserts! (get active current-supplier) ERR_SUPPLIER_NOT_FOUND)

          ;; Record the vote
          (map-set votes voter-key true)
          (map-set voter-participated tx-sender true)

          ;; Update supplier vote count
          (map-set suppliers supplier-id
            (merge current-supplier { vote-count: (+ (get vote-count current-supplier) u1) })
          )

          (ok true)
        )
      )
    )
  )
)

;; Toggle voting status (only contract owner)
(define-public (toggle-voting)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (var-set voting-active (not (var-get voting-active)))
    (ok (var-get voting-active))
  )
)

;; Deactivate a supplier (only contract owner)
(define-public (deactivate-supplier (supplier-id uint))
  (let
    (
      (supplier-data (map-get? suppliers supplier-id))
    )
    (begin
      (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
      (asserts! (is-some supplier-data) ERR_SUPPLIER_NOT_FOUND)

      (let
        (
          (current-supplier (unwrap! supplier-data ERR_SUPPLIER_NOT_FOUND))
        )
        (begin
          (map-set suppliers supplier-id
            (merge current-supplier { active: false })
          )
          (ok true)
        )
      )
    )
  )
)

;; read only functions

;; Get supplier information by ID
(define-read-only (get-supplier (supplier-id uint))
  (map-get? suppliers supplier-id)
)

;; Check if voting is active
(define-read-only (is-voting-active)
  (var-get voting-active)
)

;; Check if a principal is authorized to vote
(define-read-only (is-authorized-voter (voter principal))
  (default-to false (map-get? authorized-voters voter))
)

;; Check if a voter has already participated
(define-read-only (has-voter-participated (voter principal))
  (default-to false (map-get? voter-participated voter))
)

;; Get the current supplier ID counter
(define-read-only (get-next-supplier-id)
  (var-get next-supplier-id)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; Check if a specific vote exists
(define-read-only (get-vote (voter principal) (supplier-id uint))
  (default-to false (map-get? votes { voter: voter, supplier-id: supplier-id }))
)

;; private functions
;;

