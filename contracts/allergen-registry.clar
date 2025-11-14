;; Food Allergy Alert System - Allergen Registry
;; A blockchain-based system for restaurants to provide verifiable allergen information

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-restaurant-inactive (err u105))
(define-constant err-dish-unavailable (err u106))
(define-constant err-invalid-severity (err u107))
(define-constant err-invalid-price (err u108))

;; Data Variables
(define-data-var restaurant-nonce uint u0)
(define-data-var dish-nonce uint u0)
(define-data-var allergen-record-nonce uint u0)
(define-data-var verification-nonce uint u0)
(define-data-var alert-nonce uint u0)

;; Data Maps

;; Restaurant registry
(define-map restaurants
  uint
  {
    owner: principal,
    name: (string-ascii 100),
    location: (string-ascii 200),
    contact: (string-ascii 100),
    registration-block: uint,
    is-active: bool,
    total-dishes: uint
  }
)

;; Principal to restaurant ID mapping
(define-map restaurant-by-owner
  principal
  uint
)

;; Dish information
(define-map dishes
  uint
  {
    restaurant-id: uint,
    name: (string-ascii 100),
    description: (string-ascii 500),
    price: uint,
    added-block: uint,
    is-available: bool,
    allergen-info-recorded: bool
  }
)

;; Allergen information for dishes
(define-map allergen-records
  uint
  {
    dish-id: uint,
    allergens: (string-ascii 500),
    severity-level: (string-ascii 20),
    cross-contamination-risk: bool,
    preparation-notes: (string-ascii 500),
    last-updated: uint,
    updated-by: principal
  }
)

;; Dish to allergen record mapping
(define-map dish-allergen-record
  uint
  uint
)

;; Customer verification records
(define-map verifications
  uint
  {
    dish-id: uint,
    customer: principal,
    verification-block: uint,
    allergen-record-id: uint
  }
)

;; Allergen alerts
(define-map alerts
  uint
  {
    dish-id: uint,
    alert-message: (string-ascii 500),
    severity: (string-ascii 20),
    created-block: uint,
    created-by: principal
  }
)

;; Restaurant statistics
(define-map restaurant-stats
  uint
  {
    total-verifications: uint,
    total-alerts: uint,
    last-activity: uint
  }
)

;; Read-only functions

(define-read-only (get-restaurant (restaurant-id uint))
  (ok (map-get? restaurants restaurant-id))
)

(define-read-only (get-restaurant-by-owner (owner principal))
  (ok (map-get? restaurant-by-owner owner))
)

(define-read-only (get-dish (dish-id uint))
  (ok (map-get? dishes dish-id))
)

(define-read-only (get-allergen-info (dish-id uint))
  (match (map-get? dish-allergen-record dish-id)
    record-id (ok (map-get? allergen-records record-id))
    (ok none)
  )
)

(define-read-only (get-allergen-record (record-id uint))
  (ok (map-get? allergen-records record-id))
)

(define-read-only (get-verification (verification-id uint))
  (ok (map-get? verifications verification-id))
)

(define-read-only (get-alert (alert-id uint))
  (ok (map-get? alerts alert-id))
)

(define-read-only (get-restaurant-stats (restaurant-id uint))
  (ok (map-get? restaurant-stats restaurant-id))
)

(define-read-only (is-restaurant-active (restaurant-id uint))
  (match (map-get? restaurants restaurant-id)
    restaurant (ok (get is-active restaurant))
    (err err-not-found)
  )
)

(define-read-only (is-dish-available (dish-id uint))
  (match (map-get? dishes dish-id)
    dish (ok (get is-available dish))
    (err err-not-found)
  )
)

(define-read-only (get-restaurant-nonce)
  (ok (var-get restaurant-nonce))
)

(define-read-only (get-dish-nonce)
  (ok (var-get dish-nonce))
)

(define-read-only (get-allergen-record-nonce)
  (ok (var-get allergen-record-nonce))
)

(define-read-only (get-verification-nonce)
  (ok (var-get verification-nonce))
)

(define-read-only (get-alert-nonce)
  (ok (var-get alert-nonce))
)

;; Private functions

(define-private (is-restaurant-owner (restaurant-id uint) (caller principal))
  (match (map-get? restaurants restaurant-id)
    restaurant (is-eq (get owner restaurant) caller)
    false
  )
)

(define-private (increment-restaurant-dishes (restaurant-id uint))
  (match (map-get? restaurants restaurant-id)
    restaurant
      (begin
        (map-set restaurants restaurant-id
          (merge restaurant { total-dishes: (+ (get total-dishes restaurant) u1) })
        )
        true
      )
    false
  )
)

