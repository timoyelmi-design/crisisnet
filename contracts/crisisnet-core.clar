;; CrisisNet - Blockchain Disaster Supply Coordination System
;; Aid Movement Tracking for Disaster Relief Operations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-insufficient-quantity (err u105))
(define-constant err-invalid-capacity (err u106))
(define-constant err-invalid-priority (err u107))
(define-constant err-center-inactive (err u108))
(define-constant err-supply-not-available (err u109))
(define-constant err-invalid-quantity (err u110))

;; Supply Status Types
(define-constant status-pending u1)
(define-constant status-in-transit u2)
(define-constant status-available u3)
(define-constant status-distributed u4)
(define-constant status-expired u5)

;; Center Status Types
(define-constant center-active u1)
(define-constant center-inactive u2)
(define-constant center-full u3)

;; Priority Levels
(define-constant priority-critical u1)
(define-constant priority-high u2)
(define-constant priority-medium u3)
(define-constant priority-low u4)

;; Data Variables
(define-data-var supply-nonce uint u0)
(define-data-var center-nonce uint u0)
(define-data-var recipient-nonce uint u0)
(define-data-var movement-nonce uint u0)
(define-data-var distribution-nonce uint u0)

;; Data Maps

;; Admin Management
(define-map admins principal bool)

;; Supply Registry
(define-map supplies
  uint
  {
    supply-id: uint,
    supply-type: (string-ascii 50),
    quantity: uint,
    unit: (string-ascii 20),
    status: uint,
    current-location: (string-ascii 100),
    registered-by: principal,
    registered-at: uint,
    last-updated: uint,
    destination: (optional (string-ascii 100)),
    expiry-block: (optional uint)
  }
)

;; Distribution Centers
(define-map distribution-centers
  uint
  {
    center-id: uint,
    name: (string-ascii 100),
    location: (string-ascii 100),
    coordinates: (string-ascii 50),
    capacity: uint,
    current-inventory-count: uint,
    status: uint,
    manager: principal,
    registered-at: uint,
    last-updated: uint
  }
)

;; Recipients
(define-map recipients
  uint
  {
    recipient-id: uint,
    identifier: (string-ascii 100),
    location: (string-ascii 100),
    family-size: uint,
    priority: uint,
    needs: (string-ascii 200),
    registered-by: principal,
    registered-at: uint,
    last-distribution: (optional uint),
    total-received: uint,
    status: uint
  }
)

;; Supply Movements
(define-map supply-movements
  uint
  {
    movement-id: uint,
    supply-id: uint,
    from-location: (string-ascii 100),
    to-location: (string-ascii 100),
    quantity: uint,
    initiated-by: principal,
    initiated-at: uint,
    completed-at: (optional uint),
    status: uint,
    notes: (string-ascii 200)
  }
)

;; Distribution Records
(define-map distributions
  uint
  {
    distribution-id: uint,
    recipient-id: uint,
    supply-id: uint,
    quantity: uint,
    distributed-by: principal,
    distributed-at: uint,
    center-id: uint,
    notes: (string-ascii 200)
  }
)

;; Initialize contract owner as admin
(map-set admins contract-owner true)

;; Private Functions

(define-private (is-admin (account principal))
  (default-to false (map-get? admins account))
)

(define-private (is-valid-status (status uint))
  (or
    (is-eq status status-pending)
    (or (is-eq status status-in-transit)
      (or (is-eq status status-available)
        (or (is-eq status status-distributed)
          (is-eq status status-expired))))
  )
)

(define-private (is-valid-center-status (status uint))
  (or (is-eq status center-active)
    (or (is-eq status center-inactive)
      (is-eq status center-full)))
)

(define-private (is-valid-priority (priority uint))
  (or (is-eq priority priority-critical)
    (or (is-eq priority priority-high)
      (or (is-eq priority priority-medium)
        (is-eq priority priority-low))))
)

;; Public Functions - Admin Management

(define-public (register-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set admins new-admin true))
  )
)

(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq admin contract-owner)) err-unauthorized)
    (ok (map-delete admins admin))
  )
)

;; Supply Management Functions

