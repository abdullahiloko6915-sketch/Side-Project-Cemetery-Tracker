;; title: new-framework-distraction-detector
;; version: 1.0.0
;; summary: Alerts when you start a new project to learn a shiny framework instead of finishing the old one
;; description: Monitors framework adoption patterns and project completion rates with distraction detection

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-developer-not-found (err u201))
(define-constant err-project-not-found (err u202))
(define-constant err-framework-not-found (err u203))
(define-constant err-invalid-completion (err u204))
(define-constant err-unauthorized (err u205))
(define-constant err-already-exists (err u206))
(define-constant err-max-projects-reached (err u207))

;; Thresholds
(define-constant max-concurrent-projects u10)
(define-constant distraction-threshold u3) ;; Alert after 3 incomplete projects
(define-constant completion-reward u100)
(define-constant blocks-per-month u4320) ;; ~30 days

;; data vars
(define-data-var developer-counter uint u0)
(define-data-var project-counter uint u0)
(define-data-var framework-counter uint u0)
(define-data-var total-completions uint u0)
(define-data-var total-distractions uint u0)

;; data maps
(define-map developers
  { developer-id: uint }
  {
    address: principal,
    total-projects: uint,
    completed-projects: uint,
    active-projects: uint,
    distraction-count: uint,
    completion-rate: uint,
    reward-balance: uint,
    registered-at: uint
  }
)

(define-map developer-addresses
  { address: principal }
  { developer-id: uint }
)

(define-map projects
  { project-id: uint }
  {
    developer-id: uint,
    name: (string-ascii 50),
    framework-id: uint,
    started-at: uint,
    completed-at: uint,
    is-completed: bool,
    is-active: bool,
    github-url: (string-ascii 200)
  }
)

(define-map frameworks
  { framework-id: uint }
  {
    name: (string-ascii 50),
    category: (string-ascii 30),
    popularity-score: uint,
    total-projects: uint,
    completion-rate: uint
  }
)

(define-map developer-projects
  { developer-id: uint }
  { project-ids: (list 50 uint) }
)

(define-map framework-projects
  { framework-id: uint }
  { project-ids: (list 100 uint) }
)

(define-map distraction-alerts
  { developer-id: uint, alert-id: uint }
  {
    triggered-at: uint,
    incomplete-count: uint,
    new-framework: (string-ascii 50),
    acknowledged: bool
  }
)

(define-map developer-alert-counter
  { developer-id: uint }
  { alert-count: uint }
)

;; public functions

;; Register a new developer
(define-public (register-developer)
  (let
    (
      (developer-id (+ (var-get developer-counter) u1))
      (sender tx-sender)
    )
    ;; Check if developer already registered
    (asserts! (is-none (map-get? developer-addresses { address: sender })) err-already-exists)
    
    ;; Create developer profile
    (map-set developers
      { developer-id: developer-id }
      {
        address: sender,
        total-projects: u0,
        completed-projects: u0,
        active-projects: u0,
        distraction-count: u0,
        completion-rate: u0,
        reward-balance: u0,
        registered-at: stacks-block-height
      }
    )
    
    ;; Map address to developer ID
    (map-set developer-addresses
      { address: sender }
      { developer-id: developer-id }
    )
    
    ;; Initialize alert counter
    (map-set developer-alert-counter
      { developer-id: developer-id }
      { alert-count: u0 }
    )
    
    ;; Update counter
    (var-set developer-counter developer-id)
    
    (ok developer-id)
  )
)

;; Register a new framework
(define-public (register-framework (name (string-ascii 50)) (category (string-ascii 30)) (popularity-score uint))
  (let
    (
      (framework-id (+ (var-get framework-counter) u1))
    )
    ;; Create framework
    (map-set frameworks
      { framework-id: framework-id }
      {
        name: name,
        category: category,
        popularity-score: popularity-score,
        total-projects: u0,
        completion-rate: u0
      }
    )
    
    ;; Update counter
    (var-set framework-counter framework-id)
    
    (ok framework-id)
  )
)

