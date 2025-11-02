;; pixel-nitpicker-pacifier.clar
;; Auto-generates multiple design options (A/B/C) to satisfy stakeholders and end debates
;; Creates variations based on design tokens to facilitate decision-making

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-max-options-reached (err u205))

(define-constant max-options-per-set u10)

;; Data Variables
(define-data-var option-set-counter uint u0)
(define-data-var option-counter uint u0)
(define-data-var decision-counter uint u0)

;; Data Maps

;; Option Set: a collection of design alternatives for a specific decision
(define-map option-sets
  { set-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 300),
    creator: principal,
    decision-type: (string-ascii 50),  ;; "button", "layout", "color-scheme", etc.
    created-at: uint,
    is-finalized: bool,
    selected-option-id: (optional uint)
  }
)

;; Individual Design Option within a set
(define-map design-options
  { option-id: uint }
  {
    set-id: uint,
    option-label: (string-ascii 10),  ;; "A", "B", "C", etc.
    
    ;; Design token values for this option
    primary-color: uint,
    secondary-color: uint,
    accent-color: uint,
    spacing: uint,
    font-size: uint,
    font-weight: uint,
    border-radius: uint,
    border-width: uint,
    
    ;; Variation metadata
    variation-intensity: uint,  ;; How different from base (1-10)
    rationale: (string-ascii 200),
    created-at: uint
  }
)

;; Track which options belong to which set
(define-map set-options
  { set-id: uint, option-id: uint }
  { is-member: bool }
)

;; Decision history - tracks what was selected and why
(define-map decisions
  { decision-id: uint }
  {
    set-id: uint,
    selected-option-id: uint,
    decided-by: principal,
    decided-at: uint,
    feedback: (string-ascii 300)
  }
)

;; Vote tracking for collaborative decisions
(define-map option-votes
  { option-id: uint, voter: principal }
  { voted: bool, vote-weight: uint }
)

(define-map option-vote-counts
  { option-id: uint }
  { total-votes: uint }
)

;; Read-only functions

;; Get option set details
(define-read-only (get-option-set (set-id uint))
  (map-get? option-sets { set-id: set-id })
)

;; Get design option details
(define-read-only (get-design-option (option-id uint))
  (map-get? design-options { option-id: option-id })
)

;; Check if option belongs to set
(define-read-only (is-option-in-set (set-id uint) (option-id uint))
  (default-to false (get is-member (map-get? set-options { set-id: set-id, option-id: option-id })))
)

;; Get vote count for an option
(define-read-only (get-vote-count (option-id uint))
  (default-to u0 (get total-votes (map-get? option-vote-counts { option-id: option-id })))
)

;; Check if user has voted
(define-read-only (has-voted (option-id uint) (voter principal))
  (default-to false (get voted (map-get? option-votes { option-id: option-id, voter: voter })))
)

;; Get decision details
(define-read-only (get-decision (decision-id uint))
  (map-get? decisions { decision-id: decision-id })
)

;; Get current counters
(define-read-only (get-option-set-count)
  (ok (var-get option-set-counter))
)

(define-read-only (get-option-count)
  (ok (var-get option-counter))
)

;; Public functions

;; Create a new option set
(define-public (create-option-set
  (name (string-ascii 100))
  (description (string-ascii 300))
  (decision-type (string-ascii 50))
)
  (let
    (
      (new-set-id (+ (var-get option-set-counter) u1))
    )
    (map-set option-sets
      { set-id: new-set-id }
      {
        name: name,
        description: description,
        creator: tx-sender,
        decision-type: decision-type,
        created-at: stacks-block-height,
        is-finalized: false,
        selected-option-id: none
      }
    )
    (var-set option-set-counter new-set-id)
    (ok new-set-id)
  )
)

;; Add a design option to a set
(define-public (add-design-option
  (set-id uint)
  (option-label (string-ascii 10))
  (primary-color uint)
  (secondary-color uint)
  (accent-color uint)
  (spacing uint)
  (font-size uint)
  (font-weight uint)
  (border-radius uint)
  (border-width uint)
  (variation-intensity uint)
  (rationale (string-ascii 200))
)
  (let
    (
      (option-set (unwrap! (map-get? option-sets { set-id: set-id }) err-not-found))
      (new-option-id (+ (var-get option-counter) u1))
    )
    ;; Verify set exists and is not finalized
    (asserts! (not (get is-finalized option-set)) err-invalid-input)
    ;; Verify caller is the creator
    (asserts! (is-eq (get creator option-set) tx-sender) err-unauthorized)
    ;; Verify variation intensity is valid
    (asserts! (and (>= variation-intensity u1) (<= variation-intensity u10)) err-invalid-input)
    
    ;; Create the option
    (map-set design-options
      { option-id: new-option-id }
      {
        set-id: set-id,
        option-label: option-label,
        primary-color: primary-color,
        secondary-color: secondary-color,
        accent-color: accent-color,
        spacing: spacing,
        font-size: font-size,
        font-weight: font-weight,
        border-radius: border-radius,
        border-width: border-width,
        variation-intensity: variation-intensity,
        rationale: rationale,
        created-at: stacks-block-height
      }
    )
    
    ;; Link option to set
    (map-set set-options
      { set-id: set-id, option-id: new-option-id }
      { is-member: true }
    )
    
    ;; Initialize vote count
    (map-set option-vote-counts
      { option-id: new-option-id }
      { total-votes: u0 }
    )
    
    (var-set option-counter new-option-id)
    (ok new-option-id)
  )
)

