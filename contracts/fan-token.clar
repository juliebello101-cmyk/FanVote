;; title: fan-token
;; version: 1.0.0
;; summary: Fan Token Management System for Community Voting
;; description: A comprehensive token system that allows team administrators to mint and distribute
;;              voting tokens to fans, enabling token-weighted community governance.

;; ===== CONSTANTS =====

;; Error codes for better error handling
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_BALANCE (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_INVALID_RECIPIENT (err u103))
(define-constant ERR_CONTRACT_PAUSED (err u104))
(define-constant ERR_MINT_LIMIT_EXCEEDED (err u105))
(define-constant ERR_BURN_FAILED (err u106))

;; Token configuration constants
(define-constant MAX_SUPPLY u1000000) ;; Maximum tokens that can be minted
(define-constant INITIAL_SUPPLY u0)
(define-constant TOKEN_NAME "FanVote Token")
(define-constant TOKEN_SYMBOL "FVT")
(define-constant TOKEN_DECIMALS u6)

;; ===== DATA VARIABLES =====

;; Contract administrator (can mint tokens, manage settings)
(define-data-var contract-admin principal tx-sender)

;; Total supply tracking
(define-data-var total-supply uint INITIAL_SUPPLY)

;; Contract pause state for emergency stops
(define-data-var contract-paused bool false)

;; Minting controls
(define-data-var minting-enabled bool true)
(define-data-var max-mint-per-tx uint u10000)

;; Token metadata
(define-data-var token-uri (optional (string-ascii 256)) none)

;; ===== DATA MAPS =====

;; Token balances for each address
(define-map token-balances principal uint)

;; Transfer allowances (for future extensibility)
(define-map allowances { owner: principal, spender: principal } uint)

;; Minting history for audit trail
(define-map mint-history uint { recipient: principal, amount: uint, minter: principal })
(define-data-var mint-count uint u0)

;; Burn history for audit trail
(define-map burn-history uint { owner: principal, amount: uint, burner: principal })
(define-data-var burn-count uint u0)

;; ===== PRIVATE FUNCTIONS =====

;; Check if caller is contract administrator
(define-private (is-admin (caller principal))
    (is-eq caller (var-get contract-admin))
)

;; Check if contract is not paused
(define-private (is-not-paused)
    (not (var-get contract-paused))
)

;; Validate amount is positive and within reasonable limits
(define-private (is-valid-amount (amount uint))
    (and (> amount u0) (<= amount (var-get max-mint-per-tx)))
)

;; Get current balance for a principal (returns 0 if no balance exists)
(define-private (get-balance-or-default (owner principal))
    (default-to u0 (map-get? token-balances owner))
)

;; Update balance in map
(define-private (set-balance (owner principal) (new-balance uint))
    (if (> new-balance u0)
        (map-set token-balances owner new-balance)
        (map-delete token-balances owner)
    )
)

;; Record mint transaction in history
(define-private (record-mint (recipient principal) (amount uint))
    (let ((count (+ (var-get mint-count) u1)))
        (map-set mint-history count {
            recipient: recipient,
            amount: amount,
            minter: tx-sender
        })
        (var-set mint-count count)
        true
    )
)

;; Record burn transaction in history
(define-private (record-burn (owner principal) (amount uint))
    (let ((count (+ (var-get burn-count) u1)))
        (map-set burn-history count {
            owner: owner,
            amount: amount,
            burner: tx-sender
        })
        (var-set burn-count count)
        true
    )
)

;; ===== PUBLIC FUNCTIONS =====

;; Mint tokens to a recipient (admin only)
(define-public (mint-tokens (recipient principal) (amount uint))
    (begin
        ;; Security checks
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-not-paused) ERR_CONTRACT_PAUSED)
        (asserts! (var-get minting-enabled) ERR_UNAUTHORIZED)
        (asserts! (is-valid-amount amount) ERR_INVALID_AMOUNT)
        (asserts! (not (is-eq recipient tx-sender)) ERR_INVALID_RECIPIENT) ;; Prevent self-minting
        
        ;; Check supply limits
        (let ((current-supply (var-get total-supply)))
            (asserts! (<= (+ current-supply amount) MAX_SUPPLY) ERR_MINT_LIMIT_EXCEEDED)
            
            ;; Update recipient balance
            (let ((current-balance (get-balance-or-default recipient)))
                (set-balance recipient (+ current-balance amount))
                
                ;; Update total supply
                (var-set total-supply (+ current-supply amount))
                
                ;; Record transaction
                (record-mint recipient amount)
                
                ;; Return success
                (ok { recipient: recipient, amount: amount, new-balance: (+ current-balance amount) })
            )
        )
    )
)

