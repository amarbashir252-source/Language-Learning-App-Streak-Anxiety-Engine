;; title: owl-notification-terror-level
;; version: 1.0.0
;; summary: Quantifies fear-based lesson completion at 11:58 PM
;; description: Monitors and tracks the terror level of users completing language learning
;;              lessons at the last minute, measuring panic-driven engagement patterns.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-time (err u101))
(define-constant err-invalid-terror-level (err u102))
(define-constant err-not-found (err u103))
(define-constant err-already-recorded (err u104))

;; Maximum terror level (0-100 scale)
(define-constant max-terror-level u100)

;; Critical time window (23:00 - 23:59)
(define-constant critical-hour-start u23)
(define-constant critical-hour-end u23)
(define-constant critical-minute-start u0)
(define-constant critical-minute-end u59)

;; data vars
;;
(define-data-var total-terror-events uint u0)
(define-data-var total-late-night-completions uint u0)
(define-data-var global-terror-score uint u0)
(define-data-var contract-paused bool false)

;; data maps
;;
;; Track individual user terror metrics
(define-map user-terror-scores
  principal
  {
    total-events: uint,
    cumulative-terror: uint,
    average-terror: uint,
    last-event-block: uint,
    streak-panic-count: uint,
    late-night-completions: uint
  }
)

;; Track specific terror events with timestamp
(define-map terror-events
  { user: principal, event-id: uint }
  {
    hour: uint,
    minute: uint,
    terror-level: uint,
    block-height: uint,
    is-critical-time: bool
  }
)

;; Daily terror statistics
(define-map daily-terror-stats
  { day: uint }
  {
    total-events: uint,
    average-terror: uint,
    peak-terror: uint,
    critical-time-events: uint
  }
)

;; User event counter for unique event IDs
(define-map user-event-counter
  principal
  uint
)

;; public functions
;;

;; Record a terror event when user completes lesson under pressure
(define-public (record-terror-event (hour uint) (minute uint))
  (let
    (
      (user tx-sender)
      (terror-level (calculate-terror-level hour minute))
      (is-critical (is-critical-time hour minute))
      (event-id (get-next-event-id user))
      (current-stats (default-to
        { total-events: u0, cumulative-terror: u0, average-terror: u0, 
          last-event-block: u0, streak-panic-count: u0, late-night-completions: u0 }
        (map-get? user-terror-scores user)
      ))
    )
    ;; Validate inputs
    (asserts! (not (var-get contract-paused)) (err u105))
    (asserts! (and (<= hour u23) (<= minute u59)) err-invalid-time)
    
    ;; Store the terror event
    (map-set terror-events
      { user: user, event-id: event-id }
      {
        hour: hour,
        minute: minute,
        terror-level: terror-level,
        block-height: stacks-block-height,
        is-critical-time: is-critical
      }
    )
    
    ;; Update user statistics
    (let
      (
        (new-total-events (+ (get total-events current-stats) u1))
        (new-cumulative (+ (get cumulative-terror current-stats) terror-level))
        (new-late-night (if is-critical 
          (+ (get late-night-completions current-stats) u1)
          (get late-night-completions current-stats)
        ))
      )
      (map-set user-terror-scores user
        {
          total-events: new-total-events,
          cumulative-terror: new-cumulative,
          average-terror: (/ new-cumulative new-total-events),
          last-event-block: stacks-block-height,
          streak-panic-count: (if is-critical
            (+ (get streak-panic-count current-stats) u1)
            (get streak-panic-count current-stats)
          ),
          late-night-completions: new-late-night
        }
      )
    )
    
    ;; Update global statistics
    (var-set total-terror-events (+ (var-get total-terror-events) u1))
    (if is-critical
      (var-set total-late-night-completions (+ (var-get total-late-night-completions) u1))
      true
    )
    (var-set global-terror-score (+ (var-get global-terror-score) terror-level))
    
    ;; Increment user event counter
    (map-set user-event-counter user (+ event-id u1))
    
    (ok { event-id: event-id, terror-level: terror-level, is-critical: is-critical })
  )
)

;; Update terror level manually (for corrections)
(define-public (update-terror-event (event-id uint) (new-hour uint) (new-minute uint))
  (let
    (
      (user tx-sender)
      (event-data (unwrap! (map-get? terror-events { user: user, event-id: event-id }) err-not-found))
      (new-terror-level (calculate-terror-level new-hour new-minute))
      (is-critical (is-critical-time new-hour new-minute))
    )
    (asserts! (not (var-get contract-paused)) (err u105))
    (asserts! (and (<= new-hour u23) (<= new-minute u59)) err-invalid-time)
    
    (map-set terror-events
      { user: user, event-id: event-id }
      (merge event-data {
        hour: new-hour,
        minute: new-minute,
        terror-level: new-terror-level,
        is-critical-time: is-critical
      })
    )
    (ok true)
  )
)

;; Admin function to pause contract
(define-public (toggle-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; read only functions
;;

;; Get user's terror score statistics
(define-read-only (get-user-terror-stats (user principal))
  (ok (map-get? user-terror-scores user))
)

;; Get specific terror event
(define-read-only (get-terror-event (user principal) (event-id uint))
  (ok (map-get? terror-events { user: user, event-id: event-id }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-events: (var-get total-terror-events),
    late-night-completions: (var-get total-late-night-completions),
    global-terror-score: (var-get global-terror-score),
    average-global-terror: (if (> (var-get total-terror-events) u0)
      (/ (var-get global-terror-score) (var-get total-terror-events))
      u0
    )
  })
)

;; Check if time is in critical window
(define-read-only (is-critical-time (hour uint) (minute uint))
  (and
    (>= hour critical-hour-start)
    (<= hour critical-hour-end)
    (>= minute critical-minute-start)
    (<= minute critical-minute-end)
  )
)

;; Get user's panic ratio (critical time events / total events)
(define-read-only (get-panic-ratio (user principal))
  (match (map-get? user-terror-scores user)
    stats
      (if (> (get total-events stats) u0)
        (ok (/ (* (get streak-panic-count stats) u100) (get total-events stats)))
        (ok u0)
      )
    (ok u0)
  )
)

;; Check if contract is paused
(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

;; private functions
;;

;; Calculate terror level based on time (closer to midnight = higher terror)
(define-private (calculate-terror-level (hour uint) (minute uint))
  (if (is-critical-time hour minute)
    ;; Critical time: 23:00-23:59, scale from 50-100 based on minute
    (+ u50 (/ (* minute u50) u59))
    ;; Non-critical time: scale from 0-49 based on hour (evening = higher)
    (if (>= hour u18)
      (/ (* (- hour u18) u50) u5) ;; 18:00-22:59 scales 0-49
      (/ (* hour u20) u24) ;; 00:00-17:59 scales 0-20
    )
  )
)

;; Get next event ID for user
(define-private (get-next-event-id (user principal))
  (default-to u0 (map-get? user-event-counter user))
)