;; Generate automatic variations (simplified version)
(define-public (generate-variations
  (set-id uint)
  (base-primary-color uint)
  (base-secondary-color uint)
  (base-spacing uint)
  (base-font-size uint)
)
  (let
    (
      (option-set (unwrap! (map-get? option-sets { set-id: set-id }) err-not-found))
    )
    ;; Verify caller is the creator
    (asserts! (is-eq (get creator option-set) tx-sender) err-unauthorized)
    
    ;; Generate Option A (Conservative)
    (try! (add-design-option
      set-id
      "A"
      base-primary-color
      base-secondary-color
      (+ base-primary-color u1000)
      base-spacing
      base-font-size
      u400
      u4
      u1
      u3
      "Conservative approach with minimal changes"
    ))
    
    ;; Generate Option B (Moderate)
    (try! (add-design-option
      set-id
      "B"
      (+ base-primary-color u2000)
      (+ base-secondary-color u1500)
      (+ base-primary-color u3000)
      (+ base-spacing u4)
      (+ base-font-size u2)
      u500
      u8
      u2
      u6
      "Balanced variation with moderate adjustments"
    ))
    
    ;; Generate Option C (Bold)
    (try! (add-design-option
      set-id
      "C"
      (+ base-primary-color u5000)
      (+ base-secondary-color u3000)
      (+ base-primary-color u7000)
      (+ base-spacing u8)
      (+ base-font-size u4)
      u700
      u16
      u3
      u9
      "Bold approach with significant differentiation"
    ))
    
    (ok true)
  )
)

;; Vote on an option
(define-public (vote-for-option (option-id uint) (vote-weight uint))
  (let
    (
      (option (unwrap! (map-get? design-options { option-id: option-id }) err-not-found))
      (current-votes (get-vote-count option-id))
    )
    ;; Check if user already voted
    (asserts! (not (has-voted option-id tx-sender)) err-already-exists)
    ;; Validate vote weight
    (asserts! (and (>= vote-weight u1) (<= vote-weight u10)) err-invalid-input)
    
    ;; Record vote
    (map-set option-votes
      { option-id: option-id, voter: tx-sender }
      { voted: true, vote-weight: vote-weight }
    )
    
    ;; Update vote count
    (map-set option-vote-counts
      { option-id: option-id }
      { total-votes: (+ current-votes vote-weight) }
    )
    
    (ok (+ current-votes vote-weight))
  )
)

;; Record final decision
(define-public (record-selection
  (set-id uint)
  (option-id uint)
  (feedback (string-ascii 300))
)
  (let
    (
      (option-set (unwrap! (map-get? option-sets { set-id: set-id }) err-not-found))
      (option (unwrap! (map-get? design-options { option-id: option-id }) err-not-found))
      (new-decision-id (+ (var-get decision-counter) u1))
    )
    ;; Verify option belongs to set
    (asserts! (is-eq (get set-id option) set-id) err-invalid-input)
    ;; Verify caller is the creator or has permission
    (asserts! (is-eq (get creator option-set) tx-sender) err-unauthorized)
    ;; Verify set is not already finalized
    (asserts! (not (get is-finalized option-set)) err-invalid-input)
    
    ;; Record the decision
    (map-set decisions
      { decision-id: new-decision-id }
      {
        set-id: set-id,
        selected-option-id: option-id,
        decided-by: tx-sender,
        decided-at: stacks-block-height,
        feedback: feedback
      }
    )
    
    ;; Update the option set
    (map-set option-sets
      { set-id: set-id }
      (merge option-set {
        is-finalized: true,
        selected-option-id: (some option-id)
      })
    )
    
    (var-set decision-counter new-decision-id)
    (ok new-decision-id)
  )
)

;; Reopen a finalized set for modifications
(define-public (reopen-option-set (set-id uint))
  (let
    (
      (option-set (unwrap! (map-get? option-sets { set-id: set-id }) err-not-found))
    )
    ;; Only creator can reopen
    (asserts! (is-eq (get creator option-set) tx-sender) err-owner-only)
    
    (map-set option-sets
      { set-id: set-id }
      (merge option-set {
        is-finalized: false,
        selected-option-id: none
      })
    )
    (ok true)
  )
)

;; title: pixel-nitpicker-pacifier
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

