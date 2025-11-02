;; taste-to-token-mapper.clar
;; Maps subjective design preferences ("vibes" and "taste") to objective design tokens
;; Converts phrases like "make it pop" into concrete color, spacing, and typography values

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var profile-counter uint u0)
(define-data-var vibe-counter uint u0)

;; Data Maps

;; Taste Profile: stores complete design token set
(define-map taste-profiles
  { profile-id: uint }
  {
    name: (string-ascii 50),
    creator: principal,
    
    ;; Color tokens (hex values as uint for simplicity)
    primary-color: uint,
    secondary-color: uint,
    accent-color: uint,
    background-color: uint,
    text-color: uint,
    
    ;; Spacing tokens (in pixels)
    spacing-xs: uint,
    spacing-sm: uint,
    spacing-md: uint,
    spacing-lg: uint,
    spacing-xl: uint,
    
    ;; Typography tokens
    font-size-sm: uint,
    font-size-base: uint,
    font-size-lg: uint,
    font-size-xl: uint,
    font-weight: uint,
    line-height: uint,
    
    ;; Metadata
    created-at: uint,
    is-active: bool
  }
)

;; Vibe to Profile Mapping: maps subjective descriptors to profile IDs
(define-map vibe-mappings
  { vibe-name: (string-ascii 50) }
  {
    profile-id: uint,
    intensity: uint,  ;; 1-10 scale for how strongly this vibe applies
    description: (string-ascii 200),
    created-by: principal
  }
)

;; Profile ownership and permissions
(define-map profile-permissions
  { profile-id: uint, user: principal }
  { can-edit: bool }
)

;; Usage tracking for analytics
(define-map profile-usage-count
  { profile-id: uint }
  { usage-count: uint }
)

;; Read-only functions

;; Get a taste profile by ID
(define-read-only (get-taste-profile (profile-id uint))
  (map-get? taste-profiles { profile-id: profile-id })
)

;; Get vibe mapping
(define-read-only (get-vibe-mapping (vibe-name (string-ascii 50)))
  (map-get? vibe-mappings { vibe-name: vibe-name })
)

;; Get profile ID from vibe name
(define-read-only (map-vibe-to-profile-id (vibe-name (string-ascii 50)))
  (match (map-get? vibe-mappings { vibe-name: vibe-name })
    mapping (ok (get profile-id mapping))
    err-not-found
  )
)

;; Get complete token set for a vibe
(define-read-only (get-tokens-for-vibe (vibe-name (string-ascii 50)))
  (match (map-get? vibe-mappings { vibe-name: vibe-name })
    mapping (get-taste-profile (get profile-id mapping))
    none
  )
)

;; Check if user has permission to edit profile
(define-read-only (can-edit-profile (profile-id uint) (user principal))
  (match (map-get? taste-profiles { profile-id: profile-id })
    profile (or 
      (is-eq (get creator profile) user)
      (default-to false (get can-edit (map-get? profile-permissions { profile-id: profile-id, user: user })))
    )
    false
  )
)

;; Get usage count for a profile
(define-read-only (get-profile-usage (profile-id uint))
  (default-to u0 (get usage-count (map-get? profile-usage-count { profile-id: profile-id })))
)

;; Get current profile counter
(define-read-only (get-profile-count)
  (ok (var-get profile-counter))
)

;; Public functions

