
;; title: BrainInterface
;; version: 1.0.0
;; summary: Synthetic assets smart contract for tracking brain-computer interface and neurotechnology development
;; description: This contract manages synthetic assets representing various BCI and neurotechnology projects,
;;              tracking their development progress, milestones, and market valuation.

;; traits
;;

;; token definitions
(define-fungible-token brain-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-INSUFFICIENT-BALANCE (err u104))
(define-constant ERR-INVALID-PROGRESS (err u105))

;; data vars
(define-data-var next-project-id uint u1)
(define-data-var total-market-cap uint u0)

;; data maps
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 64),
    description: (string-ascii 256),
    creator: principal,
    development-stage: uint, ;; 0=concept, 1=prototype, 2=testing, 3=pilot, 4=production
    progress-percentage: uint, ;; 0-100
    total-supply: uint,
    current-price: uint, ;; in microSTX
    created-at: uint,
    last-updated: uint
  }
)

(define-map project-milestones
  { project-id: uint, milestone-id: uint }
  {
    title: (string-ascii 64),
    description: (string-ascii 256),
    target-date: uint,
    completed: bool,
    completion-date: (optional uint)
  }
)

(define-map user-holdings
  { user: principal, project-id: uint }
  { balance: uint }
)

(define-map project-metrics
  { project-id: uint }
  {
    total-holders: uint,
    trading-volume: uint,
    performance-score: uint ;; 0-1000, calculated based on milestones and progress
  }
)

;; public functions

;; Create a new BCI/neurotechnology project
(define-public (create-project (name (string-ascii 64)) (description (string-ascii 256)) (initial-supply uint) (initial-price uint))
  (let
    (
      (project-id (var-get next-project-id))
      (current-block (+ block-height u1))
    )
    (asserts! (> initial-supply u0) ERR-INVALID-AMOUNT)
    (asserts! (> initial-price u0) ERR-INVALID-AMOUNT)

    ;; Create the project
    (map-set projects
      { project-id: project-id }
      {
        name: name,
        description: description,
        creator: tx-sender,
        development-stage: u0,
        progress-percentage: u0,
        total-supply: initial-supply,
        current-price: initial-price,
        created-at: current-block,
        last-updated: current-block
      }
    )

    ;; Initialize project metrics
    (map-set project-metrics
      { project-id: project-id }
      {
        total-holders: u0,
        trading-volume: u0,
        performance-score: u0
      }
    )

    ;; Mint initial tokens to creator
    (try! (ft-mint? brain-token initial-supply tx-sender))

    ;; Set creator's holdings
    (map-set user-holdings
      { user: tx-sender, project-id: project-id }
      { balance: initial-supply }
    )

    ;; Update metrics
    (map-set project-metrics
      { project-id: project-id }
      (merge
        (unwrap-panic (map-get? project-metrics { project-id: project-id }))
        { total-holders: u1 }
      )
    )

    ;; Increment project counter
    (var-set next-project-id (+ project-id u1))

    (ok project-id)
  )
)

;; Update project development progress
(define-public (update-project-progress (project-id uint) (new-stage uint) (new-progress uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-NOT-FOUND))
      (current-block (+ block-height u1))
    )
    (asserts! (is-eq tx-sender (get creator project)) ERR-OWNER-ONLY)
    (asserts! (<= new-stage u4) ERR-INVALID-PROGRESS)
    (asserts! (<= new-progress u100) ERR-INVALID-PROGRESS)

    ;; Update project data
    (map-set projects
      { project-id: project-id }
      (merge project {
        development-stage: new-stage,
        progress-percentage: new-progress,
        last-updated: current-block
      })
    )

    ;; Update performance score based on progress
    (let
      (
        (metrics (unwrap-panic (map-get? project-metrics { project-id: project-id })))
        (new-score (+ (* new-progress u5) (* new-stage u100))) ;; Simple scoring algorithm
      )
      (map-set project-metrics
        { project-id: project-id }
        (merge metrics { performance-score: new-score })
      )
    )

    (ok true)
  )
)