;; Transfer tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal))
    (begin
        ;; Security and validation checks
        (asserts! (is-not-paused) ERR_CONTRACT_PAUSED)
        (asserts! (or (is-eq tx-sender sender) (is-admin tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (not (is-eq sender recipient)) ERR_INVALID_RECIPIENT)
        
        ;; Check sender balance
        (let ((sender-balance (get-balance-or-default sender)))
            (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
            
            ;; Update balances
            (let ((recipient-balance (get-balance-or-default recipient)))
                (set-balance sender (- sender-balance amount))
                (set-balance recipient (+ recipient-balance amount))
                
                ;; Return success
                (ok { 
                    sender: sender, 
                    recipient: recipient, 
                    amount: amount,
                    sender-new-balance: (- sender-balance amount),
                    recipient-new-balance: (+ recipient-balance amount)
                })
            )
        )
    )
)

;; Burn tokens from an address (admin only)
(define-public (burn-tokens (amount uint) (owner principal))
    (begin
        ;; Security checks
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-not-paused) ERR_CONTRACT_PAUSED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        
        ;; Check owner balance
        (let ((current-balance (get-balance-or-default owner)))
            (asserts! (>= current-balance amount) ERR_INSUFFICIENT_BALANCE)
            
            ;; Update balance and total supply
            (set-balance owner (- current-balance amount))
            (var-set total-supply (- (var-get total-supply) amount))
            
            ;; Record transaction
            (record-burn owner amount)
            
            ;; Return success
            (ok { owner: owner, amount: amount, new-balance: (- current-balance amount) })
        )
    )
)

;; Set new contract administrator (current admin only)
(define-public (set-admin (new-admin principal))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (asserts! (not (is-eq new-admin tx-sender)) ERR_INVALID_RECIPIENT)
        (var-set contract-admin new-admin)
        (ok { old-admin: tx-sender, new-admin: new-admin })
    )
)

;; Pause/unpause contract (admin only)
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (var-set contract-paused paused)
        (ok { paused: paused })
    )
)

;; Enable/disable minting (admin only)
(define-public (set-minting-enabled (enabled bool))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (var-set minting-enabled enabled)
        (ok { minting-enabled: enabled })
    )
)

;; Set maximum mint per transaction (admin only)
(define-public (set-max-mint-per-tx (max-amount uint))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> max-amount u0) ERR_INVALID_AMOUNT)
        (var-set max-mint-per-tx max-amount)
        (ok { max-mint-per-tx: max-amount })
    )
)

;; Set token URI for metadata (admin only)
(define-public (set-token-uri (uri (string-ascii 256)))
    (begin
        (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
        (var-set token-uri (some uri))
        (ok { uri: uri })
    )
)

;; ===== READ-ONLY FUNCTIONS =====

;; Get token balance for an address
(define-read-only (get-balance (owner principal))
    (ok (get-balance-or-default owner))
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (var-get total-supply))
)

;; Get contract administrator
(define-read-only (get-admin)
    (ok (var-get contract-admin))
)

;; Get contract pause status
(define-read-only (is-paused)
    (ok (var-get contract-paused))
)

;; Get minting enabled status
(define-read-only (is-minting-enabled)
    (ok (var-get minting-enabled))
)

;; Get maximum mint per transaction
(define-read-only (get-max-mint-per-tx)
    (ok (var-get max-mint-per-tx))
)

;; Get token metadata
(define-read-only (get-token-info)
    (ok {
        name: TOKEN_NAME,
        symbol: TOKEN_SYMBOL,
        decimals: TOKEN_DECIMALS,
        total-supply: (var-get total-supply),
        max-supply: MAX_SUPPLY,
        uri: (var-get token-uri)
    })
)

;; Get mint transaction history
(define-read-only (get-mint-history (tx-id uint))
    (map-get? mint-history tx-id)
)

;; Get burn transaction history
(define-read-only (get-burn-history (tx-id uint))
    (map-get? burn-history tx-id)
)

;; Get current mint count
(define-read-only (get-mint-count)
    (ok (var-get mint-count))
)

;; Get current burn count
(define-read-only (get-burn-count)
    (ok (var-get burn-count))
)

;; Get contract statistics
(define-read-only (get-contract-stats)
    (ok {
        total-supply: (var-get total-supply),
        max-supply: MAX_SUPPLY,
        admin: (var-get contract-admin),
        paused: (var-get contract-paused),
        minting-enabled: (var-get minting-enabled),
        mint-count: (var-get mint-count),
        burn-count: (var-get burn-count),
        max-mint-per-tx: (var-get max-mint-per-tx)
    })
)
