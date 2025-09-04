;; QuLexicon Vault Protocol
;; Manages immutable knowledge artifacts within decentralized repository ecosystem
;; Implements cryptographic cataloging for intellectual property preservation

;; System Authority Configuration
(define-constant PROTOCOL_OVERSEER tx-sender)

;; Error Response Taxonomy
(define-constant ERR_PRIVILEGE_BREACH (err u305))
(define-constant ERR_MALFORMED_IDENTIFIER (err u303))
(define-constant ERR_INVALID_PAYLOAD_DIMENSION (err u304))
(define-constant ERR_FORBIDDEN_OPERATION (err u300))
(define-constant ERR_ARTIFACT_ABSENT (err u301))
(define-constant ERR_REDUNDANT_SUBMISSION (err u302))

;; Sequential Identifier Management
(define-data-var global-artifact-counter uint u0)

;; Core Data Architecture
(define-map intellectual-artifacts
  { artifact-uid: uint }
  {
    artifact-designation: (string-ascii 80),
    originator-address: principal,
    payload-magnitude: uint,
    genesis-block-height: uint,
    conceptual-summary: (string-ascii 256),
    taxonomic-labels: (list 8 (string-ascii 40))
  }
)

;; Permission Matrix Storage
(define-map authorization-ledger
  { artifact-uid: uint, accessor-principal: principal }
  { viewing-privilege: bool }
)

;; Utility Function Library

;; Verifies artifact existence in registry
(define-private (validate-artifact-presence (artifact-uid uint))
  (is-some (map-get? intellectual-artifacts { artifact-uid: artifact-uid }))
)

;; Individual label validation routine
(define-private (verify-label-integrity (taxonomic-tag (string-ascii 40)))
  (and 
    (> (len taxonomic-tag) u0)
    (< (len taxonomic-tag) u41)
  )
)

;; Comprehensive label collection validation
(define-private (validate-label-collection (taxonomic-labels (list 8 (string-ascii 40))))
  (and
    (> (len taxonomic-labels) u0)
    (<= (len taxonomic-labels) u8)
    (is-eq (len (filter verify-label-integrity taxonomic-labels)) (len taxonomic-labels))
  )
)

;; Ownership verification mechanism
(define-private (confirm-artifact-ownership (artifact-uid uint) (originator-address principal))
  (match (map-get? intellectual-artifacts { artifact-uid: artifact-uid })
    artifact-metadata (is-eq (get originator-address artifact-metadata) originator-address)
    false
  )
)

;; Payload size extraction utility
(define-private (extract-payload-dimensions (artifact-uid uint))
  (default-to u0 
    (get payload-magnitude 
      (map-get? intellectual-artifacts { artifact-uid: artifact-uid })
    )
  )
)

;; Primary Artifact Registration Protocol
(define-public (inscribe-intellectual-artifact 
    (designation (string-ascii 80)) 
    (magnitude uint) 
    (summary (string-ascii 256)) 
    (labels (list 8 (string-ascii 40))))
  (let
    (
      (artifact-uid (+ (var-get global-artifact-counter) u1))
    )
    ;; Parameter integrity validation sequence
    (asserts! (> (len designation) u0) ERR_MALFORMED_IDENTIFIER)
    (asserts! (< (len designation) u81) ERR_MALFORMED_IDENTIFIER)
    (asserts! (> magnitude u0) ERR_INVALID_PAYLOAD_DIMENSION)
    (asserts! (< magnitude u2000000000) ERR_INVALID_PAYLOAD_DIMENSION)
    (asserts! (> (len summary) u0) ERR_MALFORMED_IDENTIFIER)
    (asserts! (< (len summary) u257) ERR_MALFORMED_IDENTIFIER)
    (asserts! (validate-label-collection labels) ERR_MALFORMED_IDENTIFIER)

    ;; Artifact metadata inscription process
    (map-insert intellectual-artifacts
      { artifact-uid: artifact-uid }
      {
        artifact-designation: designation,
        originator-address: tx-sender,
        payload-magnitude: magnitude,
        genesis-block-height: block-height,
        conceptual-summary: summary,
        taxonomic-labels: labels
      }
    )

    ;; Initialize creator access privileges
    (map-insert authorization-ledger
      { artifact-uid: artifact-uid, accessor-principal: tx-sender }
      { viewing-privilege: true }
    )

    ;; Increment global counter mechanism
    (var-set global-artifact-counter artifact-uid)
    (ok artifact-uid)
  )
)