;; Register a new taste profile
(define-public (register-taste-profile
  (name (string-ascii 50))
  (primary-color uint)
  (secondary-color uint)
  (accent-color uint)
  (background-color uint)
  (text-color uint)
  (spacing-xs uint)
  (spacing-sm uint)
  (spacing-md uint)
  (spacing-lg uint)
  (spacing-xl uint)
  (font-size-sm uint)
  (font-size-base uint)
  (font-size-lg uint)
  (font-size-xl uint)
  (font-weight uint)
  (line-height uint)
)
  (let
    (
      (new-profile-id (+ (var-get profile-counter) u1))
    )
    ;; Store the profile
    (map-set taste-profiles
      { profile-id: new-profile-id }
      {
        name: name,
        creator: tx-sender,
        primary-color: primary-color,
        secondary-color: secondary-color,
        accent-color: accent-color,
        background-color: background-color,
        text-color: text-color,
        spacing-xs: spacing-xs,
        spacing-sm: spacing-sm,
        spacing-md: spacing-md,
        spacing-lg: spacing-lg,
        spacing-xl: spacing-xl,
        font-size-sm: font-size-sm,
        font-size-base: font-size-base,
        font-size-lg: font-size-lg,
        font-size-xl: font-size-xl,
        font-weight: font-weight,
        line-height: line-height,
        created-at: stacks-block-height,
        is-active: true
      }
    )
    ;; Initialize usage count
    (map-set profile-usage-count
      { profile-id: new-profile-id }
      { usage-count: u0 }
    )
    ;; Increment counter
    (var-set profile-counter new-profile-id)
    (ok new-profile-id)
  )
)

;; Map a vibe to an existing profile
(define-public (create-vibe-mapping
  (vibe-name (string-ascii 50))
  (profile-id uint)
  (intensity uint)
  (description (string-ascii 200))
)
  (begin
    ;; Verify profile exists
    (asserts! (is-some (map-get? taste-profiles { profile-id: profile-id })) err-not-found)
    ;; Verify vibe doesn't already exist
    (asserts! (is-none (map-get? vibe-mappings { vibe-name: vibe-name })) err-already-exists)
    ;; Verify intensity is valid (1-10)
    (asserts! (and (>= intensity u1) (<= intensity u10)) err-invalid-input)
    
    ;; Create mapping
    (map-set vibe-mappings
      { vibe-name: vibe-name }
      {
        profile-id: profile-id,
        intensity: intensity,
        description: description,
        created-by: tx-sender
      }
    )
    (ok true)
  )
)

;; Update an existing taste profile (only by creator or authorized users)
(define-public (update-taste-profile
  (profile-id uint)
  (primary-color uint)
  (secondary-color uint)
  (accent-color uint)
  (background-color uint)
  (text-color uint)
)
  (let
    (
      (profile (unwrap! (map-get? taste-profiles { profile-id: profile-id }) err-not-found))
    )
    ;; Check permissions
    (asserts! (can-edit-profile profile-id tx-sender) err-unauthorized)
    
    ;; Update only color values (partial update example)
    (map-set taste-profiles
      { profile-id: profile-id }
      (merge profile {
        primary-color: primary-color,
        secondary-color: secondary-color,
        accent-color: accent-color,
        background-color: background-color,
        text-color: text-color
      })
    )
    (ok true)
  )
)

;; Grant edit permission to another user
(define-public (grant-edit-permission (profile-id uint) (user principal))
  (let
    (
      (profile (unwrap! (map-get? taste-profiles { profile-id: profile-id }) err-not-found))
    )
    ;; Only creator can grant permissions
    (asserts! (is-eq (get creator profile) tx-sender) err-owner-only)
    
    (map-set profile-permissions
      { profile-id: profile-id, user: user }
      { can-edit: true }
    )
    (ok true)
  )
)

;; Increment usage count when a profile is used
(define-public (record-profile-usage (profile-id uint))
  (let
    (
      (current-count (get-profile-usage profile-id))
    )
    ;; Verify profile exists
    (asserts! (is-some (map-get? taste-profiles { profile-id: profile-id })) err-not-found)
    
    (map-set profile-usage-count
      { profile-id: profile-id }
      { usage-count: (+ current-count u1) }
    )
    (ok (+ current-count u1))
  )
)

;; Deactivate a profile (soft delete)
(define-public (deactivate-profile (profile-id uint))
  (let
    (
      (profile (unwrap! (map-get? taste-profiles { profile-id: profile-id }) err-not-found))
    )
    ;; Only creator can deactivate
    (asserts! (is-eq (get creator profile) tx-sender) err-owner-only)
    
    (map-set taste-profiles
      { profile-id: profile-id }
      (merge profile { is-active: false })
    )
    (ok true)
  )
)

;; title: taste-to-token-mapper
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

