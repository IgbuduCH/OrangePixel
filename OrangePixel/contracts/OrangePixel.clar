;; OrangePixel Gaming Platform Smart Contract
;; A Stacks-based gaming platform with NFT items, achievements, and player progression

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-not-authorized (err u105))

;; Data Variables
(define-data-var next-game-id uint u1)
(define-data-var next-item-id uint u1)
(define-data-var platform-fee-rate uint u250) ;; 2.5% in basis points

;; Data Maps
(define-map games 
    uint 
    {
        name: (string-ascii 50),
        developer: principal,
        active: bool,
        total-players: uint,
        created-at: uint
    }
)

(define-map player-profiles 
    principal 
    {
        username: (string-ascii 30),
        total-score: uint,
        games-played: uint,
        items-owned: uint,
        achievements: uint,
        created-at: uint
    }
)

(define-map game-items 
    uint 
    {
        game-id: uint,
        name: (string-ascii 50),
        rarity: (string-ascii 20),
        price: uint,
        supply: uint,
        minted: uint,
        active: bool
    }
)

(define-map player-items 
    {player: principal, item-id: uint} 
    {
        quantity: uint,
        acquired-at: uint
    }
)

(define-map game-scores 
    {player: principal, game-id: uint} 
    {
        high-score: uint,
        last-played: uint,
        sessions: uint
    }
)

(define-map achievements 
    uint 
    {
        name: (string-ascii 50),
        description: (string-ascii 100),
        reward: uint,
        active: bool
    }
)

(define-map player-achievements 
    {player: principal, achievement-id: uint} 
    bool
)

;; Public Functions

;; Register a new game on the platform
(define-public (register-game (name (string-ascii 50)))
    (let 
        ((game-id (var-get next-game-id)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set games game-id {
            name: name,
            developer: tx-sender,
            active: true,
            total-players: u0,
            created-at: stacks-block-height
        })
        (var-set next-game-id (+ game-id u1))
        (ok game-id)
    )
)

;; Create player profile
(define-public (create-profile (username (string-ascii 30)))
    (let 
        ((existing-profile (map-get? player-profiles tx-sender)))
        (asserts! (is-none existing-profile) err-already-exists)
        (map-set player-profiles tx-sender {
            username: username,
            total-score: u0,
            games-played: u0,
            items-owned: u0,
            achievements: u0,
            created-at: stacks-block-height
        })
        (ok true)
    )
)

;; Submit game score
(define-public (submit-score (game-id uint) (score uint))
    (let 
        ((game (unwrap! (map-get? games game-id) err-not-found))
         (current-score (default-to 
            {high-score: u0, last-played: u0, sessions: u0} 
            (map-get? game-scores {player: tx-sender, game-id: game-id})))
         (profile (unwrap! (map-get? player-profiles tx-sender) err-not-found)))
        
        (asserts! (get active game) err-not-found)
        
        ;; Update game score if it's a new high score
        (if (> score (get high-score current-score))
            (begin
                (map-set game-scores 
                    {player: tx-sender, game-id: game-id}
                    {
                        high-score: score,
                        last-played: stacks-block-height,
                        sessions: (+ (get sessions current-score) u1)
                    }
                )
                ;; Update player profile
                (map-set player-profiles tx-sender
                    (merge profile {
                        total-score: (+ (get total-score profile) score),
                        games-played: (if (is-eq (get sessions current-score) u0) 
                                        (+ (get games-played profile) u1)
                                        (get games-played profile))
                    })
                )
                (ok true)
            )
            (ok false)
        )
    )
)

;; Create game item (NFT)
(define-public (create-item (game-id uint) (name (string-ascii 50)) (rarity (string-ascii 20)) (price uint) (supply uint))
    (let 
        ((item-id (var-get next-item-id))
         (game (unwrap! (map-get? games game-id) err-not-found)))
        
        (asserts! (is-eq tx-sender (get developer game)) err-not-authorized)
        (asserts! (> supply u0) err-invalid-amount)
        
        (map-set game-items item-id {
            game-id: game-id,
            name: name,
            rarity: rarity,
            price: price,
            supply: supply,
            minted: u0,
            active: true
        })
        (var-set next-item-id (+ item-id u1))
        (ok item-id)
    )
)

;; Purchase game item
(define-public (purchase-item (item-id uint))
    (let 
        ((item (unwrap! (map-get? game-items item-id) err-not-found))
         (existing-item (map-get? player-items {player: tx-sender, item-id: item-id}))
         (current-quantity (match existing-item 
                            some-item (get quantity some-item)
                            u0))
         (profile (unwrap! (map-get? player-profiles tx-sender) err-not-found)))
        
        (asserts! (get active item) err-not-found)
        (asserts! (< (get minted item) (get supply item)) err-insufficient-balance)
        
        ;; Transfer STX for item purchase
        (try! (stx-transfer? (get price item) tx-sender contract-owner))
        
        ;; Update item minted count
        (map-set game-items item-id
            (merge item {minted: (+ (get minted item) u1)})
        )
        
        ;; Update player's item inventory
        (map-set player-items 
            {player: tx-sender, item-id: item-id}
            {
                quantity: (+ current-quantity u1),
                acquired-at: stacks-block-height
            }
        )
        
        ;; Update player profile
        (map-set player-profiles tx-sender
            (merge profile {
                items-owned: (if (is-eq current-quantity u0) 
                               (+ (get items-owned profile) u1)
                               (get items-owned profile))
            })
        )
        
        (ok true)
    )
)

;; Award achievement
(define-public (award-achievement (player principal) (achievement-id uint))
    (let 
        ((achievement (unwrap! (map-get? achievements achievement-id) err-not-found))
         (already-earned (default-to false (map-get? player-achievements {player: player, achievement-id: achievement-id})))
         (profile (unwrap! (map-get? player-profiles player) err-not-found)))
        
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not already-earned) err-already-exists)
        (asserts! (get active achievement) err-not-found)
        
        ;; Mark achievement as earned
        (map-set player-achievements {player: player, achievement-id: achievement-id} true)
        
        ;; Update player profile
        (map-set player-profiles player
            (merge profile {achievements: (+ (get achievements profile) u1)})
        )
        
        ;; Award STX reward if any and return final result
        (if (> (get reward achievement) u0)
            (as-contract (stx-transfer? (get reward achievement) tx-sender player))
            (ok true)
        )
    )
)

;; Read-only functions

(define-read-only (get-game (game-id uint))
    (map-get? games game-id)
)

(define-read-only (get-player-profile (player principal))
    (map-get? player-profiles player)
)

(define-read-only (get-player-score (player principal) (game-id uint))
    (map-get? game-scores {player: player, game-id: game-id})
)

(define-read-only (get-item (item-id uint))
    (map-get? game-items item-id)
)

(define-read-only (get-player-item (player principal) (item-id uint))
    (map-get? player-items {player: player, item-id: item-id})
)

(define-read-only (get-achievement (achievement-id uint))
    (map-get? achievements achievement-id)
)

(define-read-only (has-achievement (player principal) (achievement-id uint))
    (default-to false (map-get? player-achievements {player: player, achievement-id: achievement-id}))
)

(define-read-only (get-next-game-id)
    (var-get next-game-id)
)

(define-read-only (get-next-item-id)
    (var-get next-item-id)
)