(define-private (update-restaurant-activity (restaurant-id uint) (current-height uint))
  (let
    (
      (current-stats (default-to 
        { total-verifications: u0, total-alerts: u0, last-activity: u0 }
        (map-get? restaurant-stats restaurant-id)
      ))
    )
    (map-set restaurant-stats restaurant-id
      (merge current-stats { last-activity: current-height })
    )
  )
)

(define-private (increment-restaurant-verifications (restaurant-id uint) (current-height uint))
  (let
    (
      (current-stats (default-to 
        { total-verifications: u0, total-alerts: u0, last-activity: u0 }
        (map-get? restaurant-stats restaurant-id)
      ))
    )
    (map-set restaurant-stats restaurant-id
      (merge current-stats 
        { 
          total-verifications: (+ (get total-verifications current-stats) u1),
          last-activity: current-height
        }
      )
    )
  )
)

(define-private (increment-restaurant-alerts (restaurant-id uint) (current-height uint))
  (let
    (
      (current-stats (default-to 
        { total-verifications: u0, total-alerts: u0, last-activity: u0 }
        (map-get? restaurant-stats restaurant-id)
      ))
    )
    (map-set restaurant-stats restaurant-id
      (merge current-stats 
        { 
          total-alerts: (+ (get total-alerts current-stats) u1),
          last-activity: current-height
        }
      )
    )
  )
)

;; Public functions

(define-public (register-restaurant 
  (name (string-ascii 100))
  (location (string-ascii 200))
  (contact (string-ascii 100))
)
  (let
    (
      (restaurant-id (+ (var-get restaurant-nonce) u1))
      (current-height stacks-block-height)
    )
    ;; Check if sender already has a restaurant
    (asserts! (is-none (map-get? restaurant-by-owner tx-sender)) (err err-already-exists))
    
    ;; Create restaurant record
    (map-set restaurants restaurant-id
      {
        owner: tx-sender,
        name: name,
        location: location,
        contact: contact,
        registration-block: current-height,
        is-active: true,
        total-dishes: u0
      }
    )
    
    ;; Map owner to restaurant ID
    (map-set restaurant-by-owner tx-sender restaurant-id)
    
    ;; Initialize stats
    (map-set restaurant-stats restaurant-id
      {
        total-verifications: u0,
        total-alerts: u0,
        last-activity: current-height
      }
    )
    
    ;; Increment nonce
    (var-set restaurant-nonce restaurant-id)
    
    (ok restaurant-id)
  )
)

(define-public (add-dish
  (restaurant-id uint)
  (name (string-ascii 100))
  (description (string-ascii 500))
  (price uint)
)
  (let
    (
      (dish-id (+ (var-get dish-nonce) u1))
      (current-height stacks-block-height)
    )
    ;; Validate price
    (asserts! (> price u0) (err err-invalid-price))
    
    ;; Check if restaurant exists and is active
    (match (map-get? restaurants restaurant-id)
      restaurant
        (begin
          (asserts! (get is-active restaurant) (err err-restaurant-inactive))
          (asserts! (is-restaurant-owner restaurant-id tx-sender) (err err-unauthorized))
          
          ;; Create dish record
          (map-set dishes dish-id
            {
              restaurant-id: restaurant-id,
              name: name,
              description: description,
              price: price,
              added-block: current-height,
              is-available: true,
              allergen-info-recorded: false
            }
          )
          
          ;; Update restaurant dish count
          (increment-restaurant-dishes restaurant-id)
          (update-restaurant-activity restaurant-id current-height)
          
          ;; Increment nonce
          (var-set dish-nonce dish-id)
          
          (ok dish-id)
        )
      (err err-not-found)
    )
  )
)

(define-public (record-allergen-info
  (dish-id uint)
  (allergens (string-ascii 500))
  (severity-level (string-ascii 20))
  (cross-contamination-risk bool)
  (preparation-notes (string-ascii 500))
)
  (let
    (
      (record-id (+ (var-get allergen-record-nonce) u1))
      (current-height stacks-block-height)
    )
    ;; Check if dish exists
    (match (map-get? dishes dish-id)
      dish
        (begin
          ;; Verify caller is restaurant owner
          (asserts! (is-restaurant-owner (get restaurant-id dish) tx-sender) (err err-unauthorized))
          
          ;; Create allergen record
          (map-set allergen-records record-id
            {
              dish-id: dish-id,
              allergens: allergens,
              severity-level: severity-level,
              cross-contamination-risk: cross-contamination-risk,
              preparation-notes: preparation-notes,
              last-updated: current-height,
              updated-by: tx-sender
            }
          )
          
          ;; Map dish to allergen record
          (map-set dish-allergen-record dish-id record-id)
          
          ;; Update dish to reflect allergen info recorded
          (map-set dishes dish-id
            (merge dish { allergen-info-recorded: true })
          )
          
          ;; Update restaurant activity
          (update-restaurant-activity (get restaurant-id dish) current-height)
          
          ;; Increment nonce
          (var-set allergen-record-nonce record-id)
          
          (ok record-id)
        )
      (err err-not-found)
    )
  )
)

