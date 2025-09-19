
;; title: FoodSecurity
;; version: 1.0.0
;; summary: A synthetic assets smart contract for tracking food innovation investments
;; description: Tracks vertical farming, lab-grown meat, and food innovation synthetic assets

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-ASSET-NOT-FOUND (err u404))
(define-constant ERR-INVALID-AMOUNT (err u400))
(define-constant ERR-INSUFFICIENT-BALANCE (err u402))
(define-constant ERR-ASSET-EXISTS (err u409))

;; Asset type constants
(define-constant ASSET-TYPE-VERTICAL-FARMING u1)
(define-constant ASSET-TYPE-LAB-GROWN-MEAT u2)
(define-constant ASSET-TYPE-FOOD-INNOVATION u3)

;; data vars
;;
(define-data-var contract-owner principal CONTRACT-OWNER)
(define-data-var total-assets uint u0)

;; data maps
;;
;; Asset registry: asset-id -> asset details
(define-map assets
  { asset-id: uint }
  {
    name: (string-ascii 50),
    asset-type: uint,
    total-supply: uint,
    price-per-unit: uint,
    creator: principal,
    created-at: uint,
    is-active: bool
  }
)

;; User balances: (user, asset-id) -> balance
(define-map balances
  { owner: principal, asset-id: uint }
  { balance: uint }
)

;; Asset performance tracking: asset-id -> performance data
(define-map asset-performance
  { asset-id: uint }
  {
    current-value: uint,
    performance-percentage: uint,
    is-positive: bool,
    last-updated: uint
  }
)

;; public functions
;;

;; Create a new synthetic asset
(define-public (create-asset
  (name (string-ascii 50))
  (asset-type uint)
  (total-supply uint)
  (initial-price uint))
  (let
    (
      (asset-id (+ (var-get total-assets) u1))
      (current-block u0)
    )
    ;; Validate asset type
    (asserts! (or (is-eq asset-type ASSET-TYPE-VERTICAL-FARMING)
                  (or (is-eq asset-type ASSET-TYPE-LAB-GROWN-MEAT)
                      (is-eq asset-type ASSET-TYPE-FOOD-INNOVATION))) ERR-INVALID-AMOUNT)
    ;; Validate amounts
    (asserts! (> total-supply u0) ERR-INVALID-AMOUNT)
    (asserts! (> initial-price u0) ERR-INVALID-AMOUNT)
    ;; Check authorization (only contract owner can create assets)
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)

    ;; Create the asset
    (map-set assets
      { asset-id: asset-id }
      {
        name: name,
        asset-type: asset-type,
        total-supply: total-supply,
        price-per-unit: initial-price,
        creator: tx-sender,
        created-at: current-block,
        is-active: true
      }
    )

    ;; Initialize performance tracking
    (map-set asset-performance
      { asset-id: asset-id }
      {
        current-value: initial-price,
        performance-percentage: u0,
        is-positive: true,
        last-updated: current-block
      }
    )

    ;; Give all tokens to creator initially
    (map-set balances
      { owner: tx-sender, asset-id: asset-id }
      { balance: total-supply }
    )

    ;; Update total assets counter
    (var-set total-assets asset-id)

    (ok asset-id)
  )
)

