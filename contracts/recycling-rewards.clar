;; School Recycling Rewards System
;; A blockchain-based platform rewarding schools with tokens for recyclable material collections

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-registered (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-invalid-material (err u103))
(define-constant err-invalid-weight (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-not-found (err u107))
(define-constant err-contract-paused (err u108))
(define-constant err-invalid-rate (err u109))

;; Material type constants
(define-constant material-plastic u1)
(define-constant material-paper u2)
(define-constant material-metal u3)
(define-constant material-glass u4)
(define-constant material-ewaste u5)

;; Data Variables
(define-data-var submission-nonce uint u0)
(define-data-var redemption-nonce uint u0)
(define-data-var contract-paused bool false)
(define-data-var total-tokens-issued uint u0)
(define-data-var total-tokens-redeemed uint u0)
(define-data-var total-recycling-weight uint u0)

;; Material rate mapping (tokens per kg)
(define-map material-rates
  uint
  uint
)

;; School registration data
(define-map schools
  principal
  {
    registered: bool,
    school-name: (string-ascii 100),
    registration-block: uint,
    total-submissions: uint,
    total-weight-collected: uint,
    total-tokens-earned: uint,
    total-tokens-spent: uint
  }
)

;; Token balances
(define-map token-balances
  principal
  uint
)

;; Recycling submissions
(define-map submissions
  uint
  {
    school: principal,
    material-type: uint,
    weight-kg: uint,
    tokens-awarded: uint,
    submission-block: uint,
    verified: bool
  }
)

;; School submission history
(define-map school-submissions
  { school: principal, submission-index: uint }
  uint
)

;; Redemption records
(define-map redemptions
  uint
  {
    school: principal,
    amount: uint,
    redemption-block: uint,
    description: (string-ascii 200)
  }
)

;; School redemption history
(define-map school-redemptions
  { school: principal, redemption-index: uint }
  uint
)

;; Initialize material rates
(map-set material-rates material-plastic u10)
(map-set material-rates material-paper u5)
(map-set material-rates material-metal u15)
(map-set material-rates material-glass u8)
(map-set material-rates material-ewaste u20)

;; Private Functions

(define-private (is-valid-material (material uint))
  (or
    (is-eq material material-plastic)
    (or
      (is-eq material material-paper)
      (or
        (is-eq material material-metal)
        (or
          (is-eq material material-glass)
          (is-eq material material-ewaste)
        )
      )
    )
  )
)

(define-private (calculate-tokens (material uint) (weight uint))
  (let
    (
      (rate (default-to u0 (map-get? material-rates material)))
    )
    (* rate weight)
  )
)

(define-private (add-tokens (school principal) (amount uint))
  (begin
    (let
      (
        (current-balance (default-to u0 (map-get? token-balances school)))
      )
      (map-set token-balances school (+ current-balance amount))
      (var-set total-tokens-issued (+ (var-get total-tokens-issued) amount))
    )
    true
  )
)

(define-private (deduct-tokens (school principal) (amount uint))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances school)))
    )
    (if (>= current-balance amount)
      (begin
        (map-set token-balances school (- current-balance amount))
        (var-set total-tokens-redeemed (+ (var-get total-tokens-redeemed) amount))
        (ok true)
      )
      err-insufficient-balance
    )
  )
)

;; Public Functions

(define-public (register-school (school-name (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (existing-school (map-get? schools caller))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-none existing-school) err-already-registered)
    (map-set schools caller {
      registered: true,
      school-name: school-name,
      registration-block: stacks-block-height,
      total-submissions: u0,
      total-weight-collected: u0,
      total-tokens-earned: u0,
      total-tokens-spent: u0
    })
    (map-set token-balances caller u0)
    (ok true)
  )
)

(define-public (submit-recycling (material-type uint) (weight-kg uint))
  (let
    (
      (caller tx-sender)
      (school-data (map-get? schools caller))
      (current-nonce (var-get submission-nonce))
      (new-nonce (+ current-nonce u1))
      (tokens-to-award (calculate-tokens material-type weight-kg))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-some school-data) err-not-registered)
    (asserts! (is-valid-material material-type) err-invalid-material)
    (asserts! (> weight-kg u0) err-invalid-weight)
    
    (let
      (
        (school-info (unwrap! school-data err-not-registered))
        (current-submissions (get total-submissions school-info))
      )
      ;; Record submission
      (map-set submissions new-nonce {
        school: caller,
        material-type: material-type,
        weight-kg: weight-kg,
        tokens-awarded: tokens-to-award,
        submission-block: stacks-block-height,
        verified: true
      })
      
      ;; Update school submission index
      (map-set school-submissions 
        { school: caller, submission-index: current-submissions }
        new-nonce
      )
      
      ;; Update school data
      (map-set schools caller (merge school-info {
        total-submissions: (+ current-submissions u1),
        total-weight-collected: (+ (get total-weight-collected school-info) weight-kg),
        total-tokens-earned: (+ (get total-tokens-earned school-info) tokens-to-award)
      }))
      
      ;; Award tokens
      (add-tokens caller tokens-to-award)
      
      ;; Update global stats
      (var-set submission-nonce new-nonce)
      (var-set total-recycling-weight (+ (var-get total-recycling-weight) weight-kg))
      
      (ok new-nonce)
    )
  )
)