;; Add milestone to a project
(define-public (add-milestone (project-id uint) (milestone-id uint) (title (string-ascii 64)) (description (string-ascii 256)) (target-date uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get creator project)) ERR-OWNER-ONLY)
    (asserts! (is-none (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id })) ERR-ALREADY-EXISTS)

    (map-set project-milestones
      { project-id: project-id, milestone-id: milestone-id }
      {
        title: title,
        description: description,
        target-date: target-date,
        completed: false,
        completion-date: none
      }
    )

    (ok true)
  )
)

;; Complete a milestone
(define-public (complete-milestone (project-id uint) (milestone-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-NOT-FOUND))
      (milestone (unwrap! (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id }) ERR-NOT-FOUND))
      (current-block (+ block-height u1))
    )
    (asserts! (is-eq tx-sender (get creator project)) ERR-OWNER-ONLY)
    (asserts! (not (get completed milestone)) ERR-ALREADY-EXISTS)

    (map-set project-milestones
      { project-id: project-id, milestone-id: milestone-id }
      (merge milestone {
        completed: true,
        completion-date: (some current-block)
      })
    )

    (ok true)
  )
)

;; Trade project tokens (simplified trading mechanism)
(define-public (trade-tokens (project-id uint) (from principal) (to principal) (amount uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-NOT-FOUND))
      (from-balance (default-to u0 (get balance (map-get? user-holdings { user: from, project-id: project-id }))))
      (to-balance (default-to u0 (get balance (map-get? user-holdings { user: to, project-id: project-id }))))
      (metrics (unwrap-panic (map-get? project-metrics { project-id: project-id })))
    )
    (asserts! (is-eq tx-sender from) ERR-OWNER-ONLY)
    (asserts! (>= from-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    ;; Update balances
    (map-set user-holdings
      { user: from, project-id: project-id }
      { balance: (- from-balance amount) }
    )

    (map-set user-holdings
      { user: to, project-id: project-id }
      { balance: (+ to-balance amount) }
    )

    ;; Update trading volume
    (map-set project-metrics
      { project-id: project-id }
      (merge metrics {
        trading-volume: (+ (get trading-volume metrics) amount)
      })
    )

    (ok true)
  )
)

;; Update project token price (market-driven, simplified)
(define-public (update-token-price (project-id uint) (new-price uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY) ;; Only contract owner can update prices
    (asserts! (> new-price u0) ERR-INVALID-AMOUNT)

    (map-set projects
      { project-id: project-id }
      (merge project { current-price: new-price })
    )

    (ok true)
  )
)

;; read only functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get project metrics
(define-read-only (get-project-metrics (project-id uint))
  (map-get? project-metrics { project-id: project-id })
)

;; Get milestone details
(define-read-only (get-milestone (project-id uint) (milestone-id uint))
  (map-get? project-milestones { project-id: project-id, milestone-id: milestone-id })
)

;; Get user holdings for a specific project
(define-read-only (get-user-holdings (user principal) (project-id uint))
  (default-to u0 (get balance (map-get? user-holdings { user: user, project-id: project-id })))
)

;; Get total number of projects
(define-read-only (get-total-projects)
  (- (var-get next-project-id) u1)
)

;; Calculate project market cap
(define-read-only (get-project-market-cap (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (* (get total-supply project) (get current-price project))
    u0
  )
)

;; Get development stage name
(define-read-only (get-stage-name (stage uint))
  (if (is-eq stage u0) "Concept"
    (if (is-eq stage u1) "Prototype"
      (if (is-eq stage u2) "Testing"
        (if (is-eq stage u3) "Pilot"
          (if (is-eq stage u4) "Production"
            "Unknown"
          )
        )
      )
    )
  )
)

;; private functions

;; Calculate performance score (internal function)
(define-private (calculate-performance-score (progress uint) (stage uint) (milestones-completed uint))
  (+ (* progress u5) (* stage u100) (* milestones-completed u50))
)
