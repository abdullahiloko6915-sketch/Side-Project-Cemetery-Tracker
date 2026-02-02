;; title: weekend-warrior-enthusiasm-decay
;; version: 1.0.0
;; summary: Measures the exponential drop-off between 'This will change everything!' and abandoned README
;; description: Tracks side project enthusiasm decay over time with commit monitoring and health metrics

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-project-not-found (err u101))
(define-constant err-project-exists (err u102))
(define-constant err-invalid-enthusiasm (err u103))
(define-constant err-invalid-stacks-block-height (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-project-archived (err u106))

;; Initial enthusiasm score range
(define-constant min-enthusiasm u1)
(define-constant max-enthusiasm u100)

;; Decay calculation constants
(define-constant blocks-per-day u144) ;; ~10 min blocks
(define-constant decay-rate u5) ;; 5% per week
(define-constant week-in-blocks u1008) ;; 144 * 7

;; data vars
(define-data-var project-counter uint u0)
(define-data-var total-projects uint u0)
(define-data-var total-abandoned uint u0)

;; data maps
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    name: (string-ascii 50),
    description: (string-ascii 200),
    initial-enthusiasm: uint,
    current-enthusiasm: uint,
    created-at: uint,
    last-commit-at: uint,
    total-commits: uint,
    is-active: bool,
    is-archived: bool
  }
)

(define-map project-milestones
  { project-id: uint, milestone-id: uint }
  {
    description: (string-ascii 100),
    completed: bool,
    completed-at: uint
  }
)

(define-map owner-projects
  { owner: principal }
  { project-ids: (list 50 uint) }
)

(define-map project-votes
  { project-id: uint, voter: principal }
  { viable: bool }
)

(define-map project-vote-counts
  { project-id: uint }
  { viable-votes: uint, not-viable-votes: uint }
)

;; public functions

;; Register a new side project with initial enthusiasm
(define-public (register-project (name (string-ascii 50)) (description (string-ascii 200)) (initial-enthusiasm uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (sender tx-sender)
    )
    ;; Validate enthusiasm score
    (asserts! (and (>= initial-enthusiasm min-enthusiasm) (<= initial-enthusiasm max-enthusiasm)) err-invalid-enthusiasm)
    
    ;; Create project
    (map-set projects
      { project-id: project-id }
      {
        owner: sender,
        name: name,
        description: description,
        initial-enthusiasm: initial-enthusiasm,
        current-enthusiasm: initial-enthusiasm,
        created-at: stacks-block-height,
        last-commit-at: stacks-block-height,
        total-commits: u0,
        is-active: true,
        is-archived: false
      }
    )
    
    ;; Update owner's project list
    (match (map-get? owner-projects { owner: sender })
      existing-data
        (map-set owner-projects
          { owner: sender }
          { project-ids: (unwrap-panic (as-max-len? (append (get project-ids existing-data) project-id) u50)) }
        )
      (map-set owner-projects
        { owner: sender }
        { project-ids: (list project-id) }
      )
    )
    
    ;; Initialize vote counts
    (map-set project-vote-counts
      { project-id: project-id }
      { viable-votes: u0, not-viable-votes: u0 }
    )
    
    ;; Update counters
    (var-set project-counter project-id)
    (var-set total-projects (+ (var-get total-projects) u1))
    
    (ok project-id)
  )
)

;; Record a commit to update project activity
(define-public (record-commit (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    ;; Verify project is not archived
    (asserts! (not (get is-archived project)) err-project-archived)
    
    ;; Update project with new commit
    (map-set projects
      { project-id: project-id }
      (merge project {
        last-commit-at: stacks-block-height,
        total-commits: (+ (get total-commits project) u1),
        is-active: true
      })
    )
    
    (ok true)
  )
)

;; Add a milestone to a project
(define-public (add-milestone (project-id uint) (milestone-id uint) (description (string-ascii 100)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    
    ;; Create milestone
    (map-set project-milestones
      { project-id: project-id, milestone-id: milestone-id }
      {
        description: description,
        completed: false,
        completed-at: u0
      }
    )
    
    (ok true)
  )
)

;; Complete a milestone
(define-public (complete-milestone (project-id uint) (milestone-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (milestone (unwrap! (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id }) err-project-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    
    ;; Update milestone
    (map-set project-milestones
      { project-id: project-id, milestone-id: milestone-id }
      (merge milestone {
        completed: true,
        completed-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Vote on project viability
(define-public (vote-project-viability (project-id uint) (viable bool))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (vote-counts (unwrap! (map-get? project-vote-counts { project-id: project-id }) err-project-not-found))
    )
    ;; Record vote
    (map-set project-votes
      { project-id: project-id, voter: tx-sender }
      { viable: viable }
    )
    
    ;; Update vote counts
    (if viable
      (map-set project-vote-counts
        { project-id: project-id }
        (merge vote-counts { viable-votes: (+ (get viable-votes vote-counts) u1) })
      )
      (map-set project-vote-counts
        { project-id: project-id }
        (merge vote-counts { not-viable-votes: (+ (get not-viable-votes vote-counts) u1) })
      )
    )
    
    (ok true)
  )
)

;; Archive a project (mark as permanently inactive)
(define-public (archive-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    
    ;; Archive project
    (map-set projects
      { project-id: project-id }
      (merge project {
        is-active: false,
        is-archived: true
      })
    )
    
    ;; Update abandoned counter
    (var-set total-abandoned (+ (var-get total-abandoned) u1))
    
    (ok true)
  )
)

;; read only functions

;; Calculate current enthusiasm based on time decay
(define-read-only (calculate-enthusiasm (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (blocks-since-commit (- stacks-block-height (get last-commit-at project)))
      (weeks-elapsed (/ blocks-since-commit week-in-blocks))
      (initial-enthusiasm (get initial-enthusiasm project))
    )
    (if (> weeks-elapsed u0)
      (let
        (
          (decay-amount (* (* initial-enthusiasm decay-rate) weeks-elapsed))
          (decayed-enthusiasm (if (> initial-enthusiasm (/ decay-amount u100))
                                (- initial-enthusiasm (/ decay-amount u100))
                                u1))
        )
        (ok decayed-enthusiasm)
      )
      (ok initial-enthusiasm)
    )
  )
)

;; Get project details
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

;; Get milestone details
(define-read-only (get-milestone (project-id uint) (milestone-id uint))
  (ok (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id }))
)

;; Get projects by owner
(define-read-only (get-owner-projects (owner principal))
  (ok (map-get? owner-projects { owner: owner }))
)

;; Get project vote counts
(define-read-only (get-project-votes (project-id uint))
  (ok (map-get? project-vote-counts { project-id: project-id }))
)

;; Get user's vote for a project
(define-read-only (get-user-vote (project-id uint) (voter principal))
  (ok (map-get? project-votes { project-id: project-id, voter: voter }))
)

;; Check if project is abandoned (no activity for 4+ weeks)
(define-read-only (is-project-abandoned (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (blocks-since-commit (- stacks-block-height (get last-commit-at project)))
    )
    (ok (> blocks-since-commit (* week-in-blocks u4)))
  )
)

;; Get project health score (0-100)
(define-read-only (get-project-health (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (enthusiasm (unwrap-panic (calculate-enthusiasm project-id)))
      (commits (get total-commits project))
      (commit-score (if (> commits u10) u30 (* commits u3)))
    )
    (ok (+ enthusiasm commit-score))
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-projects: (var-get total-projects),
    total-abandoned: (var-get total-abandoned),
    active-projects: (- (var-get total-projects) (var-get total-abandoned))
  })
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

