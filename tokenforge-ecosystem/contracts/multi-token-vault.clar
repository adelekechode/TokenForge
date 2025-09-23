;; TokenForge - Multi-Token Standard Contract (ERC1155-style)
;; Repository: tokenforge-ecosystem
;; Project: TokenForge
;; Contract: multi-token-vault

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_BALANCE (err u101))
(define-constant ERR_INVALID_TOKEN_ID (err u102))
(define-constant ERR_INVALID_AMOUNT (err u103))
(define-constant ERR_TOKEN_NOT_FOUND (err u104))
(define-constant ERR_APPROVAL_DENIED (err u105))

;; Token metadata structure
(define-map token-metadata
  { token-id: uint }
  {
    name: (string-ascii 50),
    symbol: (string-ascii 10),
    decimals: uint,
    total-supply: uint,
    is-fungible: bool,
    creator: principal
  }
)

;; Balance tracking: account -> token-id -> balance
(define-map token-balances
  { account: principal, token-id: uint }
  { balance: uint }
)

;; Operator approvals: owner -> operator -> approved
(define-map operator-approvals
  { owner: principal, operator: principal }
  { approved: bool }
)

;; Token counter
(define-data-var token-counter uint u0)

;; Contract URI for metadata
(define-data-var contract-uri (string-ascii 256) "https://tokenforge.io/metadata/")

;; Create new token type
(define-public (create-token
  (name (string-ascii 50))
  (symbol (string-ascii 10))
  (decimals uint)
  (initial-supply uint)
  (is-fungible bool))
  (let
    (
      (token-id (+ (var-get token-counter) u1))
    )
    ;; Validate input
    (asserts! (> initial-supply u0) ERR_INVALID_AMOUNT)
    
    ;; Store token metadata
    (map-set token-metadata
      { token-id: token-id }
      {
        name: name,
        symbol: symbol,
        decimals: decimals,
        total-supply: initial-supply,
        is-fungible: is-fungible,
        creator: tx-sender
      }
    )
    
    ;; Mint initial supply to creator
    (map-set token-balances
      { account: tx-sender, token-id: token-id }
      { balance: initial-supply }
    )
    
    ;; Update counter
    (var-set token-counter token-id)
    
    (print {
      event: "token-created",
      token-id: token-id,
      creator: tx-sender,
      initial-supply: initial-supply
    })
    
    (ok token-id)
  )
)

;; Transfer tokens from sender to recipient
(define-public (transfer-from 
  (sender principal)
  (recipient principal)
  (token-id uint)
  (amount uint))
  (let
    (
      (sender-balance (default-to u0 (get balance (map-get? token-balances { account: sender, token-id: token-id }))))
      (recipient-balance (default-to u0 (get balance (map-get? token-balances { account: recipient, token-id: token-id }))))
    )
    ;; Check authorization
    (asserts! (or 
      (is-eq tx-sender sender)
      (default-to false (get approved (map-get? operator-approvals { owner: sender, operator: tx-sender })))
    ) ERR_UNAUTHORIZED)
    
    ;; Validate token exists
    (asserts! (is-some (map-get? token-metadata { token-id: token-id })) ERR_TOKEN_NOT_FOUND)
    
    ;; Check sufficient balance
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    ;; Update sender balance
    (map-set token-balances
      { account: sender, token-id: token-id }
      { balance: (- sender-balance amount) }
    )
    
    ;; Update recipient balance
    (map-set token-balances
      { account: recipient, token-id: token-id }
      { balance: (+ recipient-balance amount) }
    )
    
    (print {
      event: "transfer",
      from: sender,
      to: recipient,
      token-id: token-id,
      amount: amount
    })
    
    (ok true)
  )
)

;; Transfer tokens (caller must own tokens)
(define-public (transfer (recipient principal) (token-id uint) (amount uint))
  (transfer-from tx-sender recipient token-id amount)
)

;; Batch transfer multiple token types (simplified version)
(define-public (batch-transfer-two
  (recipient principal)
  (token-id-1 uint) (amount-1 uint)
  (token-id-2 uint) (amount-2 uint))
  (begin
    (try! (transfer recipient token-id-1 amount-1))
    (try! (transfer recipient token-id-2 amount-2))
    (ok true)
  )
)

;; Batch transfer three token types
(define-public (batch-transfer-three
  (recipient principal)
  (token-id-1 uint) (amount-1 uint)
  (token-id-2 uint) (amount-2 uint)
  (token-id-3 uint) (amount-3 uint))
  (begin
    (try! (transfer recipient token-id-1 amount-1))
    (try! (transfer recipient token-id-2 amount-2))
    (try! (transfer recipient token-id-3 amount-3))
    (ok true)
  )
)

;; Set approval for operator
(define-public (set-approval-for-all (operator principal) (approved bool))
  (begin
    (map-set operator-approvals
      { owner: tx-sender, operator: operator }
      { approved: approved }
    )
    
    (print {
      event: "approval-for-all",
      owner: tx-sender,
      operator: operator,
      approved: approved
    })
    
    (ok approved)
  )
)

;; Mint additional tokens (creator only)
(define-public (mint (recipient principal) (token-id uint) (amount uint))
  (let
    (
      (token-info (unwrap! (map-get? token-metadata { token-id: token-id }) ERR_TOKEN_NOT_FOUND))
      (current-balance (default-to u0 (get balance (map-get? token-balances { account: recipient, token-id: token-id }))))
    )
    ;; Only creator can mint
    (asserts! (is-eq tx-sender (get creator token-info)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    ;; Update recipient balance
    (map-set token-balances
      { account: recipient, token-id: token-id }
      { balance: (+ current-balance amount) }
    )
    
    ;; Update total supply
    (map-set token-metadata
      { token-id: token-id }
      (merge token-info { total-supply: (+ (get total-supply token-info) amount) })
    )
    
    (print {
      event: "mint",
      recipient: recipient,
      token-id: token-id,
      amount: amount
    })
    
    (ok true)
  )
)

;; Get token balance
(define-read-only (balance-of (account principal) (token-id uint))
  (default-to u0 (get balance (map-get? token-balances { account: account, token-id: token-id })))
)

;; Get multiple token balances (simplified)
(define-read-only (balance-of-two (account principal) (token-id-1 uint) (token-id-2 uint))
  {
    balance-1: (balance-of account token-id-1),
    balance-2: (balance-of account token-id-2)
  }
)

;; Get three token balances
(define-read-only (balance-of-three (account principal) (token-id-1 uint) (token-id-2 uint) (token-id-3 uint))
  {
    balance-1: (balance-of account token-id-1),
    balance-2: (balance-of account token-id-2),
    balance-3: (balance-of account token-id-3)
  }
)

;; Check if operator is approved
(define-read-only (is-approved-for-all (owner principal) (operator principal))
  (default-to false (get approved (map-get? operator-approvals { owner: owner, operator: operator })))
)

;; Get token metadata
(define-read-only (get-token-metadata (token-id uint))
  (map-get? token-metadata { token-id: token-id })
)

;; Get total token types created
(define-read-only (get-token-count)
  (var-get token-counter)
)

;; Get contract URI
(define-read-only (get-contract-uri)
  (var-get contract-uri)
)

;; Update contract URI (owner only)
(define-public (set-contract-uri (new-uri (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set contract-uri new-uri)
    (ok new-uri)
  )
)