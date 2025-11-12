;; Mental Health Crisis Intervention Network Smart Contract
;; A decentralized platform for crisis intervention, counselor management, and anonymous support

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-inactive-counselor (err u105))
(define-constant err-session-closed (err u106))
(define-constant err-invalid-rating (err u107))
(define-constant err-insufficient-funds (err u108))
(define-constant err-invalid-severity (err u109))
(define-constant err-counselor-unavailable (err u110))
(define-constant err-invalid-input (err u111))
(define-constant err-empty-string (err u112))

;; Crisis severity levels
(define-constant severity-low u1)
(define-constant severity-medium u2)
(define-constant severity-high u3)
(define-constant severity-critical u4)

;; Session status
(define-constant status-pending u1)
(define-constant status-active u2)
(define-constant status-completed u3)
(define-constant status-cancelled u4)

;; Data Variables
(define-data-var session-nonce uint u0)
(define-data-var counselor-nonce uint u0)
(define-data-var emergency-hotline (string-utf8 50) u"988")
(define-data-var platform-fee-percentage uint u5)

;; Data Maps

;; Counselor registry
(define-map counselors
    principal
    {
        name: (string-utf8 100),
        specialization: (string-utf8 200),
        license-number: (string-utf8 50),
        active: bool,
        total-sessions: uint,
        rating: uint,
        rating-count: uint,
        hourly-rate: uint,
        availability: bool,
        verified: bool,
        joined-at: uint
    }
)

;; Crisis intervention sessions
(define-map sessions
    uint
    {
        client: principal,
        counselor: principal,
        severity: uint,
        status: uint,
        created-at: uint,
        started-at: (optional uint),
        completed-at: (optional uint),
        session-fee: uint,
        paid: bool,
        anonymous: bool
    }
)

;; Session notes (encrypted hash references)
(define-map session-notes
    uint
    {
        notes-hash: (string-utf8 256),
        recommendations: (string-utf8 500),
        follow-up-required: bool,
        updated-at: uint
    }
)

;; Session ratings
(define-map session-ratings
    uint
    {
        rating: uint,
        feedback: (string-utf8 500),
        rated-at: uint
    }
)

;; Emergency contacts
(define-map emergency-contacts
    principal
    {
        contact-name: (string-utf8 100),
        phone: (string-utf8 20),
        relationship: (string-utf8 50),
        notify-on-crisis: bool
    }
)

;; Client support history
(define-map client-sessions
    principal
    (list 100 uint)
)

;; Counselor sessions
(define-map counselor-sessions
    principal
    (list 200 uint)
)

;; Platform statistics
(define-map platform-stats
    (string-ascii 20)
    uint
)

;; Read-only functions

(define-read-only (get-counselor (counselor principal))
    (map-get? counselors counselor)
)

(define-read-only (get-session (session-id uint))
    (map-get? sessions session-id)
)

(define-read-only (get-session-notes (session-id uint))
    (map-get? session-notes session-id)
)

(define-read-only (get-session-rating (session-id uint))
    (map-get? session-ratings session-id)
)

(define-read-only (get-emergency-contact (client principal))
    (map-get? emergency-contacts client)
)

(define-read-only (get-client-sessions (client principal))
    (default-to (list) (map-get? client-sessions client))
)

(define-read-only (get-counselor-sessions (counselor principal))
    (default-to (list) (map-get? counselor-sessions counselor))
)

(define-read-only (get-emergency-hotline)
    (ok (var-get emergency-hotline))
)

(define-read-only (get-platform-stats (stat-name (string-ascii 20)))
    (default-to u0 (map-get? platform-stats stat-name))
)

(define-read-only (get-current-session-nonce)
    (ok (var-get session-nonce))
)

(define-read-only (is-counselor-available (counselor principal))
    (match (map-get? counselors counselor)
        counselor-data (ok (and (get active counselor-data) 
                               (get availability counselor-data)
                               (get verified counselor-data)))
        (ok false)
    )
)

;; Public functions

;; Register as a counselor
(define-public (register-counselor 
    (name (string-utf8 100))
    (specialization (string-utf8 200))
    (license-number (string-utf8 50))
    (hourly-rate uint))
    (let
        (
            (counselor-exists (is-some (map-get? counselors tx-sender)))
            (validated-name name)
            (validated-specialization specialization)
            (validated-license license-number)
        )
        ;; Validate inputs
        (asserts! (not counselor-exists) err-already-exists)
        (asserts! (and (> (len validated-name) u0) (<= (len validated-name) u100)) err-invalid-input)
        (asserts! (and (> (len validated-specialization) u0) (<= (len validated-specialization) u200)) err-invalid-input)
        (asserts! (and (> (len validated-license) u0) (<= (len validated-license) u50)) err-invalid-input)
        (asserts! (> hourly-rate u0) err-insufficient-funds)
        
        (map-set counselors tx-sender
            {
                name: validated-name,
                specialization: validated-specialization,
                license-number: validated-license,
                active: true,
                total-sessions: u0,
                rating: u0,
                rating-count: u0,
                hourly-rate: hourly-rate,
                availability: true,
                verified: false,
                joined-at: block-height
            }
        )
        
        ;; Update platform stats
        (map-set platform-stats "total-counselors" 
            (+ (get-platform-stats "total-counselors") u1))
        
        (ok true)
    )
)