;; Submission Integrity Verification Suite
(define-public (validate-submission-parameters 
    (designation (string-ascii 80)) 
    (magnitude uint) 
    (summary (string-ascii 256)) 
    (labels (list 8 (string-ascii 40))))
  (begin
    ;; Designation parameter validation
    (asserts! (> (len designation) u0) ERR_MALFORMED_IDENTIFIER)
    (asserts! (< (len designation) u81) ERR_MALFORMED_IDENTIFIER)

    ;; Magnitude boundary verification
    (asserts! (> magnitude u0) ERR_INVALID_PAYLOAD_DIMENSION)
    (asserts! (< magnitude u2000000000) ERR_INVALID_PAYLOAD_DIMENSION)

    ;; Summary length constraint validation
    (asserts! (> (len summary) u0) ERR_MALFORMED_IDENTIFIER)
    (asserts! (< (len summary) u257) ERR_MALFORMED_IDENTIFIER)

    ;; Taxonomic label format verification
    (asserts! (validate-label-collection labels) ERR_MALFORMED_IDENTIFIER)

    ;; Validation sequence completed successfully
    (ok true)
  )
)

;; Alternative Cataloging Implementation
(define-public (commit-knowledge-artifact 
    (designation (string-ascii 80)) 
    (magnitude uint) 
    (summary (string-ascii 256)) 
    (labels (list 8 (string-ascii 40))))
  (let
    (
      (artifact-uid (+ (var-get global-artifact-counter) u1))
    )
    ;; Comprehensive input validation protocol
    (asserts! (> (len designation) u0) ERR_MALFORMED_IDENTIFIER)
    (asserts! (< (len designation) u81) ERR_MALFORMED_IDENTIFIER)
    (asserts! (> magnitude u0) ERR_INVALID_PAYLOAD_DIMENSION)
    (asserts! (< magnitude u2000000000) ERR_INVALID_PAYLOAD_DIMENSION)
    (asserts! (> (len summary) u0) ERR_MALFORMED_IDENTIFIER)
    (asserts! (< (len summary) u257) ERR_MALFORMED_IDENTIFIER)
    (asserts! (validate-label-collection labels) ERR_MALFORMED_IDENTIFIER)

    ;; Persistent storage commitment operation
    (map-insert intellectual-artifacts
      { artifact-uid: artifact-uid }
      {
        artifact-designation: designation,
        originator-address: tx-sender,
        payload-magnitude: magnitude,
        genesis-block-height: block-height,
        conceptual-summary: summary,
        taxonomic-labels: labels
      }
    )

    ;; Authorization privilege establishment
    (map-insert authorization-ledger
      { artifact-uid: artifact-uid, accessor-principal: tx-sender }
      { viewing-privilege: true }
    )

    ;; Counter increment operation
    (var-set global-artifact-counter artifact-uid)
    (ok artifact-uid)
  )
)

;; Metadata Modification Protocol
(define-public (modify-artifact-metadata 
    (artifact-uid uint) 
    (updated-designation (string-ascii 80)) 
    (updated-magnitude uint) 
    (updated-summary (string-ascii 256)) 
    (updated-labels (list 8 (string-ascii 40))))
  (let
    (
      (artifact-metadata (unwrap! (map-get? intellectual-artifacts { artifact-uid: artifact-uid }) ERR_ARTIFACT_ABSENT))
    )
    ;; Registry presence verification
    (asserts! (validate-artifact-presence artifact-uid) ERR_ARTIFACT_ABSENT)
    ;; Ownership authorization check
    (asserts! (is-eq (get originator-address artifact-metadata) tx-sender) ERR_PRIVILEGE_BREACH)

    ;; Updated parameter validation sequence
    (asserts! (> (len updated-designation) u0) ERR_MALFORMED_IDENTIFIER)
    (asserts! (< (len updated-designation) u81) ERR_MALFORMED_IDENTIFIER)
    (asserts! (> updated-magnitude u0) ERR_INVALID_PAYLOAD_DIMENSION)
    (asserts! (< updated-magnitude u2000000000) ERR_INVALID_PAYLOAD_DIMENSION)
    (asserts! (> (len updated-summary) u0) ERR_MALFORMED_IDENTIFIER)
    (asserts! (< (len updated-summary) u257) ERR_MALFORMED_IDENTIFIER)
    (asserts! (validate-label-collection updated-labels) ERR_MALFORMED_IDENTIFIER)

    ;; Metadata update execution while preserving immutable attributes
    (map-set intellectual-artifacts
      { artifact-uid: artifact-uid }
      (merge artifact-metadata { 
        artifact-designation: updated-designation, 
        payload-magnitude: updated-magnitude, 
        conceptual-summary: updated-summary, 
        taxonomic-labels: updated-labels 
      })
    )
    (ok true)
  )
)