(define-public (register-supply
  (supply-type (string-ascii 50))
  (quantity uint)
  (unit (string-ascii 20))
  (current-location (string-ascii 100))
  (destination (optional (string-ascii 100)))
  (expiry-block (optional uint))
)
  (let
    (
      (new-id (+ (var-get supply-nonce) u1))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (> quantity u0) err-invalid-quantity)
    (map-set supplies new-id
      {
        supply-id: new-id,
        supply-type: supply-type,
        quantity: quantity,
        unit: unit,
        status: status-pending,
        current-location: current-location,
        registered-by: tx-sender,
        registered-at: stacks-block-height,
        last-updated: stacks-block-height,
        destination: destination,
        expiry-block: expiry-block
      }
    )
    (var-set supply-nonce new-id)
    (ok new-id)
  )
)

(define-public (update-supply-status (supply-id uint) (new-status uint))
  (let
    (
      (supply (unwrap! (map-get? supplies supply-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (is-valid-status new-status) err-invalid-status)
    (map-set supplies supply-id
      (merge supply { status: new-status, last-updated: stacks-block-height })
    )
    (ok true)
  )
)

(define-public (update-supply-quantity (supply-id uint) (new-quantity uint))
  (let
    (
      (supply (unwrap! (map-get? supplies supply-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (map-set supplies supply-id
      (merge supply { quantity: new-quantity, last-updated: stacks-block-height })
    )
    (ok true)
  )
)

(define-public (transfer-supply
  (supply-id uint)
  (to-location (string-ascii 100))
  (transfer-quantity uint)
  (notes (string-ascii 200))
)
  (let
    (
      (supply (unwrap! (map-get? supplies supply-id) err-not-found))
      (movement-id (+ (var-get movement-nonce) u1))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (<= transfer-quantity (get quantity supply)) err-insufficient-quantity)
    (asserts! (is-eq (get status supply) status-available) err-supply-not-available)
    
    ;; Record movement
    (map-set supply-movements movement-id
      {
        movement-id: movement-id,
        supply-id: supply-id,
        from-location: (get current-location supply),
        to-location: to-location,
        quantity: transfer-quantity,
        initiated-by: tx-sender,
        initiated-at: stacks-block-height,
        completed-at: none,
        status: status-in-transit,
        notes: notes
      }
    )
    
    ;; Update supply status and location
    (map-set supplies supply-id
      (merge supply {
        status: status-in-transit,
        current-location: to-location,
        last-updated: stacks-block-height
      })
    )
    
    (var-set movement-nonce movement-id)
    (ok movement-id)
  )
)

;; Distribution Center Functions

(define-public (register-distribution-center
  (name (string-ascii 100))
  (location (string-ascii 100))
  (coordinates (string-ascii 50))
  (capacity uint)
)
  (let
    (
      (new-id (+ (var-get center-nonce) u1))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (> capacity u0) err-invalid-capacity)
    (map-set distribution-centers new-id
      {
        center-id: new-id,
        name: name,
        location: location,
        coordinates: coordinates,
        capacity: capacity,
        current-inventory-count: u0,
        status: center-active,
        manager: tx-sender,
        registered-at: stacks-block-height,
        last-updated: stacks-block-height
      }
    )
    (var-set center-nonce new-id)
    (ok new-id)
  )
)

(define-public (update-center-status (center-id uint) (new-status uint))
  (let
    (
      (center (unwrap! (map-get? distribution-centers center-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (is-valid-center-status new-status) err-invalid-status)
    (map-set distribution-centers center-id
      (merge center { status: new-status, last-updated: stacks-block-height })
    )
    (ok true)
  )
)

(define-public (update-center-capacity (center-id uint) (new-capacity uint))
  (let
    (
      (center (unwrap! (map-get? distribution-centers center-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (> new-capacity u0) err-invalid-capacity)
    (map-set distribution-centers center-id
      (merge center { capacity: new-capacity, last-updated: stacks-block-height })
    )
    (ok true)
  )
)

(define-public (update-center-inventory (center-id uint) (inventory-count uint))
  (let
    (
      (center (unwrap! (map-get? distribution-centers center-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (map-set distribution-centers center-id
      (merge center {
        current-inventory-count: inventory-count,
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Recipient Functions

(define-public (register-recipient
  (identifier (string-ascii 100))
  (location (string-ascii 100))
  (family-size uint)
  (priority uint)
  (needs (string-ascii 200))
)
  (let
    (
      (new-id (+ (var-get recipient-nonce) u1))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (is-valid-priority priority) err-invalid-priority)
    (map-set recipients new-id
      {
        recipient-id: new-id,
        identifier: identifier,
        location: location,
        family-size: family-size,
        priority: priority,
        needs: needs,
        registered-by: tx-sender,
        registered-at: stacks-block-height,
        last-distribution: none,
        total-received: u0,
        status: status-pending
      }
    )
    (var-set recipient-nonce new-id)
    (ok new-id)
  )
)

(define-public (update-recipient-status (recipient-id uint) (new-status uint))
  (let
    (
      (recipient (unwrap! (map-get? recipients recipient-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (map-set recipients recipient-id
      (merge recipient { status: new-status })
    )
    (ok true)
  )
)

(define-public (update-recipient-priority (recipient-id uint) (new-priority uint))
  (let
    (
      (recipient (unwrap! (map-get? recipients recipient-id) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (is-valid-priority new-priority) err-invalid-priority)
    (map-set recipients recipient-id
      (merge recipient { priority: new-priority })
    )
    (ok true)
  )
)

(define-public (record-distribution
  (recipient-id uint)
  (supply-id uint)
  (quantity uint)
  (center-id uint)
  (notes (string-ascii 200))
)
  (let
    (
      (recipient (unwrap! (map-get? recipients recipient-id) err-not-found))
      (supply (unwrap! (map-get? supplies supply-id) err-not-found))
      (center (unwrap! (map-get? distribution-centers center-id) err-not-found))
      (distribution-id (+ (var-get distribution-nonce) u1))
    )
    (asserts! (is-admin tx-sender) err-unauthorized)
    (asserts! (<= quantity (get quantity supply)) err-insufficient-quantity)
    (asserts! (is-eq (get status center) center-active) err-center-inactive)
    
    ;; Record distribution
    (map-set distributions distribution-id
      {
        distribution-id: distribution-id,
        recipient-id: recipient-id,
        supply-id: supply-id,
        quantity: quantity,
        distributed-by: tx-sender,
        distributed-at: stacks-block-height,
        center-id: center-id,
        notes: notes
      }
    )
    
    ;; Update supply quantity
    (map-set supplies supply-id
      (merge supply {
        quantity: (- (get quantity supply) quantity),
        status: status-distributed,
        last-updated: stacks-block-height
      })
    )
    
    ;; Update recipient
    (map-set recipients recipient-id
      (merge recipient {
        last-distribution: (some stacks-block-height),
        total-received: (+ (get total-received recipient) quantity)
      })
    )
    
    (var-set distribution-nonce distribution-id)
    (ok distribution-id)
  )
)

;; Read-Only Functions

(define-read-only (get-supply-details (supply-id uint))
  (ok (unwrap! (map-get? supplies supply-id) err-not-found))
)

(define-read-only (get-center-details (center-id uint))
  (ok (unwrap! (map-get? distribution-centers center-id) err-not-found))
)

(define-read-only (get-recipient-details (recipient-id uint))
  (ok (unwrap! (map-get? recipients recipient-id) err-not-found))
)

(define-read-only (get-supply-movement (movement-id uint))
  (ok (unwrap! (map-get? supply-movements movement-id) err-not-found))
)

(define-read-only (get-distribution-record (distribution-id uint))
  (ok (unwrap! (map-get? distributions distribution-id) err-not-found))
)

(define-read-only (get-supply-count)
  (ok (var-get supply-nonce))
)

(define-read-only (get-center-count)
  (ok (var-get center-nonce))
)

(define-read-only (get-recipient-count)
  (ok (var-get recipient-nonce))
)

(define-read-only (get-movement-count)
  (ok (var-get movement-nonce))
)

(define-read-only (get-distribution-count)
  (ok (var-get distribution-nonce))
)

(define-read-only (is-admin-check (account principal))
  (ok (is-admin account))
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: crisisnet-core
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

