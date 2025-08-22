;; Regulatory Compliance Contract
;; Manages regulatory submissions, compliance tracking, audit preparation, and post-market surveillance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-STUDY-NOT-FOUND (err u501))
(define-constant ERR-SUBMISSION-NOT-FOUND (err u502))
(define-constant ERR-INVALID-INPUT (err u503))
(define-constant ERR-INVALID-STATUS (err u504))
(define-constant ERR-DEADLINE-PASSED (err u505))
(define-constant ERR-AUDIT-NOT-FOUND (err u506))
(define-constant ERR-COMPLIANCE-VIOLATION (err u507))
(define-constant ERR-INVALID-AUTHORITY (err u508))

;; Regulatory Authority Constants
(define-constant AUTHORITY-FDA u1)
(define-constant AUTHORITY-EMA u2)
(define-constant AUTHORITY-PMDA u3)
(define-constant AUTHORITY-HEALTH-CANADA u4)
(define-constant AUTHORITY-TGA u5)
(define-constant AUTHORITY-OTHER u6)

;; Submission Type Constants
(define-constant SUBMISSION-IND u1)
(define-constant SUBMISSION-NDA u2)
(define-constant SUBMISSION-BLA u3)
(define-constant SUBMISSION-AMENDMENT u4)
(define-constant SUBMISSION-SAFETY-REPORT u5)
(define-constant SUBMISSION-ANNUAL-REPORT u6)
(define-constant SUBMISSION-FINAL-REPORT u7)

;; Compliance Status Constants
(define-constant COMPLIANCE-COMPLIANT u1)
(define-constant COMPLIANCE-MINOR-DEVIATION u2)
(define-constant COMPLIANCE-MAJOR-DEVIATION u3)
(define-constant COMPLIANCE-CRITICAL-DEVIATION u4)
(define-constant COMPLIANCE-NON-COMPLIANT u5)

;; Audit Type Constants
(define-constant AUDIT-INTERNAL u1)
(define-constant AUDIT-SPONSOR u2)
(define-constant AUDIT-REGULATORY u3)
(define-constant AUDIT-THIRD-PARTY u4)

;; Data Variables
(define-data-var next-submission-id uint u1)
(define-data-var next-audit-id uint u1)
(define-data-var next-deviation-id uint u1)
(define-data-var next-surveillance-id uint u1)

;; Data Maps
(define-map regulatory-submissions
  { submission-id: uint }
  {
    study-id: uint,
    authority: uint,
    submission-type: uint,
    submission-number: (string-ascii 50),
    submission-date: uint,
    due-date: uint,
    status: (string-ascii 30),
    documents: (list 50 (string-ascii 100)),
    response-received: bool,
    response-date: (optional uint),
    approval-status: (optional (string-ascii 50)),
    submitted-by: principal,
    created-at: uint
  }
)

(define-map compliance-checks
  { study-id: uint, check-date: uint }
  {
    gcp-compliance: uint,
    data-integrity: uint,
    safety-reporting: uint,
    documentation: uint,
    training-records: uint,
    overall-status: uint,
    findings: (list 20 (string-ascii 200)),
    corrective-actions: (list 20 (string-ascii 200)),
    checked-by: principal,
    next-check-due: uint
  }
)

(define-map audit-records
  { audit-id: uint }
  {
    study-id: uint,
    audit-type: uint,
    auditor-organization: (string-ascii 100),
    audit-start-date: uint,
    audit-end-date: (optional uint),
    scope: (string-ascii 500),
    findings-count: uint,
    critical-findings: uint,
    major-findings: uint,
    minor-findings: uint,
    audit-report-hash: (optional (buff 32)),
    corrective-action-plan: (optional (string-ascii 1000)),
    follow-up-required: bool,
    follow-up-date: (optional uint)
  }
)

