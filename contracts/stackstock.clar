;; StackStock - Decentralized Inventory Management System
;; Built on Stacks Blockchain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-quantity (err u102))
(define-constant err-invalid-quantity (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-duplicate-sku (err u105))
(define-constant err-invalid-input (err u106))
(define-constant err-empty-string (err u107))

;; Data Variables
(define-data-var next-item-id uint u1)
(define-data-var next-movement-id uint u1)

;; Data Maps
(define-map inventory
    { item-id: uint }
    {
        sku: (string-ascii 32),
        name: (string-ascii 64),
        description: (string-ascii 256),
        quantity: uint,
        unit-price: uint,
        category: (string-ascii 32),
        supplier: (string-ascii 64),
        created-at: uint,
        updated-at: uint,
        owner: principal
    }
)

(define-map sku-to-id
    { sku: (string-ascii 32) }
    { item-id: uint }
)

(define-map authorized-users
    { user: principal }
    { authorized: bool }
)

(define-map inventory-movements
    { movement-id: uint }
    {
        item-id: uint,
        movement-type: (string-ascii 16),
        quantity: uint,
        reason: (string-ascii 128),
        timestamp: uint,
        user: principal
    }
)

;; Input validation helpers
(define-private (is-valid-principal (user principal))
    (not (is-eq user 'ST000000000000000000002AMW42H))
)

(define-private (is-valid-string-256 (str (string-ascii 256)))
    (> (len str) u0)
)

(define-private (is-valid-string-128 (str (string-ascii 128)))
    (> (len str) u0)
)

(define-private (is-valid-string-64 (str (string-ascii 64)))
    (> (len str) u0)
)

(define-private (is-valid-string-32 (str (string-ascii 32)))
    (> (len str) u0)
)

(define-private (is-valid-sku (sku (string-ascii 32)))
    (and (> (len sku) u0) (<= (len sku) u32))
)

(define-private (is-authorized (user principal))
    (or 
        (is-eq user contract-owner)
        (default-to false (get authorized (map-get? authorized-users { user: user })))
    )
)

;; Authorization Functions
(define-public (authorize-user (user principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-valid-principal user) err-invalid-input)
        (ok (map-set authorized-users { user: user } { authorized: true }))
    )
)

(define-public (revoke-user (user principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-valid-principal user) err-invalid-input)
        (ok (map-set authorized-users { user: user } { authorized: false }))
    )
)

;; Inventory Management Functions
(define-public (add-item 
    (sku (string-ascii 32))
    (name (string-ascii 64))
    (description (string-ascii 256))
    (initial-quantity uint)
    (unit-price uint)
    (category (string-ascii 32))
    (supplier (string-ascii 64))
)
    (let 
        (
            (item-id (var-get next-item-id))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        (begin
            (asserts! (is-authorized tx-sender) err-unauthorized)
            (asserts! (is-valid-sku sku) err-empty-string)
            (asserts! (is-valid-string-64 name) err-empty-string)
            (asserts! (is-valid-string-256 description) err-empty-string)
            (asserts! (is-valid-string-32 category) err-empty-string)
            (asserts! (is-valid-string-64 supplier) err-empty-string)
            (asserts! (is-none (map-get? sku-to-id { sku: sku })) err-duplicate-sku)
            
            (map-set inventory 
                { item-id: item-id }
                {
                    sku: sku,
                    name: name,
                    description: description,
                    quantity: initial-quantity,
                    unit-price: unit-price,
                    category: category,
                    supplier: supplier,
                    created-at: current-time,
                    updated-at: current-time,
                    owner: tx-sender
                }
            )
            
            (map-set sku-to-id { sku: sku } { item-id: item-id })
            
            (if (> initial-quantity u0)
                (record-movement item-id "IN" initial-quantity "Initial stock")
                true
            )
            
            (var-set next-item-id (+ item-id u1))
            (ok item-id)
        )
    )
)

(define-public (update-item
    (item-id uint)
    (name (string-ascii 64))
    (description (string-ascii 256))
    (unit-price uint)
    (category (string-ascii 32))
    (supplier (string-ascii 64))
)
    (let 
        (
            (item (unwrap! (map-get? inventory { item-id: item-id }) err-not-found))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        (begin
            (asserts! (is-authorized tx-sender) err-unauthorized)
            (asserts! (> item-id u0) err-invalid-input)
            (asserts! (is-valid-string-64 name) err-empty-string)
            (asserts! (is-valid-string-256 description) err-empty-string)
            (asserts! (is-valid-string-32 category) err-empty-string)
            (asserts! (is-valid-string-64 supplier) err-empty-string)
            
            (map-set inventory 
                { item-id: item-id }
                (merge item {
                    name: name,
                    description: description,
                    unit-price: unit-price,
                    category: category,
                    supplier: supplier,
                    updated-at: current-time
                })
            )
            (ok true)
        )
    )
)

(define-public (add-stock (item-id uint) (quantity uint) (reason (string-ascii 128)))
    (let 
        (
            (item (unwrap! (map-get? inventory { item-id: item-id }) err-not-found))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        (begin
            (asserts! (is-authorized tx-sender) err-unauthorized)
            (asserts! (> item-id u0) err-invalid-input)
            (asserts! (> quantity u0) err-invalid-quantity)
            (asserts! (is-valid-string-128 reason) err-empty-string)
            
            (map-set inventory 
                { item-id: item-id }
                (merge item {
                    quantity: (+ (get quantity item) quantity),
                    updated-at: current-time
                })
            )
            
            (record-movement item-id "IN" quantity reason)
            (ok true)
        )
    )
)

(define-public (remove-stock (item-id uint) (quantity uint) (reason (string-ascii 128)))
    (let 
        (
            (item (unwrap! (map-get? inventory { item-id: item-id }) err-not-found))
            (current-quantity (get quantity item))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        (begin
            (asserts! (is-authorized tx-sender) err-unauthorized)
            (asserts! (> item-id u0) err-invalid-input)
            (asserts! (> quantity u0) err-invalid-quantity)
            (asserts! (>= current-quantity quantity) err-insufficient-quantity)
            (asserts! (is-valid-string-128 reason) err-empty-string)
            
            (map-set inventory 
                { item-id: item-id }
                (merge item {
                    quantity: (- current-quantity quantity),
                    updated-at: current-time
                })
            )
            
            (record-movement item-id "OUT" quantity reason)
            (ok true)
        )
    )
)

(define-private (record-movement 
    (item-id uint) 
    (movement-type (string-ascii 16)) 
    (quantity uint) 
    (reason (string-ascii 128))
)
    (let 
        (
            (movement-id (var-get next-movement-id))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        (begin
            (map-set inventory-movements
                { movement-id: movement-id }
                {
                    item-id: item-id,
                    movement-type: movement-type,
                    quantity: quantity,
                    reason: reason,
                    timestamp: current-time,
                    user: tx-sender
                }
            )
            (var-set next-movement-id (+ movement-id u1))
            true
        )
    )
)

;; Read-only Functions
(define-read-only (get-item (item-id uint))
    (map-get? inventory { item-id: item-id })
)

(define-read-only (get-item-by-sku (sku (string-ascii 32)))
    (match (map-get? sku-to-id { sku: sku })
        id-data (map-get? inventory { item-id: (get item-id id-data) })
        none
    )
)

(define-read-only (get-movement (movement-id uint))
    (map-get? inventory-movements { movement-id: movement-id })
)

(define-read-only (is-user-authorized (user principal))
    (is-authorized user)
)

(define-read-only (get-contract-owner)
    contract-owner
)

(define-read-only (get-next-item-id)
    (var-get next-item-id)
)

(define-read-only (get-next-movement-id)
    (var-get next-movement-id)
)

;; Batch Operations
(define-public (batch-update-stock (updates (list 10 {item-id: uint, quantity: uint, operation: (string-ascii 3), reason: (string-ascii 128)})))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (ok (map process-stock-update updates))
    )
)

(define-private (process-stock-update (update {item-id: uint, quantity: uint, operation: (string-ascii 3), reason: (string-ascii 128)}))
    (if (is-eq (get operation update) "ADD")
        (unwrap-panic (add-stock (get item-id update) (get quantity update) (get reason update)))
        (unwrap-panic (remove-stock (get item-id update) (get quantity update) (get reason update)))
    )
)