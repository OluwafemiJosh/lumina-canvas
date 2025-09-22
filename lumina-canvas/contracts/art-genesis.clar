;; Lumina Canvas - Art Genesis Contract
;; A generative art NFT contract that creates unique digital art pieces
;; based on pseudorandom algorithms and minting parameters

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-mint-limit-reached (err u104))
(define-constant err-insufficient-payment (err u105))
(define-constant max-supply u10000)
(define-constant mint-price u1000000) ;; 1 STX in microSTX

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var base-uri (string-ascii 80) "https://api.lumina-canvas.art/metadata/")
(define-data-var mint-enabled bool true)

;; Data Maps
(define-map tokens uint {
    owner: principal,
    seed: uint,
    generation-params: {
        color-palette: uint,
        complexity: uint,
        pattern-type: uint,
        symmetry: bool
    },
    created-at: uint,
    rarity-score: uint
})

(define-map token-approvals {token-id: uint, spender: principal} bool)
(define-map operator-approvals {owner: principal, operator: principal} bool)
(define-map artist-royalties principal uint) ;; percentage in basis points (100 = 1%)

;; Private Functions
(define-private (get-random-seed (current-block uint) (sender principal))
    (let (
        (sender-hash-bytes (get hash-bytes (unwrap-panic (principal-destruct? sender))))
    )
    (+ 
        (mod current-block u1000000)
        (mod (len sender-hash-bytes) u1000000)
    ))
)

(define-private (calculate-rarity-score (params {color-palette: uint, complexity: uint, pattern-type: uint, symmetry: bool}))
    (let (
        (base-score u100)
        (palette-bonus (* (get color-palette params) u10))
        (complexity-bonus (* (get complexity params) u15))
        (pattern-bonus (* (get pattern-type params) u5))
        (symmetry-bonus (if (get symmetry params) u50 u0))
    )
    (+ base-score palette-bonus complexity-bonus pattern-bonus symmetry-bonus))
)

(define-private (generate-art-params (seed uint))
    (let (
        (color-palette (mod seed u8))
        (complexity (+ u1 (mod (/ seed u100) u5)))
        (pattern-type (mod (/ seed u1000) u12))
        (symmetry (is-eq (mod (/ seed u10000) u2) u1))
    )
    {
        color-palette: color-palette,
        complexity: complexity,
        pattern-type: pattern-type,
        symmetry: symmetry
    })
)

;; Public Functions
(define-public (mint-artwork)
    (let (
        (token-id (+ (var-get last-token-id) u1))
        (current-block block-height)
        (seed (get-random-seed current-block tx-sender))
        (art-params (generate-art-params seed))
        (rarity (calculate-rarity-score art-params))
    )
    (asserts! (var-get mint-enabled) err-mint-limit-reached)
    (asserts! (<= token-id max-supply) err-mint-limit-reached)
    (asserts! (>= (stx-get-balance tx-sender) mint-price) err-insufficient-payment)
    
    ;; Transfer payment
    (try! (stx-transfer? mint-price tx-sender contract-owner))
    
    ;; Mint token
    (map-set tokens token-id {
        owner: tx-sender,
        seed: seed,
        generation-params: art-params,
        created-at: current-block,
        rarity-score: rarity
    })
    
    (var-set last-token-id token-id)
    (ok token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (let ((token (unwrap! (map-get? tokens token-id) err-token-not-found)))
        (asserts! (is-eq (get owner token) sender) err-not-token-owner)
        (asserts! (or (is-eq tx-sender sender) (is-approved token-id tx-sender)) err-not-token-owner)
        
        (map-set tokens token-id (merge token {owner: recipient}))
        (map-delete token-approvals {token-id: token-id, spender: tx-sender})
        (ok true))
)

(define-public (approve (token-id uint) (spender principal))
    (let ((token (unwrap! (map-get? tokens token-id) err-token-not-found)))
        (asserts! (is-eq (get owner token) tx-sender) err-not-token-owner)
        (map-set token-approvals {token-id: token-id, spender: spender} true)
        (ok true))
)

(define-public (set-approved-for-all (operator principal) (approved bool))
    (begin
        (map-set operator-approvals {owner: tx-sender, operator: operator} approved)
        (ok true))
)

;; Admin Functions
(define-public (set-base-uri (new-base-uri (string-ascii 80)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set base-uri new-base-uri)
        (ok true))
)

(define-public (toggle-mint)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set mint-enabled (not (var-get mint-enabled)))
        (ok (var-get mint-enabled)))
)

;; Read-only Functions
(define-read-only (get-token-uri (token-id uint))
    (ok (some (var-get base-uri)))
)

(define-read-only (get-owner (token-id uint))
    (ok (get owner (map-get? tokens token-id)))
)

(define-read-only (get-artwork-details (token-id uint))
    (map-get? tokens token-id)
)

(define-read-only (get-total-supply)
    (var-get last-token-id)
)

(define-read-only (is-approved (token-id uint) (spender principal))
    (let ((token-owner (get owner (default-to {owner: contract-owner, seed: u0, generation-params: {color-palette: u0, complexity: u1, pattern-type: u0, symmetry: false}, created-at: u0, rarity-score: u0} (map-get? tokens token-id)))))
        (or 
            (default-to false (map-get? token-approvals {token-id: token-id, spender: spender}))
            (default-to false (map-get? operator-approvals {owner: token-owner, operator: spender}))))
)

(define-read-only (get-mint-enabled)
    (var-get mint-enabled)
)