;; Purchase synthetic asset tokens
(define-public (purchase-tokens (asset-id uint) (amount uint))
  (let
    (
      (asset-data (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
      (current-balance (default-to { balance: u0 }
                       (map-get? balances { owner: tx-sender, asset-id: asset-id })))
      (creator (get creator asset-data))
      (price-per-unit (get price-per-unit asset-data))
      (total-cost (* amount price-per-unit))
      (creator-balance (default-to { balance: u0 }
                       (map-get? balances { owner: creator, asset-id: asset-id })))
    )
    ;; Validate asset is active
    (asserts! (get is-active asset-data) ERR-ASSET-NOT-FOUND)
    ;; Validate amount
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    ;; Check creator has enough tokens
    (asserts! (>= (get balance creator-balance) amount) ERR-INSUFFICIENT-BALANCE)

    ;; Transfer tokens from creator to buyer
    (map-set balances
      { owner: creator, asset-id: asset-id }
      { balance: (- (get balance creator-balance) amount) }
    )

    (map-set balances
      { owner: tx-sender, asset-id: asset-id }
      { balance: (+ (get balance current-balance) amount) }
    )

    (ok amount)
  )
)

;; Transfer tokens between users
(define-public (transfer-tokens (asset-id uint) (amount uint) (recipient principal))
  (let
    (
      (sender-balance (default-to { balance: u0 }
                      (map-get? balances { owner: tx-sender, asset-id: asset-id })))
      (recipient-balance (default-to { balance: u0 }
                         (map-get? balances { owner: recipient, asset-id: asset-id })))
      (asset-data (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
    )
    ;; Validate asset exists and is active
    (asserts! (get is-active asset-data) ERR-ASSET-NOT-FOUND)
    ;; Validate amount
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    ;; Check sender has sufficient balance
    (asserts! (>= (get balance sender-balance) amount) ERR-INSUFFICIENT-BALANCE)

    ;; Update balances
    (map-set balances
      { owner: tx-sender, asset-id: asset-id }
      { balance: (- (get balance sender-balance) amount) }
    )

    (map-set balances
      { owner: recipient, asset-id: asset-id }
      { balance: (+ (get balance recipient-balance) amount) }
    )

    (ok amount)
  )
)

;; Update asset performance (only contract owner)
(define-public (update-asset-performance (asset-id uint) (new-value uint))
  (let
    (
      (asset-data (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
      (current-performance (unwrap! (map-get? asset-performance { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
      (original-price (get price-per-unit asset-data))
      (is-gain (>= new-value original-price))
      (performance-percentage (if is-gain
                                  (/ (* (- new-value original-price) u100) original-price)
                                  (/ (* (- original-price new-value) u100) original-price)))
      (current-block u0)
    )
    ;; Only contract owner can update performance
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    ;; Validate asset exists and is active
    (asserts! (get is-active asset-data) ERR-ASSET-NOT-FOUND)

    ;; Update performance data
    (map-set asset-performance
      { asset-id: asset-id }
      {
        current-value: new-value,
        performance-percentage: performance-percentage,
        is-positive: is-gain,
        last-updated: current-block
      }
    )

    (ok true)
  )
)

;; Deactivate an asset (only contract owner)
(define-public (deactivate-asset (asset-id uint))
  (let
    (
      (asset-data (unwrap! (map-get? assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
    )
    ;; Only contract owner can deactivate
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)

    ;; Update asset status
    (map-set assets
      { asset-id: asset-id }
      (merge asset-data { is-active: false })
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get asset details
(define-read-only (get-asset (asset-id uint))
  (map-get? assets { asset-id: asset-id })
)

;; Get user balance for specific asset
(define-read-only (get-balance (owner principal) (asset-id uint))
  (default-to { balance: u0 } (map-get? balances { owner: owner, asset-id: asset-id }))
)

;; Get asset performance
(define-read-only (get-asset-performance (asset-id uint))
  (map-get? asset-performance { asset-id: asset-id })
)

;; Get total number of assets
(define-read-only (get-total-assets)
  (var-get total-assets)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

;; Get asset type name
(define-read-only (get-asset-type-name (asset-type uint))
  (if (is-eq asset-type ASSET-TYPE-VERTICAL-FARMING)
      "Vertical Farming"
      (if (is-eq asset-type ASSET-TYPE-LAB-GROWN-MEAT)
          "Lab-Grown Meat"
          (if (is-eq asset-type ASSET-TYPE-FOOD-INNOVATION)
              "Food Innovation"
              "Unknown"))))

;; Check if user owns any tokens of a specific asset
(define-read-only (has-tokens (owner principal) (asset-id uint))
  (> (get balance (get-balance owner asset-id)) u0)
)

;; private functions
;;

;; Helper function to validate asset type
(define-private (is-valid-asset-type (asset-type uint))
  (or (is-eq asset-type ASSET-TYPE-VERTICAL-FARMING)
      (or (is-eq asset-type ASSET-TYPE-LAB-GROWN-MEAT)
          (is-eq asset-type ASSET-TYPE-FOOD-INNOVATION)))
)