(define-map protocol-deviations
  { deviation-id: uint }
  {
    study-id: uint,
    patient-id: (optional uint),
    site-id: uint,
    deviation-type: (string-ascii 100),
    description: (string-ascii 500),
    severity: uint,
    occurrence-date: uint,
    detected-date: uint,
    root-cause: (string-ascii 300),
    corrective-action: (string-ascii 300),
    preventive-action: (string-ascii 300),
    reported-by: principal,
    reviewed-by: (optional principal),
    review-date: (optional uint),
    regulatory-reportable: bool
  }
)

(define-map post-market-surveillance
  { surveillance-id: uint }
  {
    study-id: uint,
    product-name: (string-ascii 100),
    surveillance-type: (string-ascii 50),
    start-date: uint,
    end-date: (optional uint),
    patient-population: (string-ascii 200),
    safety-endpoints: (list 10 (string-ascii 100)),
    efficacy-endpoints: (list 10 (string-ascii 100)),
    data-sources: (list 10 (string-ascii 100)),
    reporting-frequency: (string-ascii 30),
    next-report-due: uint,
    status: (string-ascii 20),
    created-by: principal
  }
)

(define-map regulatory-communications
  { study-id: uint, authority: uint, communication-id: uint }
  {
    communication-type: (string-ascii 50),
    communication-date: uint,
    subject: (string-ascii 200),
    summary: (string-ascii 1000),
    action-items: (list 10 (string-ascii 200)),
    response-required: bool,
    response-deadline: (optional uint),
    response-submitted: bool,
    response-date: (optional uint),
    created-by: principal
  }
)

(define-map document-versions
  { document-name: (string-ascii 100), version: uint }
  {
    study-id: uint,
    document-type: (string-ascii 50),
    version-date: uint,
    author: principal,
    reviewer: (optional principal),
    approver: (optional principal),
    approval-date: (optional uint),
    document-hash: (buff 32),
    regulatory-submitted: bool,
    submission-date: (optional uint)
  }
)

;; Private Functions
(define-private (is-regulatory-affairs (study-id uint))
  ;; In a real implementation, this would check against the study-management contract
  (> study-id u0)
)

(define-private (is-authorized-auditor (study-id uint))
  ;; In a real implementation, this would check user roles
  (> study-id u0)
)

(define-private (is-valid-authority (authority uint))
  (and (>= authority AUTHORITY-FDA) (<= authority AUTHORITY-OTHER))
)

(define-private (is-valid-submission-type (submission-type uint))
  (and (>= submission-type SUBMISSION-IND) (<= submission-type SUBMISSION-FINAL-REPORT))
)

(define-private (is-valid-compliance-status (status uint))
  (and (>= status COMPLIANCE-COMPLIANT) (<= status COMPLIANCE-NON-COMPLIANT))
)

(define-private (calculate-overall-compliance
  (gcp uint)
  (data-integrity uint)
  (safety uint)
  (documentation uint)
  (training uint)
)
  (let ((average (/ (+ gcp data-integrity safety documentation training) u5)))
    (if (>= average COMPLIANCE-CRITICAL-DEVIATION)
      COMPLIANCE-NON-COMPLIANT
      average
    )
  )
)

(define-private (requires-regulatory-reporting (severity uint))
  (>= severity COMPLIANCE-MAJOR-DEVIATION)
)

;; Public Functions

;; Submit regulatory filing
(define-public (submit-regulatory-filing
  (study-id uint)
  (authority uint)
  (submission-type uint)
  (submission-number (string-ascii 50))
  (due-date uint)
  (documents (list 50 (string-ascii 100)))
)
  (let ((submission-id (var-get next-submission-id)))
    (asserts! (is-regulatory-affairs study-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-authority authority) ERR-INVALID-AUTHORITY)
    (asserts! (is-valid-submission-type submission-type) ERR-INVALID-INPUT)
    (asserts! (> (len submission-number) u0) ERR-INVALID-INPUT)
    (asserts! (> due-date block-height) ERR-DEADLINE-PASSED)

    (map-set regulatory-submissions
      { submission-id: submission-id }
      {
        study-id: study-id,
        authority: authority,
        submission-type: submission-type,
        submission-number: submission-number,
        submission-date: block-height,
        due-date: due-date,
        status: "Submitted",
        documents: documents,
        response-received: false,
        response-date: none,
        approval-status: none,
        submitted-by: tx-sender,
        created-at: block-height
      }
    )

    (var-set next-submission-id (+ submission-id u1))
    (ok submission-id)
  )
)

