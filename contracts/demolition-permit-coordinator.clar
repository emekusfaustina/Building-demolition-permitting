;; Building Demolition Permitting System
;; Manages demolition permits, asbestos surveys, neighbor notifications, inspections, and debris disposal

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-PERMIT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STATUS (err u102))
(define-constant ERR-SURVEY-NOT-FOUND (err u103))
(define-constant ERR-NOTIFICATION-NOT-FOUND (err u104))
(define-constant ERR-INSPECTION-NOT-FOUND (err u105))
(define-constant ERR-DISPOSAL-NOT-FOUND (err u106))
(define-constant ERR-SURVEY-EXISTS (err u107))
(define-constant ERR-INVALID-DATA (err u108))

;; Data Variables
(define-data-var permit-nonce uint u0)
(define-data-var survey-nonce uint u0)
(define-data-var notification-nonce uint u0)
(define-data-var inspection-nonce uint u0)
(define-data-var disposal-nonce uint u0)

;; Data Maps

;; Demolition Permits
(define-map permits
  uint
  {
    owner: principal,
    property-address: (string-ascii 256),
    property-size: uint,
    status: (string-ascii 20),
    application-date: uint,
    approval-date: (optional uint),
    estimated-completion: uint,
    coordinator: (optional principal)
  }
)

;; Asbestos Surveys
(define-map asbestos-surveys
  uint
  {
    permit-id: uint,
    survey-result: (string-ascii 20),
    survey-date: uint,
    inspector-name: (string-ascii 100),
    certification-number: (string-ascii 50),
    asbestos-detected: bool
  }
)

;; Neighbor Notifications
(define-map neighbor-notifications
  uint
  {
    permit-id: uint,
    neighbor-name: (string-ascii 100),
    neighbor-address: (string-ascii 256),
    notification-date: uint,
    acknowledged: bool,
    distance-meters: uint
  }
)

;; Inspections
(define-map inspections
  uint
  {
    permit-id: uint,
    inspection-type: (string-ascii 20),
    inspector-name: (string-ascii 100),
    inspection-date: uint,
    passed: bool,
    findings: (string-ascii 500)
  }
)

;; Debris Disposal Records
(define-map debris-disposal
  uint
  {
    permit-id: uint,
    disposal-quantity: uint,
    disposal-unit: (string-ascii 20),
    disposal-facility: (string-ascii 200),
    disposal-date: uint,
    verified: bool
  }
)

;; Authorization Map
(define-map authorized-coordinators principal bool)

;; Initialize contract owner as authorized coordinator
(map-set authorized-coordinators CONTRACT-OWNER true)

;; Private Functions

(define-private (is-coordinator (user principal))
  (default-to false (map-get? authorized-coordinators user))
)

;; Public Functions

;; Submit Demolition Permit Application
(define-public (submit-permit-application
  (property-address (string-ascii 256))
  (property-size uint)
  (estimated-completion uint)
  )
  (let
    (
      (permit-id (+ (var-get permit-nonce) u1))
    )
    (asserts! (> property-size u0) ERR-INVALID-DATA)
    (asserts! (> (len property-address) u0) ERR-INVALID-DATA)
    
    (map-set permits permit-id {
      owner: tx-sender,
      property-address: property-address,
      property-size: property-size,
      status: "pending",
      application-date: block-height,
      approval-date: none,
      estimated-completion: estimated-completion,
      coordinator: none
    })
    
    (var-set permit-nonce permit-id)
    (ok permit-id)
  )
)

;; Submit Asbestos Survey
(define-public (submit-asbestos-survey
  (permit-id uint)
  (survey-result (string-ascii 20))
  (inspector-name (string-ascii 100))
  (certification-number (string-ascii 50))
  (asbestos-detected bool)
  )
  (let
    (
      (permit (unwrap! (map-get? permits permit-id) ERR-PERMIT-NOT-FOUND))
      (survey-id (+ (var-get survey-nonce) u1))
    )
    (asserts! (is-eq (get owner permit) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (> (len inspector-name) u0) ERR-INVALID-DATA)
    
    (map-set asbestos-surveys survey-id {
      permit-id: permit-id,
      survey-result: survey-result,
      survey-date: block-height,
      inspector-name: inspector-name,
      certification-number: certification-number,
      asbestos-detected: asbestos-detected
    })
    
    (var-set survey-nonce survey-id)
    (ok survey-id)
  )
)

;; Approve Permit (Coordinator Only)
(define-public (approve-permit (permit-id uint))
  (let
    (
      (permit (unwrap! (map-get? permits permit-id) ERR-PERMIT-NOT-FOUND))
    )
    (asserts! (is-coordinator tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status permit) "pending") ERR-INVALID-STATUS)
    
    (map-set permits permit-id
      (merge permit {
        status: "approved",
        approval-date: (some block-height),
        coordinator: (some tx-sender)
      })
    )
    (ok true)
  )
)

;; Reject Permit (Coordinator Only)
(define-public (reject-permit (permit-id uint))
  (let
    (
      (permit (unwrap! (map-get? permits permit-id) ERR-PERMIT-NOT-FOUND))
    )
    (asserts! (is-coordinator tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status permit) "pending") ERR-INVALID-STATUS)
    
    (map-set permits permit-id
      (merge permit {
        status: "rejected",
        coordinator: (some tx-sender)
      })
    )
    (ok true)
  )
)

