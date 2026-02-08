;; title: streak-freeze-dependency-ratio
;; version: 1.0.0
;; summary: Tracks in-app purchases to maintain illusion of progress
;; description: Monitors the financial relationship between streak freeze purchases
;;              and actual learning progress, calculating dependency ratios and
;;              spending patterns versus tangible language acquisition outcomes.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-amount (err u201))
(define-constant err-invalid-streak (err u202))
(define-constant err-not-found (err u203))
(define-constant err-insufficient-data (err u204))
(define-constant err-contract-paused (err u205))

;; Streak freeze prices (in micro-STX)
(define-constant basic-freeze-price u100)
(define-constant premium-freeze-price u250)
(define-constant emergency-freeze-price u500)

;; Dependency thresholds
(define-constant high-dependency-threshold u75)
(define-constant medium-dependency-threshold u50)
(define-constant low-dependency-threshold u25)

;; data vars
;;
(define-data-var total-purchases uint u0)
(define-data-var total-revenue uint u0)
(define-data-var total-users uint u0)
(define-data-var contract-paused bool false)
(define-data-var global-dependency-ratio uint u0)

;; data maps
;;
;; User purchase history and metrics
(define-map user-purchase-data
  principal
  {
    total-purchases: uint,
    total-spent: uint,
    current-streak: uint,
    longest-streak: uint,
    freezes-used: uint,
    active-days: uint,
    missed-days-prevented: uint,
    last-purchase-block: uint
  }
)

;; Individual purchase records
(define-map purchase-records
  { user: principal, purchase-id: uint }
  {
    amount: uint,
    freeze-type: (string-ascii 20),
    block-height: uint,
    streak-at-purchase: uint,
    was-emergency: bool
  }
)

;; User learning progress metrics (self-reported or tracked)
(define-map learning-progress
  principal
  {
    lessons-completed: uint,
    vocabulary-learned: uint,
    conversation-attempts: uint,
    fluency-score: uint,
    last-progress-update: uint
  }
)

;; Dependency analysis per user
(define-map dependency-metrics
  principal
  {
    dependency-ratio: uint,
    spending-per-day: uint,
    freeze-frequency: uint,
    progress-to-spending-ratio: uint,
    addiction-score: uint
  }
)

;; Purchase counter per user
(define-map user-purchase-counter
  principal
  uint
)

;; public functions
;;

;; Purchase a streak freeze
(define-public (purchase-streak-freeze (freeze-type (string-ascii 20)) (current-streak uint))
  (let
    (
      (user tx-sender)
      (price (get-freeze-price freeze-type))
      (purchase-id (get-next-purchase-id user))
      (is-emergency (is-eq freeze-type "emergency"))
      (current-data (default-to
        { total-purchases: u0, total-spent: u0, current-streak: u0, longest-streak: u0,
          freezes-used: u0, active-days: u0, missed-days-prevented: u0, last-purchase-block: u0 }
        (map-get? user-purchase-data user)
      ))
    )
    ;; Validate
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (> price u0) err-invalid-amount)
    (asserts! (> current-streak u0) err-invalid-streak)
    
    ;; Record the purchase
    (map-set purchase-records
      { user: user, purchase-id: purchase-id }
      {
        amount: price,
        freeze-type: freeze-type,
        block-height: stacks-block-height,
        streak-at-purchase: current-streak,
        was-emergency: is-emergency
      }
    )
    
    ;; Update user data
    (let
      (
        (new-total-purchases (+ (get total-purchases current-data) u1))
        (new-total-spent (+ (get total-spent current-data) price))
        (new-longest-streak (if (> current-streak (get longest-streak current-data))
          current-streak
          (get longest-streak current-data)
        ))
      )
      (map-set user-purchase-data user
        {
          total-purchases: new-total-purchases,
          total-spent: new-total-spent,
          current-streak: current-streak,
          longest-streak: new-longest-streak,
          freezes-used: (+ (get freezes-used current-data) u1),
          active-days: (get active-days current-data),
          missed-days-prevented: (+ (get missed-days-prevented current-data) u1),
          last-purchase-block: stacks-block-height
        }
      )
      
      ;; Update dependency metrics
      (update-dependency-metrics user)
    )
    
    ;; Update global stats
    (var-set total-purchases (+ (var-get total-purchases) u1))
    (var-set total-revenue (+ (var-get total-revenue) price))
    
    ;; Increment purchase counter
    (map-set user-purchase-counter user (+ purchase-id u1))
    
    (ok { purchase-id: purchase-id, amount: price, streak-saved: current-streak })
  )
)

;; Update learning progress
(define-public (update-learning-progress 
  (lessons uint) 
  (vocabulary uint) 
  (conversations uint) 
  (fluency uint))
  (let
    (
      (user tx-sender)
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (<= fluency u100) err-invalid-amount)
    
    (map-set learning-progress user
      {
        lessons-completed: lessons,
        vocabulary-learned: vocabulary,
        conversation-attempts: conversations,
        fluency-score: fluency,
        last-progress-update: stacks-block-height
      }
    )
    
    ;; Recalculate dependency metrics
    (update-dependency-metrics user)
    (ok true)
  )
)

