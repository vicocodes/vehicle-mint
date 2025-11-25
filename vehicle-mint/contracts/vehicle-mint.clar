;; vehicle-mint - NFT Vehicle Minting Platform
;; A contract for minting unique vehicle NFTs with randomized attributes

;; Define NFT
(define-non-fungible-token vehicle uint)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-invalid-attributes (err u102))
(define-constant err-mint-limit-reached (err u103))
(define-constant base-uri "ipfs://vehicle-metadata/")

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var mint-price uint u1000000) ;; 1 STX in microSTX
(define-data-var max-supply uint u10000)

;; Data Maps
(define-map vehicle-attributes
  uint
  {
    speed: uint,
    handling: uint,
    acceleration: uint,
    durability: uint,
    vehicle-type: (string-ascii 20)
  }
)

(define-map vehicle-metadata
  uint
  {
    name: (string-ascii 50),
    minted-at: uint
  }
)

;; Read-only functions
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (some base-uri))
)

(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? vehicle token-id))
)

(define-read-only (get-vehicle-attributes (token-id uint))
  (ok (map-get? vehicle-attributes token-id))
)

(define-read-only (get-vehicle-metadata (token-id uint))
  (ok (map-get? vehicle-metadata token-id))
)

(define-read-only (get-mint-price)
  (ok (var-get mint-price))
)

(define-read-only (get-max-supply)
  (ok (var-get max-supply))
)

;; Private functions
(define-private (generate-random-attribute (seed uint) (max-value uint))
  (let
    (
      (random-val (mod (+ seed stacks-block-height) max-value))
    )
    (+ random-val u1)
  )
)

(define-private (determine-vehicle-type (speed uint))
  (if (>= speed u80)
    "Sports Car"
    (if (>= speed u60)
      "Sedan"
      (if (>= speed u40)
        "SUV"
        "Truck"
      )
    )
  )
)

;; Public functions
(define-public (mint-random-vehicle (name (string-ascii 50)))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
      (seed (* token-id stacks-block-height))
      (speed (generate-random-attribute seed u100))
      (handling (generate-random-attribute (+ seed u1) u100))
      (acceleration (generate-random-attribute (+ seed u2) u100))
      (durability (generate-random-attribute (+ seed u3) u100))
      (v-type (determine-vehicle-type speed))
    )
    ;; Check max supply
    (asserts! (< (var-get last-token-id) (var-get max-supply)) err-mint-limit-reached)
    
    ;; Transfer payment
    (try! (stx-transfer? (var-get mint-price) tx-sender contract-owner))
    
    ;; Mint NFT
    (try! (nft-mint? vehicle token-id tx-sender))
    
    ;; Store attributes
    (map-set vehicle-attributes token-id {
      speed: speed,
      handling: handling,
      acceleration: acceleration,
      durability: durability,
      vehicle-type: v-type
    })
    
    ;; Store metadata
    (map-set vehicle-metadata token-id {
      name: name,
      minted-at: stacks-block-height
    })
    
    ;; Update last token ID
    (var-set last-token-id token-id)
    
    (ok token-id)
  )
)

(define-public (mint-custom-vehicle 
  (name (string-ascii 50))
  (speed uint)
  (handling uint)
  (acceleration uint)
  (durability uint))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
      (v-type (determine-vehicle-type speed))
    )
    ;; Validate attributes (must be between 1 and 100)
    (asserts! (and (>= speed u1) (<= speed u100)) err-invalid-attributes)
    (asserts! (and (>= handling u1) (<= handling u100)) err-invalid-attributes)
    (asserts! (and (>= acceleration u1) (<= acceleration u100)) err-invalid-attributes)
    (asserts! (and (>= durability u1) (<= durability u100)) err-invalid-attributes)
    
    ;; Check max supply
    (asserts! (< (var-get last-token-id) (var-get max-supply)) err-mint-limit-reached)
    
    ;; Transfer payment (custom mints cost 2x)
    (try! (stx-transfer? (* (var-get mint-price) u2) tx-sender contract-owner))
    
    ;; Mint NFT
    (try! (nft-mint? vehicle token-id tx-sender))
    
    ;; Store attributes
    (map-set vehicle-attributes token-id {
      speed: speed,
      handling: handling,
      acceleration: acceleration,
      durability: durability,
      vehicle-type: v-type
    })
    
    ;; Store metadata
    (map-set vehicle-metadata token-id {
      name: name,
      minted-at: stacks-block-height
    })
    
    ;; Update last token ID
    (var-set last-token-id token-id)
    
    (ok token-id)
  )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (nft-transfer? vehicle token-id sender recipient)
  )
)

;; Admin functions
(define-public (set-mint-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set mint-price new-price)
    (ok true)
  )
)

(define-public (set-max-supply (new-max uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set max-supply new-max)
    (ok true)
  )
)