;; Record regulatory response
(define-public (record-regulatory-response
  (submission-id uint)
  (approval-status (string-ascii 50))
)
  (let ((submission (unwrap! (map-get? regulatory-submissions { submission-id: submission-id }) ERR-SUBMISSION-NOT-FOUND)))
    (asserts! (is-regulatory-affairs (get study-id submission)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len approval-status) u0) ERR-INVALID-INPUT)

    (map-set regulatory-submissions
      { submission-id: submission-id }
      (merge submission {
        response-received: true,
        response-date: (some block-height),
        approval-status: (some approval-status),
        status: "Response Received"
      })
    )
    (ok true)
  )
)

;; Conduct compliance check
(define-public (conduct-compliance-check
  (study-id uint)
  (gcp-compliance uint)
  (data-integrity uint)
  (safety-reporting uint)
  (documentation uint)
  (training-records uint)
  (findings (list 20 (string-ascii 200)))
  (corrective-actions (list 20 (string-ascii 200)))
)
  (let ((overall-status (calculate-overall-compliance gcp-compliance data-integrity safety-reporting documentation training-records)))
    (asserts! (is-authorized-auditor study-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-compliance-status gcp-compliance) ERR-INVALID-INPUT)
    (asserts! (is-valid-compliance-status data-integrity) ERR-INVALID-INPUT)
    (asserts! (is-valid-compliance-status safety-reporting) ERR-INVALID-INPUT)
    (asserts! (is-valid-compliance-status documentation) ERR-INVALID-INPUT)
    (asserts! (is-valid-compliance-status training-records) ERR-INVALID-INPUT)

    (map-set compliance-checks
      { study-id: study-id, check-date: block-height }
      {
        gcp-compliance: gcp-compliance,
        data-integrity: data-integrity,
        safety-reporting: safety-reporting,
        documentation: documentation,
        training-records: training-records,
        overall-status: overall-status,
        findings: findings,
        corrective-actions: corrective-actions,
        checked-by: tx-sender,
        next-check-due: (+ block-height u8760) ;; Approximately 1 year
      }
    )
    (ok overall-status)
  )
)

;; Schedule audit
(define-public (schedule-audit
  (study-id uint)
  (audit-type uint)
  (auditor-organization (string-ascii 100))
  (audit-start-date uint)
  (scope (string-ascii 500))
)
  (let ((audit-id (var-get next-audit-id)))
    (asserts! (is-regulatory-affairs study-id) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= audit-type AUDIT-INTERNAL) (<= audit-type AUDIT-THIRD-PARTY)) ERR-INVALID-INPUT)
    (asserts! (> (len auditor-organization) u0) ERR-INVALID-INPUT)
    (asserts! (> audit-start-date block-height) ERR-INVALID-INPUT)

    (map-set audit-records
      { audit-id: audit-id }
      {
        study-id: study-id,
        audit-type: audit-type,
        auditor-organization: auditor-organization,
        audit-start-date: audit-start-date,
        audit-end-date: none,
        scope: scope,
        findings-count: u0,
        critical-findings: u0,
        major-findings: u0,
        minor-findings: u0,
        audit-report-hash: none,
        corrective-action-plan: none,
        follow-up-required: false,
        follow-up-date: none
      }
    )

    (var-set next-audit-id (+ audit-id u1))
    (ok audit-id)
  )
)

