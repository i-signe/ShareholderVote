
;; title: ShareholderVote
;; version: 1.0.0
;; summary: Corporate shareholder voting system for board member elections
;; description: A smart contract that enables shareholders to vote on board member candidates with proper access controls and vote tallying

;; constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-VOTING-CLOSED (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-INVALID-CANDIDATE (err u103))
(define-constant ERR-VOTING-NOT-STARTED (err u104))
(define-constant ERR-INSUFFICIENT-SHARES (err u105))
(define-constant CONTRACT-OWNER tx-sender)

;; data vars
(define-data-var voting-open bool false)
(define-data-var voting-end-block uint u0)
(define-data-var total-candidates uint u0)

;; data maps
(define-map shareholders principal uint) ;; shareholder -> number of shares
(define-map candidates uint {name: (string-ascii 50), votes: uint}) ;; candidate-id -> candidate info
(define-map voter-records principal {voted: bool, candidate-id: uint}) ;; voter -> voting record
(define-map authorized-voters principal bool) ;; authorized voters list

;; public functions

;; Initialize voting session with candidates and duration
(define-public (start-voting (candidate-names (list 10 (string-ascii 50))) (duration-blocks uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (not (var-get voting-open)) ERR-VOTING-CLOSED)
        (var-set voting-open true)
        (var-set voting-end-block (+ block-height duration-blocks))
        (var-set total-candidates (len candidate-names))
        (ok (fold add-candidate candidate-names u1))
    )
)

;; Register a shareholder with their share count
(define-public (register-shareholder (shareholder principal) (shares uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set shareholders shareholder shares)
        (map-set authorized-voters shareholder true)
        (ok true)
    )
)

;; Cast a vote for a candidate
(define-public (vote (candidate-id uint))
    (let (
        (voter tx-sender)
        (shares (default-to u0 (map-get? shareholders voter)))
        (is-authorized (default-to false (map-get? authorized-voters voter)))
        (has-voted (get voted (default-to {voted: false, candidate-id: u0} (map-get? voter-records voter))))
        (candidate-data (map-get? candidates candidate-id))
    )
        (asserts! is-authorized ERR-NOT-AUTHORIZED)
        (asserts! (var-get voting-open) ERR-VOTING-NOT-STARTED)
        (asserts! (<= block-height (var-get voting-end-block)) ERR-VOTING-CLOSED)
        (asserts! (not has-voted) ERR-ALREADY-VOTED)
        (asserts! (> shares u0) ERR-INSUFFICIENT-SHARES)
        (asserts! (is-some candidate-data) ERR-INVALID-CANDIDATE)
        
        ;; Record the vote
        (map-set voter-records voter {voted: true, candidate-id: candidate-id})
        
        ;; Update candidate vote count (weighted by shares)
        (match candidate-data
            candidate-info (map-set candidates candidate-id 
                {name: (get name candidate-info), 
                 votes: (+ (get votes candidate-info) shares)})
            false
        )
        (ok true)
    )
)

;; End voting session
(define-public (end-voting)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (var-get voting-open) ERR-VOTING-NOT-STARTED)
        (var-set voting-open false)
        (ok true)
    )
)

;; read only functions

;; Get voting status
(define-read-only (get-voting-status)
    {
        voting-open: (var-get voting-open),
        voting-end-block: (var-get voting-end-block),
        current-block: block-height,
        total-candidates: (var-get total-candidates)
    }
)

;; Get candidate information
(define-read-only (get-candidate (candidate-id uint))
    (map-get? candidates candidate-id)
)

;; Get all candidates (up to 10)
(define-read-only (get-all-candidates)
    (list 
        (map-get? candidates u1)
        (map-get? candidates u2)
        (map-get? candidates u3)
        (map-get? candidates u4)
        (map-get? candidates u5)
        (map-get? candidates u6)
        (map-get? candidates u7)
        (map-get? candidates u8)
        (map-get? candidates u9)
        (map-get? candidates u10)
    )
)

;; Get shareholder information
(define-read-only (get-shareholder-info (shareholder principal))
    (let (
        (shares (map-get? shareholders shareholder))
        (voting-record (map-get? voter-records shareholder))
        (is-authorized (map-get? authorized-voters shareholder))
    )
        {
            shares: shares,
            voting-record: voting-record,
            authorized: is-authorized
        }
    )
)

;; Get voting results summary
(define-read-only (get-results)
    (let (
        (candidate-1 (map-get? candidates u1))
        (candidate-2 (map-get? candidates u2))
        (candidate-3 (map-get? candidates u3))
        (candidate-4 (map-get? candidates u4))
        (candidate-5 (map-get? candidates u5))
    )
        {
            voting-ended: (not (var-get voting-open)),
            results: (list candidate-1 candidate-2 candidate-3 candidate-4 candidate-5)
        }
    )
)

;; Check if voting is currently active
(define-read-only (is-voting-active)
    (and (var-get voting-open) (<= block-height (var-get voting-end-block)))
)

;; private functions

;; Helper function to add candidates during initialization
(define-private (add-candidate (candidate-name (string-ascii 50)) (candidate-id uint))
    (begin
        (map-set candidates candidate-id {name: candidate-name, votes: u0})
        (+ candidate-id u1)
    )
)
