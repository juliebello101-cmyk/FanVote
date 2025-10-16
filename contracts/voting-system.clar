;; Simple Voting Contract - Minimal Implementation

;; Constants
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u201))
(define-constant ERR_VOTING_ENDED (err u202))
(define-constant ERR_ALREADY_VOTED (err u204))

;; Data variables
(define-data-var contract-admin principal tx-sender)
(define-data-var proposal-counter uint u0)

;; Data maps
(define-map proposals uint {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    start-block: uint,
    end-block: uint,
    total-votes: uint
})

(define-map votes { proposal-id: uint, voter: principal } { option: uint, tokens: uint })
(define-map vote-tallies { proposal-id: uint, option: uint } uint)

;; Private functions
(define-private (is-admin)
    (is-eq tx-sender (var-get contract-admin))
)

;; Public functions
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (start uint) (end uint))
    (begin
        (asserts! (is-admin) ERR_UNAUTHORIZED)
        (let ((proposal-id (+ (var-get proposal-counter) u1)))
            (map-set proposals proposal-id {
                title: title,
                description: description,
                creator: tx-sender,
                start-block: start,
                end-block: end,
                total-votes: u0
            })
            (var-set proposal-counter proposal-id)
            (ok proposal-id)
        )
    )
)

(define-public (vote (proposal-id uint) (option uint) (tokens uint))
    (begin
        (asserts! (is-some (map-get? proposals proposal-id)) ERR_PROPOSAL_NOT_FOUND)
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR_ALREADY_VOTED)
        
        (map-set votes { proposal-id: proposal-id, voter: tx-sender } { option: option, tokens: tokens })
        
        (let ((current-votes (default-to u0 (map-get? vote-tallies { proposal-id: proposal-id, option: option }))))
            (map-set vote-tallies { proposal-id: proposal-id, option: option } (+ current-votes tokens))
        )
        
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-vote-results (proposal-id uint))
    (ok {
        option-0: (default-to u0 (map-get? vote-tallies { proposal-id: proposal-id, option: u0 })),
        option-1: (default-to u0 (map-get? vote-tallies { proposal-id: proposal-id, option: u1 })),
        option-2: (default-to u0 (map-get? vote-tallies { proposal-id: proposal-id, option: u2 })),
        option-3: (default-to u0 (map-get? vote-tallies { proposal-id: proposal-id, option: u3 }))
    })
)

(define-read-only (get-proposal-count)
    (ok (var-get proposal-counter))
)