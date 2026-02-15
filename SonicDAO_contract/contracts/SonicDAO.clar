;; title: SonicDAO
;; version: 1.0.0
;; summary: Listener-driven sonic governance protocol
;; description: Enables collaborative collection creation and token-weighted composition ranking with automated reward distribution to artists

;; traits
;;

;; token definitions
;; Fungible token for governance and voting power
(define-fungible-token sonic-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-collection-closed (err u106))
(define-constant err-already-voted (err u107))
(define-constant err-rewards-claimed (err u108))

;; Initial token supply (1 million tokens with 6 decimals)
(define-constant initial-supply u1000000000000)

;; data vars
(define-data-var collection-nonce uint u0)
(define-data-var composition-nonce uint u0)

;; data maps
;; Collections created by listeners
(define-map collections
    uint
    {
        creator: principal,
        name: (string-ascii 50),
        description: (string-ascii 500),
        reward-pool: uint,
        is-active: bool,
        created-at: uint
    }
)

;; Compositions submitted by artists
(define-map compositions
    uint
    {
        collection-id: uint,
        artist: principal,
        title: (string-ascii 100),
        metadata-uri: (string-ascii 256),
        vote-count: uint,
        total-weight: uint,
        created-at: uint
    }
)

;; Track votes per user per composition
(define-map votes
    {voter: principal, composition-id: uint}
    {weight: uint, voted-at: uint}
)

;; Track if artist has claimed rewards for a composition
(define-map rewards-claimed
    {artist: principal, composition-id: uint}
    bool
)

;; Token balances are handled by the fungible token trait

;; public functions

;; Initialize the contract and mint initial supply to contract owner
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? sonic-token initial-supply contract-owner))
        (ok true)
    )
)

;; Distribute tokens to listeners/participants
(define-public (distribute-tokens (recipient principal) (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? sonic-token amount tx-sender recipient))
        (ok true)
    )
)

;; Create a new collection
(define-public (create-collection (name (string-ascii 50)) (description (string-ascii 500)) (reward-pool uint))
    (let
        (
            (collection-id (+ (var-get collection-nonce) u1))
        )
        (asserts! (> reward-pool u0) err-invalid-amount)
        ;; Transfer reward pool tokens from creator to contract
        (try! (ft-transfer? sonic-token reward-pool tx-sender (as-contract tx-sender)))

        ;; Create collection
        (map-set collections collection-id
            {
                creator: tx-sender,
                name: name,
                description: description,
                reward-pool: reward-pool,
                is-active: true,
                created-at: stacks-block-height
            }
        )
        (var-set collection-nonce collection-id)
        (ok collection-id)
    )
)

;; Submit a composition to a collection
(define-public (submit-composition (collection-id uint) (title (string-ascii 100)) (metadata-uri (string-ascii 256)))
    (let
        (
            (collection (unwrap! (map-get? collections collection-id) err-not-found))
            (composition-id (+ (var-get composition-nonce) u1))
        )
        (asserts! (get is-active collection) err-collection-closed)

        ;; Create composition
        (map-set compositions composition-id
            {
                collection-id: collection-id,
                artist: tx-sender,
                title: title,
                metadata-uri: metadata-uri,
                vote-count: u0,
                total-weight: u0,
                created-at: stacks-block-height
            }
        )
        (var-set composition-nonce composition-id)
        (ok composition-id)
    )
)

;; Vote for a composition with token weight
(define-public (vote-composition (composition-id uint) (weight uint))
    (let
        (
            (composition (unwrap! (map-get? compositions composition-id) err-not-found))
            (voter-balance (ft-get-balance sonic-token tx-sender))
            (vote-key {voter: tx-sender, composition-id: composition-id})
        )
        ;; Check if already voted
        (asserts! (is-none (map-get? votes vote-key)) err-already-voted)
        ;; Check if voter has enough tokens
        (asserts! (>= voter-balance weight) err-insufficient-balance)
        (asserts! (> weight u0) err-invalid-amount)

        ;; Record vote
        (map-set votes vote-key
            {
                weight: weight,
                voted-at: stacks-block-height
            }
        )

        ;; Update composition stats
        (map-set compositions composition-id
            (merge composition
                {
                    vote-count: (+ (get vote-count composition) u1),
                    total-weight: (+ (get total-weight composition) weight)
                }
            )
        )
        (ok true)
    )
)

