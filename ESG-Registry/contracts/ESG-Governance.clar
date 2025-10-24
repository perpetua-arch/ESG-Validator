;; Sustainable Impact Project Registry
;; A decentralized governance system for evaluating, approving, and managing sustainability-focused impact projects through automated ESG validation and community-driven committee oversight
(define-constant contract-administrator tx-sender)
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-PROJECT-DOES-NOT-EXIST (err u101))
(define-constant ERR-INVALID-PROJECT-STATUS (err u102))
(define-constant ERR-DUPLICATE-VOTE-SUBMISSION (err u103))
(define-constant ERR-VOTING-PERIOD-CLOSED (err u104))
(define-constant ERR-INSUFFICIENT-COMMITTEE-SIZE (err u105))
(define-constant ERR-ESG-SCORE-OUT-OF-RANGE (err u106))
(define-constant ERR-VERIFICATION-DOCUMENTS-MISSING (err u107))
(define-constant project-status-pending u0)
(define-constant project-status-under-review u1)
(define-constant project-status-approved u2)
(define-constant project-status-rejected u3)
(define-constant project-status-active u4)
(define-constant project-status-completed u5)
(define-data-var total-projects-submitted uint u0)
(define-data-var active-committee-members-count uint u0)
(define-data-var minimum-required-esg-score uint u70)
(define-data-var committee-voting-duration-blocks uint u1008)
(define-data-var total-audit-entries-logged uint u0)
(define-map impact-project-registry
  { project-identifier: uint }
  {
    project-applicant-address: principal,
    project-title: (string-ascii 100),
    detailed-description: (string-ascii 500),
    project-objectives: (string-ascii 300),
    sustainability-impact-metrics: (string-ascii 200),
    team-composition-info: (string-ascii 300),
    environmental-social-governance-score: uint,
    verification-documentation-hash: (buff 32),
    total-funding-amount-requested: uint,
    current-project-status: uint,
    submission-block-height: uint,
    last-updated-block-height: uint
  }
)
(define-map vetting-committee-roster
  { committee-member-address: principal }
  { 
    member-active-status: bool,
    member-registration-block: uint,
    domain-expertise-description: (string-ascii 100)
  }
)
(define-map committee-voting-rounds
  { project-identifier: uint }
  {
    voting-start-block-height: uint,
    voting-end-block-height: uint,
    approval-votes-count: uint,
    rejection-votes-count: uint,
    total-votes-submitted: uint,
    voting-session-active: bool
  }
)
(define-map individual-committee-votes
  { project-identifier: uint, committee-voter-address: principal }
  {
    vote-decision: bool,
    vote-submission-block: uint,
    vote-rationale-comments: (string-ascii 200)
  }
)
(define-map governance-audit-trail
  { audit-entry-identifier: uint }
  {
    related-project-identifier: uint,
    action-type-description: (string-ascii 50),
    action-executor-address: principal,
    action-detail-information: (string-ascii 300),
    action-execution-block: uint
  }
)
(define-private (verify-committee-membership (member-address principal))
  (match (map-get? vetting-committee-roster { committee-member-address: member-address })
    committee-member-record (get member-active-status committee-member-record)
    false
  )
)
(define-private (verify-contract-administrator (caller-address principal))
  (is-eq caller-address contract-administrator)
)
(define-private (validate-esg-score-range (score-value uint))
  (and (>= score-value u0) (<= score-value u100))
)
(define-private (check-minimum-esg-threshold (score-value uint))
  (>= score-value (var-get minimum-required-esg-score))
)
(define-private (validate-string-not-empty (input (string-ascii 500)))
  (> (len input) u0)
)
(define-private (validate-funding-amount (amount uint))
  (> amount u0)
)
(define-private (validate-member-address (address principal))
  (not (is-eq address contract-administrator))
)
(define-private (validate-project-exists (project-id uint))
  (is-some (map-get? impact-project-registry { project-identifier: project-id }))
)
(define-private (record-governance-action (project-id uint) (action-description (string-ascii 50)) (detail-info (string-ascii 300)))
  (let ((next-audit-id (+ (var-get total-audit-entries-logged) u1)))
    (var-set total-audit-entries-logged next-audit-id)
    (map-set governance-audit-trail
      { audit-entry-identifier: next-audit-id }
      {
        related-project-identifier: project-id,
        action-type-description: action-description,
        action-executor-address: tx-sender,
        action-detail-information: detail-info,
        action-execution-block: stacks-block-height
      }
    )
  )
)
(define-public (register-new-impact-project
  (project-title (string-ascii 100))
  (detailed-description (string-ascii 500))
  (project-objectives (string-ascii 300))
  (sustainability-impact-metrics (string-ascii 200))
  (team-composition-info (string-ascii 300))
  (environmental-social-governance-score uint)
  (verification-documentation-hash (buff 32))
  (total-funding-amount-requested uint)
)
  (let (
    (new-project-id (+ (var-get total-projects-submitted) u1))
    (validated-title (begin (asserts! (validate-string-not-empty project-title) ERR-VERIFICATION-DOCUMENTS-MISSING) project-title))
    (validated-description (begin (asserts! (validate-string-not-empty detailed-description) ERR-VERIFICATION-DOCUMENTS-MISSING) detailed-description))
    (validated-objectives (begin (asserts! (validate-string-not-empty project-objectives) ERR-VERIFICATION-DOCUMENTS-MISSING) project-objectives))
    (validated-metrics (begin (asserts! (validate-string-not-empty sustainability-impact-metrics) ERR-VERIFICATION-DOCUMENTS-MISSING) sustainability-impact-metrics))
    (validated-team-info (begin (asserts! (validate-string-not-empty team-composition-info) ERR-VERIFICATION-DOCUMENTS-MISSING) team-composition-info))
    (validated-funding (begin (asserts! (validate-funding-amount total-funding-amount-requested) ERR-VERIFICATION-DOCUMENTS-MISSING) total-funding-amount-requested))
  )
    (asserts! (validate-esg-score-range environmental-social-governance-score) ERR-ESG-SCORE-OUT-OF-RANGE)
    (asserts! (> (len verification-documentation-hash) u0) ERR-VERIFICATION-DOCUMENTS-MISSING)
    (map-set impact-project-registry
      { project-identifier: new-project-id }
      {
        project-applicant-address: tx-sender,
        project-title: validated-title,
        detailed-description: validated-description,
        project-objectives: validated-objectives,
        sustainability-impact-metrics: validated-metrics,
        team-composition-info: validated-team-info,
        environmental-social-governance-score: environmental-social-governance-score,
        verification-documentation-hash: verification-documentation-hash,
        total-funding-amount-requested: validated-funding,
        current-project-status: project-status-pending,
        submission-block-height: stacks-block-height,
        last-updated-block-height: stacks-block-height
      }
    )
    (var-set total-projects-submitted new-project-id)
    (record-governance-action new-project-id "APPLICATION_SUBMITTED" "New project application submitted")
    (try! (execute-automated-compliance-check new-project-id))
    (ok new-project-id)
  )
)
(define-public (execute-automated-compliance-check (project-id uint))
  (let (
    (validated-project-id (begin (asserts! (validate-project-exists project-id) ERR-PROJECT-DOES-NOT-EXIST) project-id))
    (project-record (unwrap! (map-get? impact-project-registry { project-identifier: validated-project-id }) ERR-PROJECT-DOES-NOT-EXIST))
  )
    (asserts! (is-eq (get current-project-status project-record) project-status-pending) ERR-INVALID-PROJECT-STATUS)
    (let ((esg-compliance-met (check-minimum-esg-threshold (get environmental-social-governance-score project-record)))
          (documentation-validated (> (len (get verification-documentation-hash project-record)) u0)))
      (if (and esg-compliance-met documentation-validated)
        (begin
          (map-set impact-project-registry
            { project-identifier: validated-project-id }
            (merge project-record { current-project-status: project-status-under-review, last-updated-block-height: stacks-block-height })
          )
          (record-governance-action validated-project-id "AUTOMATED_VETTING_PASSED" "Project passed automated vetting checks")
          (try! (initialize-committee-review-session validated-project-id))
          (ok true)
        )
        (begin
          (map-set impact-project-registry
            { project-identifier: validated-project-id }
            (merge project-record { current-project-status: project-status-rejected, last-updated-block-height: stacks-block-height })
          )
          (record-governance-action validated-project-id "AUTOMATED_VETTING_FAILED" "Project failed automated vetting checks")
          (ok false)
        )
      )
    )
  )
)
(define-public (initialize-committee-review-session (project-id uint))
  (let (
    (validated-project-id (begin (asserts! (validate-project-exists project-id) ERR-PROJECT-DOES-NOT-EXIST) project-id))
    (project-record (unwrap! (map-get? impact-project-registry { project-identifier: validated-project-id }) ERR-PROJECT-DOES-NOT-EXIST))
  )
    (asserts! (is-eq (get current-project-status project-record) project-status-under-review) ERR-INVALID-PROJECT-STATUS)
    (asserts! (>= (var-get active-committee-members-count) u3) ERR-INSUFFICIENT-COMMITTEE-SIZE)
    (map-set committee-voting-rounds
      { project-identifier: validated-project-id }
      {
        voting-start-block-height: stacks-block-height,
        voting-end-block-height: (+ stacks-block-height (var-get committee-voting-duration-blocks)),
        approval-votes-count: u0,
        rejection-votes-count: u0,
        total-votes-submitted: u0,
        voting-session-active: true
      }
    )
    (record-governance-action validated-project-id "VOTING_INITIATED" "Committee voting session started")
    (ok true)
  )
)
(define-public (submit-committee-vote-decision (project-id uint) (approval-vote bool) (vote-rationale-comments (string-ascii 200)))
  (let (
    (validated-project-id (begin (asserts! (validate-project-exists project-id) ERR-PROJECT-DOES-NOT-EXIST) project-id))
    (validated-comments (begin (asserts! (validate-string-not-empty vote-rationale-comments) ERR-VERIFICATION-DOCUMENTS-MISSING) vote-rationale-comments))
    (voting-round (unwrap! (map-get? committee-voting-rounds { project-identifier: validated-project-id }) ERR-PROJECT-DOES-NOT-EXIST))
  )
    (asserts! (verify-committee-membership tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (get voting-session-active voting-round) ERR-VOTING-PERIOD-CLOSED)
    (asserts! (<= stacks-block-height (get voting-end-block-height voting-round)) ERR-VOTING-PERIOD-CLOSED)
    (asserts! (is-none (map-get? individual-committee-votes { project-identifier: validated-project-id, committee-voter-address: tx-sender })) ERR-DUPLICATE-VOTE-SUBMISSION)
    (map-set individual-committee-votes
      { project-identifier: validated-project-id, committee-voter-address: tx-sender }
      {
        vote-decision: approval-vote,
        vote-submission-block: stacks-block-height,
        vote-rationale-comments: validated-comments
      }
    )
    (map-set committee-voting-rounds
      { project-identifier: validated-project-id }
      (merge voting-round {
        approval-votes-count: (if approval-vote (+ (get approval-votes-count voting-round) u1) (get approval-votes-count voting-round)),
        rejection-votes-count: (if approval-vote (get rejection-votes-count voting-round) (+ (get rejection-votes-count voting-round) u1)),
        total-votes-submitted: (+ (get total-votes-submitted voting-round) u1)
      })
    )
    (record-governance-action validated-project-id "COMMITTEE_VOTE_CAST" 
      (if approval-vote "Committee member voted to approve" "Committee member voted to reject"))
    (ok true)
  )
)
(define-public (conclude-voting-and-determine-outcome (project-id uint))
  (let (
    (validated-project-id (begin (asserts! (validate-project-exists project-id) ERR-PROJECT-DOES-NOT-EXIST) project-id))
    (voting-round (unwrap! (map-get? committee-voting-rounds { project-identifier: validated-project-id }) ERR-PROJECT-DOES-NOT-EXIST))
    (project-record (unwrap! (map-get? impact-project-registry { project-identifier: validated-project-id }) ERR-PROJECT-DOES-NOT-EXIST))
  )
    (asserts! (> stacks-block-height (get voting-end-block-height voting-round)) ERR-VOTING-PERIOD-CLOSED)
    (asserts! (get voting-session-active voting-round) ERR-VOTING-PERIOD-CLOSED)
    (let ((total-approvals (get approval-votes-count voting-round))
          (total-rejections (get rejection-votes-count voting-round))
          (project-approved (> total-approvals total-rejections)))
      (map-set impact-project-registry
        { project-identifier: validated-project-id }
        (merge project-record {
          current-project-status: (if project-approved project-status-approved project-status-rejected),
          last-updated-block-height: stacks-block-height
        })
      )
      (map-set committee-voting-rounds
        { project-identifier: validated-project-id }
        (merge voting-round { voting-session-active: false })
      )
      (record-governance-action validated-project-id "VOTING_FINALIZED" 
        (if project-approved "Project approved by committee" "Project rejected by committee"))
      (ok project-approved)
    )
  )
)
(define-public (transition-project-to-active-state (project-id uint))
  (let (
    (validated-project-id (begin (asserts! (validate-project-exists project-id) ERR-PROJECT-DOES-NOT-EXIST) project-id))
    (project-record (unwrap! (map-get? impact-project-registry { project-identifier: validated-project-id }) ERR-PROJECT-DOES-NOT-EXIST))
  )
    (asserts! (is-eq (get current-project-status project-record) project-status-approved) ERR-INVALID-PROJECT-STATUS)
    (asserts! (or (is-eq tx-sender (get project-applicant-address project-record)) 
                  (verify-contract-administrator tx-sender)) ERR-UNAUTHORIZED-ACCESS)
    (map-set impact-project-registry
      { project-identifier: validated-project-id }
      (merge project-record { current-project-status: project-status-active, last-updated-block-height: stacks-block-height })
    )
    (record-governance-action validated-project-id "PROJECT_ACTIVATED" "Project moved to active status")
    (ok true)
  )
)
(define-public (mark-project-as-completed (project-id uint))
  (let (
    (validated-project-id (begin (asserts! (validate-project-exists project-id) ERR-PROJECT-DOES-NOT-EXIST) project-id))
    (project-record (unwrap! (map-get? impact-project-registry { project-identifier: validated-project-id }) ERR-PROJECT-DOES-NOT-EXIST))
  )
    (asserts! (is-eq (get current-project-status project-record) project-status-active) ERR-INVALID-PROJECT-STATUS)
    (asserts! (or (is-eq tx-sender (get project-applicant-address project-record)) 
                  (verify-contract-administrator tx-sender)) ERR-UNAUTHORIZED-ACCESS)
    (map-set impact-project-registry
      { project-identifier: validated-project-id }
      (merge project-record { current-project-status: project-status-completed, last-updated-block-height: stacks-block-height })
    )
    (record-governance-action validated-project-id "PROJECT_COMPLETED" "Project marked as completed")
    (ok true)
  )
)
(define-public (register-committee-member (member-address principal) (domain-expertise-description (string-ascii 100)))
  (let (
    (validated-member (begin (asserts! (validate-member-address member-address) ERR-UNAUTHORIZED-ACCESS) member-address))
    (validated-expertise (begin (asserts! (validate-string-not-empty domain-expertise-description) ERR-VERIFICATION-DOCUMENTS-MISSING) domain-expertise-description))
  )
    (asserts! (verify-contract-administrator tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (map-set vetting-committee-roster
      { committee-member-address: validated-member }
      {
        member-active-status: true,
        member-registration-block: stacks-block-height,
        domain-expertise-description: validated-expertise
      }
    )
    (var-set active-committee-members-count (+ (var-get active-committee-members-count) u1))
    (ok true)
  )
)
(define-public (deactivate-committee-member (member-address principal))
  (let (
    (validated-member (begin (asserts! (validate-member-address member-address) ERR-UNAUTHORIZED-ACCESS) member-address))
  )
    (asserts! (verify-contract-administrator tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (let ((committee-member-record (unwrap! (map-get? vetting-committee-roster { committee-member-address: validated-member }) ERR-PROJECT-DOES-NOT-EXIST)))
      (map-set vetting-committee-roster
        { committee-member-address: validated-member }
        (merge committee-member-record { member-active-status: false })
      )
      (var-set active-committee-members-count (- (var-get active-committee-members-count) u1))
      (ok true)
    )
  )
)
(define-public (adjust-minimum-esg-threshold (updated-score-requirement uint))
  (begin
    (asserts! (verify-contract-administrator tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-esg-score-range updated-score-requirement) ERR-ESG-SCORE-OUT-OF-RANGE)
    (var-set minimum-required-esg-score updated-score-requirement)
    (ok true)
  )
)
(define-read-only (retrieve-project-details (project-id uint))
  (map-get? impact-project-registry { project-identifier: project-id })
)
(define-read-only (retrieve-voting-session-data (project-id uint))
  (map-get? committee-voting-rounds { project-identifier: project-id })
)
(define-read-only (retrieve-committee-member-profile (member-address principal))
  (map-get? vetting-committee-roster { committee-member-address: member-address })
)
(define-read-only (retrieve-individual-vote-record (project-id uint) (voter-address principal))
  (map-get? individual-committee-votes { project-identifier: project-id, committee-voter-address: voter-address })
)
(define-read-only (retrieve-audit-log-entry (audit-id uint))
  (map-get? governance-audit-trail { audit-entry-identifier: audit-id })
)
(define-read-only (get-total-projects-submitted)
  (var-get total-projects-submitted)
)
(define-read-only (get-active-committee-size)
  (var-get active-committee-members-count)
)
(define-read-only (get-current-minimum-esg-requirement)
  (var-get minimum-required-esg-score)
)
(define-read-only (check-project-current-status (project-id uint))
  (match (map-get? impact-project-registry { project-identifier: project-id })
    project-record (some (get current-project-status project-record))
    none
  )
)