(define-public (verify-allergen-info (dish-id uint))
  (let
    (
      (verification-id (+ (var-get verification-nonce) u1))
      (current-height stacks-block-height)
    )
    ;; Check if dish exists and has allergen info
    (match (map-get? dishes dish-id)
      dish
        (begin
          (asserts! (get allergen-info-recorded dish) (err err-not-found))
          
          ;; Get allergen record ID
          (match (map-get? dish-allergen-record dish-id)
            allergen-record-id
              (begin
                ;; Create verification record
                (map-set verifications verification-id
                  {
                    dish-id: dish-id,
                    customer: tx-sender,
                    verification-block: current-height,
                    allergen-record-id: allergen-record-id
                  }
                )
                
                ;; Increment restaurant verifications
                (increment-restaurant-verifications (get restaurant-id dish) current-height)
                
                ;; Increment nonce
                (var-set verification-nonce verification-id)
                
                (ok verification-id)
              )
            (err err-not-found)
          )
        )
      (err err-not-found)
    )
  )
)

(define-public (generate-alert
  (dish-id uint)
  (alert-message (string-ascii 500))
  (severity (string-ascii 20))
)
  (let
    (
      (alert-id (+ (var-get alert-nonce) u1))
      (current-height stacks-block-height)
    )
    ;; Check if dish exists
    (match (map-get? dishes dish-id)
      dish
        (begin
          ;; Create alert record
          (map-set alerts alert-id
            {
              dish-id: dish-id,
              alert-message: alert-message,
              severity: severity,
              created-block: current-height,
              created-by: tx-sender
            }
          )
          
          ;; Increment restaurant alerts
          (increment-restaurant-alerts (get restaurant-id dish) current-height)
          
          ;; Increment nonce
          (var-set alert-nonce alert-id)
          
          (ok alert-id)
        )
      (err err-not-found)
    )
  )
)

(define-public (update-restaurant-status (restaurant-id uint) (is-active bool))
  (let
    (
      (current-height stacks-block-height)
    )
    ;; Only restaurant owner can update status
    (asserts! (is-restaurant-owner restaurant-id tx-sender) (err err-unauthorized))
    
    (match (map-get? restaurants restaurant-id)
      restaurant
        (begin
          (map-set restaurants restaurant-id
            (merge restaurant { is-active: is-active })
          )
          (update-restaurant-activity restaurant-id current-height)
          (ok true)
        )
      (err err-not-found)
    )
  )
)

(define-public (update-dish-availability (dish-id uint) (is-available bool))
  (let
    (
      (current-height stacks-block-height)
    )
    ;; Check if dish exists
    (match (map-get? dishes dish-id)
      dish
        (begin
          ;; Verify caller is restaurant owner
          (asserts! (is-restaurant-owner (get restaurant-id dish) tx-sender) (err err-unauthorized))
          
          (map-set dishes dish-id
            (merge dish { is-available: is-available })
          )
          
          (update-restaurant-activity (get restaurant-id dish) current-height)
          (ok true)
        )
      (err err-not-found)
    )
  )
)

(define-public (update-allergen-info
  (dish-id uint)
  (allergens (string-ascii 500))
  (severity-level (string-ascii 20))
  (cross-contamination-risk bool)
  (preparation-notes (string-ascii 500))
)
  (let
    (
      (current-height stacks-block-height)
    )
    ;; Check if dish exists and has allergen info
    (match (map-get? dishes dish-id)
      dish
        (begin
          ;; Verify caller is restaurant owner
          (asserts! (is-restaurant-owner (get restaurant-id dish) tx-sender) (err err-unauthorized))
          (asserts! (get allergen-info-recorded dish) (err err-not-found))
          
          ;; Get existing allergen record ID
          (match (map-get? dish-allergen-record dish-id)
            record-id
              (begin
                ;; Update allergen record
                (map-set allergen-records record-id
                  {
                    dish-id: dish-id,
                    allergens: allergens,
                    severity-level: severity-level,
                    cross-contamination-risk: cross-contamination-risk,
                    preparation-notes: preparation-notes,
                    last-updated: current-height,
                    updated-by: tx-sender
                  }
                )
                
                (update-restaurant-activity (get restaurant-id dish) current-height)
                (ok record-id)
              )
            (err err-not-found)
          )
        )
      (err err-not-found)
    )
  )
)

;; title: allergen-registry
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