;; Close a collection and enable reward distribution
(define-public (close-collection (collection-id uint))
    (let
        (
            (collection (unwrap! (map-get? collections collection-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator collection)) err-unauthorized)
        (asserts! (get is-active collection) err-collection-closed)

        ;; Mark collection as closed
        (map-set collections collection-id
            (merge collection {is-active: false})
        )
        (ok true)
    )
)

;; Claim rewards for a composition
(define-public (claim-rewards (composition-id uint))
    (let
        (
            (composition (unwrap! (map-get? compositions composition-id) err-not-found))
            (collection (unwrap! (map-get? collections (get collection-id composition)) err-not-found))
            (claim-key {artist: tx-sender, composition-id: composition-id})
            (total-weight-result (get-collection-total-weight (get collection-id composition)))
            (total-weight (get total-weight total-weight-result))
            (reward-share (calculate-reward-share
                (get total-weight composition)
                total-weight
                (get reward-pool collection)
            ))
        )
        ;; Verify artist is the composition owner
        (asserts! (is-eq tx-sender (get artist composition)) err-unauthorized)
        ;; Verify collection is closed
        (asserts! (not (get is-active collection)) err-collection-closed)
        ;; Verify rewards not already claimed
        (asserts! (is-none (map-get? rewards-claimed claim-key)) err-rewards-claimed)

        ;; Mark rewards as claimed
        (map-set rewards-claimed claim-key true)

        ;; Transfer rewards from contract to artist
        (if (> reward-share u0)
            (try! (as-contract (ft-transfer? sonic-token reward-share tx-sender (get artist composition))))
            true
        )
        (ok reward-share)
    )
)

;; read only functions

;; Get collection details
(define-read-only (get-collection (collection-id uint))
    (map-get? collections collection-id)
)

;; Get composition details
(define-read-only (get-composition (composition-id uint))
    (map-get? compositions composition-id)
)

;; Get vote details
(define-read-only (get-vote (voter principal) (composition-id uint))
    (map-get? votes {voter: voter, composition-id: composition-id})
)

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance sonic-token account))
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply sonic-token))
)

;; Get current collection nonce
(define-read-only (get-collection-nonce)
    (ok (var-get collection-nonce))
)

;; Get current composition nonce
(define-read-only (get-composition-nonce)
    (ok (var-get composition-nonce))
)

;; Check if rewards have been claimed
(define-read-only (has-claimed-rewards (artist principal) (composition-id uint))
    (default-to false (map-get? rewards-claimed {artist: artist, composition-id: composition-id}))
)

;; Get total vote weight for a collection (iterates through all compositions)
(define-read-only (get-collection-total-weight (collection-id uint))
    (let
        (
            (total-compositions (var-get composition-nonce))
        )
        (fold sum-composition-weights
            (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20
                  u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40
                  u41 u42 u43 u44 u45 u46 u47 u48 u49 u50 u51 u52 u53 u54 u55 u56 u57 u58 u59 u60
                  u61 u62 u63 u64 u65 u66 u67 u68 u69 u70 u71 u72 u73 u74 u75 u76 u77 u78 u79 u80
                  u81 u82 u83 u84 u85 u86 u87 u88 u89 u90 u91 u92 u93 u94 u95 u96 u97 u98 u99 u100)
            {collection-id: collection-id, total-weight: u0}
        )
    )
)

;; private functions

;; Calculate reward share based on vote weight proportion
(define-private (calculate-reward-share (composition-weight uint) (total-weight uint) (reward-pool uint))
    (if (is-eq total-weight u0)
        u0
        (/ (* composition-weight reward-pool) total-weight)
    )
)

;; Helper function to sum composition weights for a collection
(define-private (sum-composition-weights (comp-id uint) (ctx {collection-id: uint, total-weight: uint}))
    (let
        (
            (composition (map-get? compositions comp-id))
        )
        (if (and
                (is-some composition)
                (is-eq (get collection-id (unwrap-panic composition)) (get collection-id ctx))
            )
            {
                collection-id: (get collection-id ctx),
                total-weight: (+ (get total-weight ctx) (get total-weight (unwrap-panic composition)))
            }
            ctx
        )
    )
)
