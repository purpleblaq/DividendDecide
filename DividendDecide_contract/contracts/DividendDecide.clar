
;; title: DividendDecide
;; version: 1.0.0
;; summary: A voting system smart contract for dividend distribution approval
;; description: This contract allows eligible voters to vote on dividend distribution proposals

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-proposal-not-found (err u101))
(define-constant err-voting-closed (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-not-eligible (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-proposal-exists (err u106))

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var voting-threshold uint u51) ;; 51% majority

;; data maps
(define-map proposals uint {
    title: (string-ascii 100),
    description: (string-ascii 500),
    dividend-amount: uint,
    creator: principal,
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    status: (string-ascii 10) ;; "active", "passed", "failed"
})

(define-map votes { proposal-id: uint, voter: principal } bool)
(define-map eligible-voters principal bool)

;; public functions

;; Add an eligible voter (only contract owner)
(define-public (add-eligible-voter (voter principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set eligible-voters voter true))
    )
)

;; Remove an eligible voter (only contract owner)
(define-public (remove-eligible-voter (voter principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete eligible-voters voter))
    )
)

;; Create a new dividend proposal
(define-public (create-proposal 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (dividend-amount uint)
    (voting-duration uint))
    (let
        (
            (proposal-id (+ (var-get proposal-counter) u1))
            (start-block block-height)
            (end-block (+ block-height voting-duration))
        )
        (asserts! (> dividend-amount u0) err-invalid-amount)
        (asserts! (> voting-duration u0) err-invalid-amount)
        (asserts! (is-some (map-get? eligible-voters tx-sender)) err-not-eligible)
        
        (map-set proposals proposal-id {
            title: title,
            description: description,
            dividend-amount: dividend-amount,
            creator: tx-sender,
            start-block: start-block,
            end-block: end-block,
            votes-for: u0,
            votes-against: u0,
            status: "active"
        })
        
        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (voter tx-sender)
            (has-voted (is-some (map-get? votes { proposal-id: proposal-id, voter: voter })))
        )
        (asserts! (is-some (map-get? eligible-voters voter)) err-not-eligible)
        (asserts! (not has-voted) err-already-voted)
        (asserts! (<= block-height (get end-block proposal)) err-voting-closed)
        (asserts! (is-eq (get status proposal) "active") err-voting-closed)
        
        ;; Record the vote
        (map-set votes { proposal-id: proposal-id, voter: voter } vote-for)
        
        ;; Update vote counts
        (if vote-for
            (map-set proposals proposal-id 
                (merge proposal { votes-for: (+ (get votes-for proposal) u1) }))
            (map-set proposals proposal-id 
                (merge proposal { votes-against: (+ (get votes-against proposal) u1) }))
        )
        
        (ok true)
    )
)

;; Finalize a proposal (can be called by anyone after voting ends)
(define-public (finalize-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (votes-for (get votes-for proposal))
            (percentage (if (> total-votes u0) (/ (* votes-for u100) total-votes) u0))
        )
        (asserts! (> block-height (get end-block proposal)) err-voting-closed)
        (asserts! (is-eq (get status proposal) "active") err-voting-closed)
        
        (if (>= percentage (var-get voting-threshold))
            (map-set proposals proposal-id (merge proposal { status: "passed" }))
            (map-set proposals proposal-id (merge proposal { status: "failed" }))
        )
        
        (ok true)
    )
)

;; Set voting threshold (only contract owner)
(define-public (set-voting-threshold (threshold uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (and (> threshold u0) (<= threshold u100)) err-invalid-amount)
        (ok (var-set voting-threshold threshold))
    )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get voter status for a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Check if address is eligible to vote
(define-read-only (is-eligible-voter (voter principal))
    (default-to false (map-get? eligible-voters voter))
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
    (var-get proposal-counter)
)

;; Get current voting threshold
(define-read-only (get-voting-threshold)
    (var-get voting-threshold)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    contract-owner
)

;; Check if proposal is active
(define-read-only (is-proposal-active (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (and 
            (is-eq (get status proposal) "active")
            (<= block-height (get end-block proposal)))
        false
    )
)

;; Get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (let
            (
                (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
                (votes-for (get votes-for proposal))
                (percentage (if (> total-votes u0) (/ (* votes-for u100) total-votes) u0))
            )
            (some {
                total-votes: total-votes,
                votes-for: votes-for,
                votes-against: (get votes-against proposal),
                percentage-for: percentage,
                status: (get status proposal)
            })
        )
        none
    )
)

;; private functions
;;