;; Add Neighbor Notification
(define-public (add-neighbor-notification
  (permit-id uint)
  (neighbor-name (string-ascii 100))
  (neighbor-address (string-ascii 256))
  (distance-meters uint)
  )
  (let
    (
      (permit (unwrap! (map-get? permits permit-id) ERR-PERMIT-NOT-FOUND))
      (notification-id (+ (var-get notification-nonce) u1))
    )
    (asserts! (is-coordinator tx-sender) ERR-UNAUTHORIZED)
    (asserts! (> (len neighbor-name) u0) ERR-INVALID-DATA)
    
    (map-set neighbor-notifications notification-id {
      permit-id: permit-id,
      neighbor-name: neighbor-name,
      neighbor-address: neighbor-address,
      notification-date: block-height,
      acknowledged: false,
      distance-meters: distance-meters
    })
    
    (var-set notification-nonce notification-id)
    (ok notification-id)
  )
)

;; Acknowledge Notification
(define-public (acknowledge-notification (notification-id uint))
  (let
    (
      (notification (unwrap! (map-get? neighbor-notifications notification-id) ERR-NOTIFICATION-NOT-FOUND))
    )
    (map-set neighbor-notifications notification-id
      (merge notification { acknowledged: true })
    )
    (ok true)
  )
)

;; Record Inspection
(define-public (record-inspection
  (permit-id uint)
  (inspection-type (string-ascii 20))
  (inspector-name (string-ascii 100))
  (passed bool)
  (findings (string-ascii 500))
  )
  (let
    (
      (permit (unwrap! (map-get? permits permit-id) ERR-PERMIT-NOT-FOUND))
      (inspection-id (+ (var-get inspection-nonce) u1))
    )
    (asserts! (is-coordinator tx-sender) ERR-UNAUTHORIZED)
    (asserts! (> (len inspector-name) u0) ERR-INVALID-DATA)
    
    (map-set inspections inspection-id {
      permit-id: permit-id,
      inspection-type: inspection-type,
      inspector-name: inspector-name,
      inspection-date: block-height,
      passed: passed,
      findings: findings
    })
    
    (var-set inspection-nonce inspection-id)
    (ok inspection-id)
  )
)

;; Record Debris Disposal
(define-public (record-debris-disposal
  (permit-id uint)
  (disposal-quantity uint)
  (disposal-unit (string-ascii 20))
  (disposal-facility (string-ascii 200))
  )
  (let
    (
      (permit (unwrap! (map-get? permits permit-id) ERR-PERMIT-NOT-FOUND))
      (disposal-id (+ (var-get disposal-nonce) u1))
    )
    (asserts! (is-eq (get owner permit) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (> disposal-quantity u0) ERR-INVALID-DATA)
    
    (map-set debris-disposal disposal-id {
      permit-id: permit-id,
      disposal-quantity: disposal-quantity,
      disposal-unit: disposal-unit,
      disposal-facility: disposal-facility,
      disposal-date: block-height,
      verified: false
    })
    
    (var-set disposal-nonce disposal-id)
    (ok disposal-id)
  )
)

;; Verify Debris Disposal (Coordinator Only)
(define-public (verify-debris-disposal (disposal-id uint))
  (let
    (
      (disposal (unwrap! (map-get? debris-disposal disposal-id) ERR-DISPOSAL-NOT-FOUND))
    )
    (asserts! (is-coordinator tx-sender) ERR-UNAUTHORIZED)
    
    (map-set debris-disposal disposal-id
      (merge disposal { verified: true })
    )
    (ok true)
  )
)

;; Complete Permit
(define-public (complete-permit (permit-id uint))
  (let
    (
      (permit (unwrap! (map-get? permits permit-id) ERR-PERMIT-NOT-FOUND))
    )
    (asserts! (is-coordinator tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status permit) "approved") ERR-INVALID-STATUS)
    
    (map-set permits permit-id
      (merge permit { status: "completed" })
    )
    (ok true)
  )
)

;; Add Authorized Coordinator (Owner Only)
(define-public (add-coordinator (coordinator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (map-set authorized-coordinators coordinator true)
    (ok true)
  )
)

;; Remove Authorized Coordinator (Owner Only)
(define-public (remove-coordinator (coordinator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (map-set authorized-coordinators coordinator false)
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-permit (permit-id uint))
  (map-get? permits permit-id)
)

(define-read-only (get-asbestos-survey (survey-id uint))
  (map-get? asbestos-surveys survey-id)
)

(define-read-only (get-neighbor-notification (notification-id uint))
  (map-get? neighbor-notifications notification-id)
)

(define-read-only (get-inspection (inspection-id uint))
  (map-get? inspections inspection-id)
)

(define-read-only (get-debris-disposal (disposal-id uint))
  (map-get? debris-disposal disposal-id)
)

(define-read-only (is-authorized-coordinator (user principal))
  (is-coordinator user)
)

(define-read-only (get-permit-count)
  (var-get permit-nonce)
)

(define-read-only (get-survey-count)
  (var-get survey-nonce)
)

(define-read-only (get-notification-count)
  (var-get notification-nonce)
)

(define-read-only (get-inspection-count)
  (var-get inspection-nonce)
)

(define-read-only (get-disposal-count)
  (var-get disposal-nonce)
)


;; title: demolition-permit-coordinator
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