;; Record active learning day
(define-public (record-active-day)
  (let
    (
      (user tx-sender)
      (current-data (default-to
        { total-purchases: u0, total-spent: u0, current-streak: u0, longest-streak: u0,
          freezes-used: u0, active-days: u0, missed-days-prevented: u0, last-purchase-block: u0 }
        (map-get? user-purchase-data user)
      ))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    
    (map-set user-purchase-data user
      (merge current-data {
        active-days: (+ (get active-days current-data) u1),
        current-streak: (+ (get current-streak current-data) u1)
      })
    )
    (ok true)
  )
)

;; Admin function to toggle pause
(define-public (toggle-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; read only functions
;;

;; Get user purchase data
(define-read-only (get-user-data (user principal))
  (ok (map-get? user-purchase-data user))
)

;; Get specific purchase record
(define-read-only (get-purchase-record (user principal) (purchase-id uint))
  (ok (map-get? purchase-records { user: user, purchase-id: purchase-id }))
)

;; Get user learning progress
(define-read-only (get-learning-progress (user principal))
  (ok (map-get? learning-progress user))
)

;; Get dependency metrics
(define-read-only (get-dependency-metrics (user principal))
  (ok (map-get? dependency-metrics user))
)

;; Calculate dependency ratio for user
(define-read-only (calculate-dependency-ratio (user principal))
  (match (map-get? user-purchase-data user)
    data
      (let
        (
          (active-days (get active-days data))
          (freezes-used (get freezes-used data))
        )
        (if (> active-days u0)
          (ok (/ (* freezes-used u100) (+ active-days freezes-used)))
          (ok u0)
        )
      )
    (ok u0)
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-purchases: (var-get total-purchases),
    total-revenue: (var-get total-revenue),
    total-users: (var-get total-users),
    global-dependency-ratio: (var-get global-dependency-ratio),
    average-purchase-value: (if (> (var-get total-purchases) u0)
      (/ (var-get total-revenue) (var-get total-purchases))
      u0
    )
  })
)

;; Check if user is highly dependent
(define-read-only (is-highly-dependent (user principal))
  (match (map-get? user-purchase-data user)
    data
      (let
        (
          (active-days (get active-days data))
          (freezes-used (get freezes-used data))
          (ratio (if (> active-days u0)
            (/ (* freezes-used u100) (+ active-days freezes-used))
            u0
          ))
        )
        (ok (>= ratio high-dependency-threshold))
      )
    (ok false)
  )
)

;; Get spending efficiency (progress per STX spent)
(define-read-only (get-spending-efficiency (user principal))
  (let
    (
      (purchase-data (map-get? user-purchase-data user))
      (progress-data (map-get? learning-progress user))
    )
    (match purchase-data
      p-data
        (match progress-data
          l-data
            (if (> (get total-spent p-data) u0)
              (ok (/ (* (get fluency-score l-data) u100) (get total-spent p-data)))
              (ok u0)
            )
          (ok u0)
        )
      (ok u0)
    )
  )
)

;; Check if contract is paused
(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

;; private functions
;;

;; Get freeze price based on type
(define-private (get-freeze-price (freeze-type (string-ascii 20)))
  (if (is-eq freeze-type "basic")
    basic-freeze-price
    (if (is-eq freeze-type "premium")
      premium-freeze-price
      (if (is-eq freeze-type "emergency")
        emergency-freeze-price
        u0
      )
    )
  )
)

;; Get next purchase ID for user
(define-private (get-next-purchase-id (user principal))
  (default-to u0 (map-get? user-purchase-counter user))
)

;; Update dependency metrics for user
(define-private (update-dependency-metrics (user principal))
  (let
    (
      (purchase-data (map-get? user-purchase-data user))
      (progress-data (map-get? learning-progress user))
    )
    (match purchase-data
      p-data
        (let
          (
            (active-days (get active-days p-data))
            (freezes-used (get freezes-used p-data))
            (total-spent (get total-spent p-data))
            (dependency-ratio (if (> active-days u0)
              (/ (* freezes-used u100) (+ active-days freezes-used))
              u0
            ))
            (spending-per-day (if (> active-days u0)
              (/ total-spent active-days)
              u0
            ))
            (freeze-frequency (if (> active-days u0)
              (/ (* freezes-used u100) active-days)
              u0
            ))
          )
          (map-set dependency-metrics user
            {
              dependency-ratio: dependency-ratio,
              spending-per-day: spending-per-day,
              freeze-frequency: freeze-frequency,
              progress-to-spending-ratio: u0,
              addiction-score: (calculate-addiction-score dependency-ratio freeze-frequency)
            }
          )
          true
        )
      false
    )
  )
)

;; Calculate addiction score
(define-private (calculate-addiction-score (dependency uint) (frequency uint))
  (let
    (
      (weighted-dependency (/ (* dependency u60) u100))
      (weighted-frequency (/ (* frequency u40) u100))
    )
    (+ weighted-dependency weighted-frequency)
  )
)