;; Update counselor profile
(define-public (update-counselor-profile
    (name (string-utf8 100))
    (specialization (string-utf8 200))
    (hourly-rate uint)
    (availability bool))
    (let
        (
            (counselor-data (unwrap! (map-get? counselors tx-sender) err-not-found))
            (validated-name name)
            (validated-specialization specialization)
        )
        ;; Validate inputs
        (asserts! (and (> (len validated-name) u0) (<= (len validated-name) u100)) err-invalid-input)
        (asserts! (and (> (len validated-specialization) u0) (<= (len validated-specialization) u200)) err-invalid-input)
        (asserts! (> hourly-rate u0) err-insufficient-funds)
        
        (map-set counselors tx-sender
            (merge counselor-data {
                name: validated-name,
                specialization: validated-specialization,
                hourly-rate: hourly-rate,
                availability: availability
            })
        )
        (ok true)
    )
)

;; Create a crisis intervention session
(define-public (create-session 
    (counselor principal)
    (severity uint)
    (anonymous bool))
    (let
        (
            (session-id (+ (var-get session-nonce) u1))
            (counselor-data (unwrap! (map-get? counselors counselor) err-not-found))
            (session-fee (get hourly-rate counselor-data))
            (validated-anonymous anonymous)
        )
        ;; Validate inputs
        (asserts! (and (>= severity severity-low) (<= severity severity-critical)) err-invalid-severity)
        (asserts! (get active counselor-data) err-inactive-counselor)
        (asserts! (get availability counselor-data) err-counselor-unavailable)
        (asserts! (get verified counselor-data) err-unauthorized)
        
        ;; Create session
        (map-set sessions session-id
            {
                client: tx-sender,
                counselor: counselor,
                severity: severity,
                status: status-pending,
                created-at: block-height,
                started-at: none,
                completed-at: none,
                session-fee: session-fee,
                paid: false,
                anonymous: validated-anonymous
            }
        )
        
        ;; Update client sessions list
        (map-set client-sessions tx-sender
            (unwrap! (as-max-len? 
                (append (get-client-sessions tx-sender) session-id) u100)
                err-not-found)
        )
        
        ;; Update counselor sessions list
        (map-set counselor-sessions counselor
            (unwrap! (as-max-len? 
                (append (get-counselor-sessions counselor) session-id) u200)
                err-not-found)
        )
        
        ;; Update stats
        (map-set platform-stats "total-sessions" 
            (+ (get-platform-stats "total-sessions") u1))
        
        (if (is-eq severity severity-critical)
            (map-set platform-stats "critical-sessions" 
                (+ (get-platform-stats "critical-sessions") u1))
            true
        )
        
        ;; Increment nonce
        (var-set session-nonce session-id)
        
        (ok session-id)
    )
)

