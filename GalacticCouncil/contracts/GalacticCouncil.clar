;; Galactic Council Smart Contract
;; A multi-signature system for interplanetary governance requiring council consensus

;; Constants
(define-constant supreme-commander tx-sender)
(define-constant err-commander-only (err u100))
(define-constant err-not-council-member (err u101))
(define-constant err-invalid-consensus (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-invalid-resolution (err u104))
(define-constant err-insufficient-votes (err u105))
(define-constant err-resolution-expired (err u106))
(define-constant err-resolution-enacted (err u107))
(define-constant err-member-exists (err u108))
(define-constant err-member-not-found (err u109))

;; Data Variables
(define-data-var consensus-requirement uint u3)
(define-data-var resolution-counter uint u0)
(define-data-var resolution-lifespan-cycles uint u1440) ;; ~24 hours at 1 minute blocks

;; Data Maps
(define-map council-members principal bool)
(define-map member-participation principal uint)
(define-map resolutions
    uint
    {
        sponsor: principal,
        directive: (string-ascii 50),
        recipient: (optional principal),
        resource-allocation: (optional uint),
        initiated-at: uint,
        enacted: bool,
        vote-tally: uint
    }
)
(define-map member-votes { resolution-id: uint, council-member: principal } bool)

;; Read-only functions
(define-read-only (get-consensus-requirement)
    (var-get consensus-requirement)
)

(define-read-only (is-council-member (member principal))
    (default-to false (map-get? council-members member))
)

(define-read-only (get-member-participation (member principal))
    (default-to u0 (map-get? member-participation member))
)

(define-read-only (get-resolution (resolution-id uint))
    (map-get? resolutions resolution-id)
)

(define-read-only (has-voted (resolution-id uint) (council-member principal))
    (default-to false (map-get? member-votes { resolution-id: resolution-id, council-member: council-member }))
)

(define-read-only (get-active-resolutions)
    (var-get resolution-counter)
)

(define-read-only (is-resolution-expired (resolution-id uint))
    (match (get-resolution resolution-id)
        resolution-data
        (> stacks-block-height (+ (get initiated-at resolution-data) (var-get resolution-lifespan-cycles)))
        true
    )
)

;; Private functions
(define-private (increment-resolution-counter)
    (let ((current-count (var-get resolution-counter)))
        (var-set resolution-counter (+ current-count u1))
        (+ current-count u1)
    )
)

;; Public functions

;; Add new council member
(define-public (appoint-council-member (new-member principal))
    (begin
        (asserts! (is-eq tx-sender supreme-commander) err-commander-only)
        (asserts! (not (is-council-member new-member)) err-member-exists)
        (map-set council-members new-member true)
        (map-set member-participation new-member u0)
        (ok true)
    )
)

;; Remove council member
(define-public (dismiss-council-member (member-to-remove principal))
    (begin
        (asserts! (is-eq tx-sender supreme-commander) err-commander-only)
        (asserts! (is-council-member member-to-remove) err-member-not-found)
        (map-delete council-members member-to-remove)
        (map-delete member-participation member-to-remove)
        (ok true)
    )
)

;; Set consensus requirement
(define-public (set-consensus-requirement (new-requirement uint))
    (begin
        (asserts! (is-eq tx-sender supreme-commander) err-commander-only)
        (asserts! (> new-requirement u0) err-invalid-consensus)
        (var-set consensus-requirement new-requirement)
        (ok true)
    )
)

;; Create new resolution
(define-public (sponsor-resolution (directive (string-ascii 50)) (recipient (optional principal)) (resource-allocation (optional uint)))
    (let ((resolution-id (increment-resolution-counter)))
        (asserts! (is-council-member tx-sender) err-not-council-member)
        (map-set resolutions resolution-id {
            sponsor: tx-sender,
            directive: directive,
            recipient: recipient,
            resource-allocation: resource-allocation,
            initiated-at: stacks-block-height,
            enacted: false,
            vote-tally: u1
        })
        (map-set member-votes { resolution-id: resolution-id, council-member: tx-sender } true)
        (map-set member-participation tx-sender (+ (get-member-participation tx-sender) u1))
        (ok resolution-id)
    )
)

;; Vote on resolution
(define-public (cast-vote (resolution-id uint))
    (let (
        (resolution-data (unwrap! (get-resolution resolution-id) err-invalid-resolution))
        (current-votes (get vote-tally resolution-data))
    )
        (asserts! (is-council-member tx-sender) err-not-council-member)
        (asserts! (not (get enacted resolution-data)) err-resolution-enacted)
        (asserts! (not (is-resolution-expired resolution-id)) err-resolution-expired)
        (asserts! (not (has-voted resolution-id tx-sender)) err-already-voted)
        
        (map-set member-votes { resolution-id: resolution-id, council-member: tx-sender } true)
        (map-set resolutions resolution-id (merge resolution-data { vote-tally: (+ current-votes u1) }))
        (map-set member-participation tx-sender (+ (get-member-participation tx-sender) u1))
        (ok true)
    )
)

;; Enact resolution if consensus is reached
(define-public (enact-resolution (resolution-id uint))
    (let (
        (resolution-data (unwrap! (get-resolution resolution-id) err-invalid-resolution))
        (vote-count (get vote-tally resolution-data))
        (requirement (var-get consensus-requirement))
    )
        (asserts! (is-council-member tx-sender) err-not-council-member)
        (asserts! (not (get enacted resolution-data)) err-resolution-enacted)
        (asserts! (not (is-resolution-expired resolution-id)) err-resolution-expired)
        (asserts! (>= vote-count requirement) err-insufficient-votes)
        
        (map-set resolutions resolution-id (merge resolution-data { enacted: true }))
        (ok true)
    )
)

;; Execute resource transfer if resolution approved
(define-public (execute-resource-transfer (resolution-id uint))
    (let (
        (resolution-data (unwrap! (get-resolution resolution-id) err-invalid-resolution))
        (vote-count (get vote-tally resolution-data))
        (requirement (var-get consensus-requirement))
        (transfer-recipient (unwrap! (get recipient resolution-data) err-invalid-resolution))
        (transfer-resources (unwrap! (get resource-allocation resolution-data) err-invalid-resolution))
    )
        (asserts! (is-council-member tx-sender) err-not-council-member)
        (asserts! (not (get enacted resolution-data)) err-resolution-enacted)
        (asserts! (not (is-resolution-expired resolution-id)) err-resolution-expired)
        (asserts! (>= vote-count requirement) err-insufficient-votes)
        (asserts! (is-eq (get directive resolution-data) "transfer") err-invalid-resolution)
        
        (try! (stx-transfer? transfer-resources (as-contract tx-sender) transfer-recipient))
        (map-set resolutions resolution-id (merge resolution-data { enacted: true }))
        (ok true)
    )
)

;; Emergency lockdown
(define-public (initiate-lockdown)
    (begin
        (asserts! (is-eq tx-sender supreme-commander) err-commander-only)
        (ok true)
    )
)