;; Start a new project with a framework
(define-public (start-project (name (string-ascii 50)) (framework-id uint) (github-url (string-ascii 200)))
  (let
    (
      (developer-address (map-get? developer-addresses { address: tx-sender }))
      (developer-id (get developer-id (unwrap! developer-address err-developer-not-found)))
      (developer (unwrap! (map-get? developers { developer-id: developer-id }) err-developer-not-found))
      (framework (unwrap! (map-get? frameworks { framework-id: framework-id }) err-framework-not-found))
      (project-id (+ (var-get project-counter) u1))
      (active-count (get active-projects developer))
    )
    ;; Check max concurrent projects
    (asserts! (< active-count max-concurrent-projects) err-max-projects-reached)
    
    ;; Create project
    (map-set projects
      { project-id: project-id }
      {
        developer-id: developer-id,
        name: name,
        framework-id: framework-id,
        started-at: stacks-block-height,
        completed-at: u0,
        is-completed: false,
        is-active: true,
        github-url: github-url
      }
    )
    
    ;; Update developer projects list
    (match (map-get? developer-projects { developer-id: developer-id })
      existing-data
        (map-set developer-projects
          { developer-id: developer-id }
          { project-ids: (unwrap-panic (as-max-len? (append (get project-ids existing-data) project-id) u50)) }
        )
      (map-set developer-projects
        { developer-id: developer-id }
        { project-ids: (list project-id) }
      )
    )
    
    ;; Update framework projects list
    (match (map-get? framework-projects { framework-id: framework-id })
      existing-data
        (map-set framework-projects
          { framework-id: framework-id }
          { project-ids: (unwrap-panic (as-max-len? (append (get project-ids existing-data) project-id) u100)) }
        )
      (map-set framework-projects
        { framework-id: framework-id }
        { project-ids: (list project-id) }
      )
    )
    
    ;; Update developer stats
    (map-set developers
      { developer-id: developer-id }
      (merge developer {
        total-projects: (+ (get total-projects developer) u1),
        active-projects: (+ active-count u1)
      })
    )
    
    ;; Update framework stats
    (map-set frameworks
      { framework-id: framework-id }
      (merge framework {
        total-projects: (+ (get total-projects framework) u1)
      })
    )
    
    ;; Check for distraction pattern
    (try! (check-distraction-pattern developer-id))
    
    ;; Update counter
    (var-set project-counter project-id)
    
    (ok project-id)
  )
)

;; Complete a project
(define-public (complete-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (developer-id (get developer-id project))
      (developer (unwrap! (map-get? developers { developer-id: developer-id }) err-developer-not-found))
      (framework-id (get framework-id project))
      (framework (unwrap! (map-get? frameworks { framework-id: framework-id }) err-framework-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get address developer)) err-unauthorized)
    ;; Verify not already completed
    (asserts! (not (get is-completed project)) err-invalid-completion)
    
    ;; Update project
    (map-set projects
      { project-id: project-id }
      (merge project {
        completed-at: stacks-block-height,
        is-completed: true,
        is-active: false
      })
    )
    
    ;; Update developer stats
    (let
      (
        (new-completed (+ (get completed-projects developer) u1))
        (new-active (- (get active-projects developer) u1))
        (new-total (get total-projects developer))
        (new-rate (/ (* new-completed u100) new-total))
      )
      (map-set developers
        { developer-id: developer-id }
        (merge developer {
          completed-projects: new-completed,
          active-projects: new-active,
          completion-rate: new-rate,
          reward-balance: (+ (get reward-balance developer) completion-reward)
        })
      )
    )
    
    ;; Update global completion counter
    (var-set total-completions (+ (var-get total-completions) u1))
    
    (ok true)
  )
)

;; Acknowledge a distraction alert
(define-public (acknowledge-alert (alert-id uint))
  (let
    (
      (developer-address (map-get? developer-addresses { address: tx-sender }))
      (developer-id (get developer-id (unwrap! developer-address err-developer-not-found)))
      (alert (unwrap! (map-get? distraction-alerts { developer-id: developer-id, alert-id: alert-id }) err-developer-not-found))
    )
    ;; Update alert
    (map-set distraction-alerts
      { developer-id: developer-id, alert-id: alert-id }
      (merge alert { acknowledged: true })
    )
    
    (ok true)
  )
)