(define-public (redeem-tokens (amount uint) (description (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (school-data (map-get? schools caller))
      (current-nonce (var-get redemption-nonce))
      (new-nonce (+ current-nonce u1))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-some school-data) err-not-registered)
    (asserts! (> amount u0) err-invalid-amount)
    
    (let
      (
        (school-info (unwrap! school-data err-not-registered))
        (current-redemptions (get total-submissions school-info))
      )
      ;; Deduct tokens
      (try! (deduct-tokens caller amount))
      
      ;; Record redemption
      (map-set redemptions new-nonce {
        school: caller,
        amount: amount,
        redemption-block: stacks-block-height,
        description: description
      })
      
      ;; Update school redemption index
      (map-set school-redemptions
        { school: caller, redemption-index: current-redemptions }
        new-nonce
      )
      
      ;; Update school data
      (map-set schools caller (merge school-info {
        total-tokens-spent: (+ (get total-tokens-spent school-info) amount)
      }))
      
      ;; Update nonce
      (var-set redemption-nonce new-nonce)
      
      (ok new-nonce)
    )
  )
)

(define-public (update-material-rate (material uint) (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-valid-material material) err-invalid-material)
    (asserts! (> new-rate u0) err-invalid-rate)
    (map-set material-rates material new-rate)
    (ok true)
  )
)

(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

(define-public (update-school-info (new-name (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (school-data (map-get? schools caller))
    )
    (asserts! (is-some school-data) err-not-registered)
    (let
      (
        (school-info (unwrap! school-data err-not-registered))
      )
      (map-set schools caller (merge school-info {
        school-name: new-name
      }))
      (ok true)
    )
  )
)

;; Read-Only Functions

(define-read-only (get-school-info (school principal))
  (map-get? schools school)
)

(define-read-only (get-token-balance (school principal))
  (ok (default-to u0 (map-get? token-balances school)))
)

(define-read-only (get-submission-details (submission-id uint))
  (map-get? submissions submission-id)
)

(define-read-only (get-school-submission (school principal) (index uint))
  (match (map-get? school-submissions { school: school, submission-index: index })
    submission-id (map-get? submissions submission-id)
    none
  )
)

(define-read-only (get-redemption-details (redemption-id uint))
  (map-get? redemptions redemption-id)
)

(define-read-only (get-school-redemption (school principal) (index uint))
  (match (map-get? school-redemptions { school: school, redemption-index: index })
    redemption-id (map-get? redemptions redemption-id)
    none
  )
)

(define-read-only (get-material-rate (material uint))
  (ok (default-to u0 (map-get? material-rates material)))
)

(define-read-only (get-contract-stats)
  (ok {
    total-tokens-issued: (var-get total-tokens-issued),
    total-tokens-redeemed: (var-get total-tokens-redeemed),
    total-recycling-weight: (var-get total-recycling-weight),
    total-submissions: (var-get submission-nonce),
    total-redemptions: (var-get redemption-nonce),
    contract-paused: (var-get contract-paused)
  })
)

(define-read-only (is-school-registered (school principal))
  (match (map-get? schools school)
    school-data (ok (get registered school-data))
    (ok false)
  )
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (calculate-potential-tokens (material uint) (weight uint))
  (if (is-valid-material material)
    (ok (calculate-tokens material weight))
    err-invalid-material
  )
)

(define-read-only (get-all-material-rates)
  (ok {
    plastic: (default-to u0 (map-get? material-rates material-plastic)),
    paper: (default-to u0 (map-get? material-rates material-paper)),
    metal: (default-to u0 (map-get? material-rates material-metal)),
    glass: (default-to u0 (map-get? material-rates material-glass)),
    ewaste: (default-to u0 (map-get? material-rates material-ewaste))
  })
)

(define-read-only (get-school-summary (school principal))
  (match (map-get? schools school)
    school-data
      (ok {
        school-info: school-data,
        token-balance: (default-to u0 (map-get? token-balances school)),
        available-tokens: (- (get total-tokens-earned school-data) (get total-tokens-spent school-data))
      })
    err-not-registered
  )
)

;; title: recycling-rewards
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