;; Complete audit with findings
(define-public (complete-audit
  (audit-id uint)
  (critical-findings uint)
  (major-findings uint)
  (minor-findings uint)
  (audit-report-hash (buff 32))
  (corrective-action-plan (string-ascii 1000))
)
  (let
    (
      (audit (unwrap! (map-get? audit-records { audit-id: audit-id }) ERR-AUDIT-NOT-FOUND))
      (total-findings (+ critical-findings major-findings minor-findings))
      (follow-up-needed (> (+ critical-findings major-findings) u0))
    )

    (asserts! (is-authorized-auditor (get study-id audit)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (get audit-end-date audit)) ERR-INVALID-STATUS)

    (map-set audit-records
      { audit-id: audit-id }
      (merge audit {
        audit-end-date: (some block-height),
        findings-count: total-findings,
        critical-findings: critical-findings,
        major-findings: major-findings,
        minor-findings: minor-findings,
        audit-report-hash: (some audit-report-hash),
        corrective-action-plan: (some corrective-action-plan),
        follow-up-required: follow-up-needed,
        follow-up-date: (if follow-up-needed (some (+ block-height u720)) none) ;; 30 days
      })
    )
    (ok total-findings)
  )
)

;; Report protocol deviation
(define-public (report-protocol-deviation
  (study-id uint)
  (patient-id (optional uint))
  (site-id uint)
  (deviation-type (string-ascii 100))
  (description (string-ascii 500))
  (severity uint)
  (occurrence-date uint)
  (root-cause (string-ascii 300))
  (corrective-action (string-ascii 300))
  (preventive-action (string-ascii 300))
)
  (let
    (
      (deviation-id (var-get next-deviation-id))
      (reportable (requires-regulatory-reporting severity))
    )

    (asserts! (is-regulatory-affairs study-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-compliance-status severity) ERR-INVALID-INPUT)
    (asserts! (> (len deviation-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (<= occurrence-date block-height) ERR-INVALID-INPUT)

    (map-set protocol-deviations
      { deviation-id: deviation-id }
      {
        study-id: study-id,
        patient-id: patient-id,
        site-id: site-id,
        deviation-type: deviation-type,
        description: description,
        severity: severity,
        occurrence-date: occurrence-date,
        detected-date: block-height,
        root-cause: root-cause,
        corrective-action: corrective-action,
        preventive-action: preventive-action,
        reported-by: tx-sender,
        reviewed-by: none,
        review-date: none,
        regulatory-reportable: reportable
      }
    )

    (var-set next-deviation-id (+ deviation-id u1))
    (ok deviation-id)
  )
)

;; Setup post-market surveillance
(define-public (setup-post-market-surveillance
  (study-id uint)
  (product-name (string-ascii 100))
  (surveillance-type (string-ascii 50))
  (end-date (optional uint))
  (patient-population (string-ascii 200))
  (safety-endpoints (list 10 (string-ascii 100)))
  (efficacy-endpoints (list 10 (string-ascii 100)))
  (data-sources (list 10 (string-ascii 100)))
  (reporting-frequency (string-ascii 30))
)
  (let ((surveillance-id (var-get next-surveillance-id)))
    (asserts! (is-regulatory-affairs study-id) ERR-NOT-AUTHORIZED)
    (asserts! (> (len product-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len surveillance-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len patient-population) u0) ERR-INVALID-INPUT)

    (map-set post-market-surveillance
      { surveillance-id: surveillance-id }
      {
        study-id: study-id,
        product-name: product-name,
        surveillance-type: surveillance-type,
        start-date: block-height,
        end-date: end-date,
        patient-population: patient-population,
        safety-endpoints: safety-endpoints,
        efficacy-endpoints: efficacy-endpoints,
        data-sources: data-sources,
        reporting-frequency: reporting-frequency,
        next-report-due: (+ block-height u2160), ;; Approximately 3 months
        status: "Active",
        created-by: tx-sender
      }
    )

    (var-set next-surveillance-id (+ surveillance-id u1))
    (ok surveillance-id)
  )
)

;; Record regulatory communication
(define-public (record-regulatory-communication
  (study-id uint)
  (authority uint)
  (communication-type (string-ascii 50))
  (subject (string-ascii 200))
  (summary (string-ascii 1000))
  (action-items (list 10 (string-ascii 200)))
  (response-required bool)
  (response-deadline (optional uint))
)
  (let ((communication-id u1)) ;; Simplified - would track actual communication count
    (asserts! (is-regulatory-affairs study-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-authority authority) ERR-INVALID-AUTHORITY)
    (asserts! (> (len communication-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len subject) u0) ERR-INVALID-INPUT)

    (map-set regulatory-communications
      { study-id: study-id, authority: authority, communication-id: communication-id }
      {
        communication-type: communication-type,
        communication-date: block-height,
        subject: subject,
        summary: summary,
        action-items: action-items,
        response-required: response-required,
        response-deadline: response-deadline,
        response-submitted: false,
        response-date: none,
        created-by: tx-sender
      }
    )
    (ok communication-id)
  )
)

;; Version control for regulatory documents
(define-public (version-document
  (study-id uint)
  (document-name (string-ascii 100))
  (version uint)
  (document-type (string-ascii 50))
  (document-hash (buff 32))
)
  (begin
    (asserts! (is-regulatory-affairs study-id) ERR-NOT-AUTHORIZED)
    (asserts! (> (len document-name) u0) ERR-INVALID-INPUT)
    (asserts! (> version u0) ERR-INVALID-INPUT)
    (asserts! (> (len document-type) u0) ERR-INVALID-INPUT)

    (map-set document-versions
      { document-name: document-name, version: version }
      {
        study-id: study-id,
        document-type: document-type,
        version-date: block-height,
        author: tx-sender,
        reviewer: none,
        approver: none,
        approval-date: none,
        document-hash: document-hash,
        regulatory-submitted: false,
        submission-date: none
      }
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get regulatory submission
(define-read-only (get-regulatory-submission (submission-id uint))
  (map-get? regulatory-submissions { submission-id: submission-id })
)

;; Get compliance check
(define-read-only (get-compliance-check (study-id uint) (check-date uint))
  (map-get? compliance-checks { study-id: study-id, check-date: check-date })
)

;; Get audit record
(define-read-only (get-audit-record (audit-id uint))
  (map-get? audit-records { audit-id: audit-id })
)

;; Get protocol deviation
(define-read-only (get-protocol-deviation (deviation-id uint))
  (map-get? protocol-deviations { deviation-id: deviation-id })
)

;; Get post-market surveillance
(define-read-only (get-post-market-surveillance (surveillance-id uint))
  (map-get? post-market-surveillance { surveillance-id: surveillance-id })
)

;; Get regulatory communication
(define-read-only (get-regulatory-communication (study-id uint) (authority uint) (communication-id uint))
  (map-get? regulatory-communications { study-id: study-id, authority: authority, communication-id: communication-id })
)

;; Get document version
(define-read-only (get-document-version (document-name (string-ascii 100)) (version uint))
  (map-get? document-versions { document-name: document-name, version: version })
)

;; Get compliance summary for study
(define-read-only (get-compliance-summary (study-id uint))
  ;; Simplified summary - in real implementation would aggregate across all checks
  (some {
    overall-compliance: COMPLIANCE-COMPLIANT,
    pending-submissions: u2,
    overdue-submissions: u0,
    active-audits: u1,
    open-deviations: u3,
    critical-findings: u0,
    next-compliance-check: (+ block-height u2160)
  })
)

;; Check submission deadlines
(define-read-only (check-submission-deadlines (study-id uint))
  ;; Simplified check - in real implementation would check all submissions for study
  (some {
    overdue-count: u0,
    due-within-30-days: u2,
    due-within-7-days: u1,
    critical-deadlines: u0
  })
)

;; Get next IDs
(define-read-only (get-next-submission-id)
  (var-get next-submission-id)
)

(define-read-only (get-next-audit-id)
  (var-get next-audit-id)
)

(define-read-only (get-next-deviation-id)
  (var-get next-deviation-id)
)

(define-read-only (get-next-surveillance-id)
  (var-get next-surveillance-id)
)