;; Mark project as abandoned
(define-public (abandon-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (developer-id (get developer-id project))
      (developer (unwrap! (map-get? developers { developer-id: developer-id }) err-developer-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get address developer)) err-unauthorized)
    
    ;; Update project
    (map-set projects
      { project-id: project-id }
      (merge project { is-active: false })
    )
    
    ;; Update developer stats
    (map-set developers
      { developer-id: developer-id }
      (merge developer {
        active-projects: (- (get active-projects developer) u1)
      })
    )
    
    (ok true)
  )
)

;; read only functions

;; Get developer by address
(define-read-only (get-developer-by-address (address principal))
  (match (map-get? developer-addresses { address: address })
    developer-addr
      (ok (map-get? developers { developer-id: (get developer-id developer-addr) }))
    (ok none)
  )
)

;; Get developer details
(define-read-only (get-developer (developer-id uint))
  (ok (map-get? developers { developer-id: developer-id }))
)

;; Get project details
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

;; Get framework details
(define-read-only (get-framework (framework-id uint))
  (ok (map-get? frameworks { framework-id: framework-id }))
)

;; Get developer's projects
(define-read-only (get-developer-projects (developer-id uint))
  (ok (map-get? developer-projects { developer-id: developer-id }))
)

;; Get framework's projects
(define-read-only (get-framework-projects (framework-id uint))
  (ok (map-get? framework-projects { framework-id: framework-id }))
)

;; Get distraction alert
(define-read-only (get-distraction-alert (developer-id uint) (alert-id uint))
  (ok (map-get? distraction-alerts { developer-id: developer-id, alert-id: alert-id }))
)

;; Get developer alert count
(define-read-only (get-developer-alert-count (developer-id uint))
  (ok (map-get? developer-alert-counter { developer-id: developer-id }))
)

;; Check if developer should be alerted
(define-read-only (should-trigger-alert (developer-id uint))
  (match (map-get? developers { developer-id: developer-id })
    developer
      (let
        (
          (incomplete-count (- (get total-projects developer) (get completed-projects developer)))
        )
        (ok (>= incomplete-count distraction-threshold))
      )
    (ok false)
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-developers: (var-get developer-counter),
    total-projects: (var-get project-counter),
    total-frameworks: (var-get framework-counter),
    total-completions: (var-get total-completions),
    total-distractions: (var-get total-distractions)
  })
)

;; Calculate developer focus score (0-100)
(define-read-only (calculate-focus-score (developer-id uint))
  (match (map-get? developers { developer-id: developer-id })
    developer
      (let
        (
          (completion-rate (get completion-rate developer))
          (distraction-penalty (* (get distraction-count developer) u5))
          (focus-score (if (> completion-rate distraction-penalty)
                         (- completion-rate distraction-penalty)
                         u0))
        )
        (ok focus-score)
      )
    err-developer-not-found
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions

;; Check distraction pattern and create alert if needed
(define-private (check-distraction-pattern (developer-id uint))
  (let
    (
      (developer (unwrap! (map-get? developers { developer-id: developer-id }) err-developer-not-found))
      (incomplete-count (- (get total-projects developer) (get completed-projects developer)))
    )
    (if (>= incomplete-count distraction-threshold)
      (let
        (
          (alert-counter (unwrap! (map-get? developer-alert-counter { developer-id: developer-id }) err-developer-not-found))
          (alert-id (+ (get alert-count alert-counter) u1))
        )
        ;; Create distraction alert
        (map-set distraction-alerts
          { developer-id: developer-id, alert-id: alert-id }
          {
            triggered-at: stacks-block-height,
            incomplete-count: incomplete-count,
            new-framework: "Framework",
            acknowledged: false
          }
        )
        
        ;; Update alert counter
        (map-set developer-alert-counter
          { developer-id: developer-id }
          { alert-count: alert-id }
        )
        
        ;; Update developer distraction count
        (map-set developers
          { developer-id: developer-id }
          (merge developer {
            distraction-count: (+ (get distraction-count developer) u1)
          })
        )
        
        ;; Update global distraction counter
        (var-set total-distractions (+ (var-get total-distractions) u1))
        
        (ok true)
      )
      (ok false)
    )
  )
)