;; Artifact Elimination Protocol
(define-public (expunge-intellectual-artifact (artifact-uid uint))
  (let
    (
      (artifact-metadata (unwrap! (map-get? intellectual-artifacts { artifact-uid: artifact-uid }) ERR_ARTIFACT_ABSENT))
    )
    ;; Existence validation check
    (asserts! (validate-artifact-presence artifact-uid) ERR_ARTIFACT_ABSENT)
    ;; Authority verification process
    (asserts! (is-eq (get originator-address artifact-metadata) tx-sender) ERR_PRIVILEGE_BREACH)

    ;; Registry removal operation
    (map-delete intellectual-artifacts { artifact-uid: artifact-uid })
    (ok true)
  )
)

;; Interface Generation Utilities

;; Comprehensive display structure creation
(define-public (generate-artifact-presentation (artifact-uid uint))
  (let
    (
      (artifact-metadata (unwrap! (map-get? intellectual-artifacts { artifact-uid: artifact-uid }) ERR_ARTIFACT_ABSENT))
    )
    ;; Interface object construction
    (ok {
      interface-header: "Quantum Lexicon Vault Entry",
      artifact-designation: (get artifact-designation artifact-metadata),
      originator-address: (get originator-address artifact-metadata),
      conceptual-summary: (get conceptual-summary artifact-metadata),
      taxonomic-labels: (get taxonomic-labels artifact-metadata)
    })
  )
)

;; Detailed metadata view generation
(define-public (construct-artifact-overview (artifact-uid uint))
  (let
    (
      (artifact-metadata (unwrap! (map-get? intellectual-artifacts { artifact-uid: artifact-uid }) ERR_ARTIFACT_ABSENT))
    )
    ;; Complete metadata structure assembly
    (ok {
      designation: (get artifact-designation artifact-metadata),
      originator: (get originator-address artifact-metadata),
      magnitude: (get payload-magnitude artifact-metadata),
      summary: (get conceptual-summary artifact-metadata),
      labels: (get taxonomic-labels artifact-metadata)
    })
  )
)

;; Optimized Data Retrieval Functions

;; Essential information extraction
(define-public (fetch-artifact-essentials (artifact-uid uint))
  (let
    (
      (artifact-metadata (unwrap! (map-get? intellectual-artifacts { artifact-uid: artifact-uid }) ERR_ARTIFACT_ABSENT))
    )
    ;; Core information delivery
    (ok {
      artifact-designation: (get artifact-designation artifact-metadata),
      originator-address: (get originator-address artifact-metadata),
      payload-magnitude: (get payload-magnitude artifact-metadata)
    })
  )
)

;; Minimized identification data retrieval
(define-public (obtain-artifact-identity (artifact-uid uint))
  (let
    (
      (artifact-metadata (unwrap! (map-get? intellectual-artifacts { artifact-uid: artifact-uid }) ERR_ARTIFACT_ABSENT))
    )
    ;; Streamlined identification response
    (ok {
      artifact-designation: (get artifact-designation artifact-metadata),
      originator-address: (get originator-address artifact-metadata)
    })
  )
)

;; Targeted summary extraction function
(define-public (extract-conceptual-summary (artifact-uid uint))
  (let
    (
      (artifact-metadata (unwrap! (map-get? intellectual-artifacts { artifact-uid: artifact-uid }) ERR_ARTIFACT_ABSENT))
    )
    (ok (get conceptual-summary artifact-metadata))
  )
)