;; Start a session (counselor only)
(define-public (start-session (session-id uint))
    (let
        (
            (session-data (unwrap! (map-get? sessions session-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get counselor session-data)) err-unauthorized)
        (asserts! (is-eq (get status session-data) status-pending) err-invalid-status)
        
        (map-set sessions session-id
            (merge session-data {
                status: status-active,
                started-at: (some block-height)
            })
        )
        
        (ok true)
    )
)

;; Complete a session (counselor only)
(define-public (complete-session 
    (session-id uint)
    (notes-hash (string-utf8 256))
    (recommendations (string-utf8 500))
    (follow-up-required bool))
    (let
        (
            (session-data (unwrap! (map-get? sessions session-id) err-not-found))
            (counselor-data (unwrap! (map-get? counselors tx-sender) err-not-found))
            (validated-notes notes-hash)
            (validated-recommendations recommendations)
            (validated-followup follow-up-required)
        )
        ;; Validate inputs
        (asserts! (and (> (len validated-notes) u0) (<= (len validated-notes) u256)) err-invalid-input)
        (asserts! (<= (len validated-recommendations) u500) err-invalid-input)
        (asserts! (is-eq tx-sender (get counselor session-data)) err-unauthorized)
        (asserts! (is-eq (get status session-data) status-active) err-invalid-status)
        
        ;; Update session status
        (map-set sessions session-id
            (merge session-data {
                status: status-completed,
                completed-at: (some block-height)
            })
        )
        
        ;; Store session notes
        (map-set session-notes session-id
            {
                notes-hash: validated-notes,
                recommendations: validated-recommendations,
                follow-up-required: validated-followup,
                updated-at: block-height
            }
        )
        
        ;; Update counselor stats
        (map-set counselors tx-sender
            (merge counselor-data {
                total-sessions: (+ (get total-sessions counselor-data) u1)
            })
        )
        
        ;; Update platform stats
        (map-set platform-stats "completed-sessions" 
            (+ (get-platform-stats "completed-sessions") u1))
        
        (ok true)
    )
)

;; Rate a session (client only)
(define-public (rate-session 
    (session-id uint)
    (rating uint)
    (feedback (string-utf8 500)))
    (let
        (
            (session-data (unwrap! (map-get? sessions session-id) err-not-found))
            (counselor (get counselor session-data))
            (counselor-data (unwrap! (map-get? counselors counselor) err-not-found))
            (validated-feedback feedback)
        )
        ;; Validate inputs
        (asserts! (<= (len validated-feedback) u500) err-invalid-input)
        (asserts! (is-eq tx-sender (get client session-data)) err-unauthorized)
        (asserts! (is-eq (get status session-data) status-completed) err-invalid-status)
        (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
        
        ;; Store rating
        (map-set session-ratings session-id
            {
                rating: rating,
                feedback: validated-feedback,
                rated-at: block-height
            }
        )
        
        ;; Update counselor rating
        (let
            (
                (current-rating (get rating counselor-data))
                (rating-count (get rating-count counselor-data))
                (new-rating-count (+ rating-count u1))
                (rating-scaled (* rating u20))
                (new-average (/ (+ (* current-rating rating-count) rating-scaled) new-rating-count))
            )
            (map-set counselors counselor
                (merge counselor-data {
                    rating: new-average,
                    rating-count: new-rating-count
                })
            )
        )
        
        (ok true)
    )
)

;; Set emergency contact
(define-public (set-emergency-contact
    (contact-name (string-utf8 100))
    (phone (string-utf8 20))
    (relationship (string-utf8 50))
    (notify-on-crisis bool))
    (let
        (
            (validated-contact contact-name)
            (validated-phone phone)
            (validated-relationship relationship)
            (validated-notify notify-on-crisis)
        )
        ;; Validate inputs
        (asserts! (and (> (len validated-contact) u0) (<= (len validated-contact) u100)) err-invalid-input)
        (asserts! (and (> (len validated-phone) u0) (<= (len validated-phone) u20)) err-invalid-input)
        (asserts! (and (> (len validated-relationship) u0) (<= (len validated-relationship) u50)) err-invalid-input)
        
        (map-set emergency-contacts tx-sender
            {
                contact-name: validated-contact,
                phone: validated-phone,
                relationship: validated-relationship,
                notify-on-crisis: validated-notify
            }
        )
        (ok true)
    )
)

;; Cancel a session
(define-public (cancel-session (session-id uint))
    (let
        (
            (session-data (unwrap! (map-get? sessions session-id) err-not-found))
        )
        (asserts! (or 
            (is-eq tx-sender (get client session-data))
            (is-eq tx-sender (get counselor session-data)))
            err-unauthorized)
        (asserts! (not (is-eq (get status session-data) status-completed)) err-session-closed)
        
        (map-set sessions session-id
            (merge session-data {
                status: status-cancelled
            })
        )
        
        (ok true)
    )
)

;; Admin functions

;; Verify a counselor (admin only)
(define-public (verify-counselor (counselor principal))
    (let
        (
            (counselor-data (unwrap! (map-get? counselors counselor) err-not-found))
            (validated-counselor counselor)
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set counselors validated-counselor
            (merge counselor-data {
                verified: true
            })
        )
        
        (ok true)
    )
)

;; Deactivate a counselor (admin only)
(define-public (deactivate-counselor (counselor principal))
    (let
        (
            (counselor-data (unwrap! (map-get? counselors counselor) err-not-found))
            (validated-counselor counselor)
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set counselors validated-counselor
            (merge counselor-data {
                active: false,
                availability: false
            })
        )
        
        (ok true)
    )
)

;; Update emergency hotline (admin only)
(define-public (update-emergency-hotline (new-hotline (string-utf8 50)))
    (let
        (
            (validated-hotline new-hotline)
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (and (> (len validated-hotline) u0) (<= (len validated-hotline) u50)) err-invalid-input)
        (var-set emergency-hotline validated-hotline)
        (ok true)
    )
)

;; Update platform fee (admin only)
(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u20) err-invalid-status)
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

;; Initialize platform stats (one-time)
(define-public (initialize-stats)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set platform-stats "total-counselors" u0)
        (map-set platform-stats "total-sessions" u0)
        (map-set platform-stats "completed-sessions" u0)
        (map-set platform-stats "critical-sessions" u0)
        (ok true)
    )
)