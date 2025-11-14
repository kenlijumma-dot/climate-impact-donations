;; Climate Impact Donations Smart Contract
;; A transparent platform for tracking climate project donations and measurable environmental impact

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-project-inactive (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-already-verified (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-milestone-not-found (err u108))
(define-constant err-already-completed (err u109))
(define-constant err-invalid-percentage (err u110))
(define-constant err-transfer-failed (err u111))
(define-constant err-already-refunded (err u112))

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var donation-counter uint u0)
(define-data-var report-counter uint u0)
(define-data-var milestone-counter uint u0)
(define-data-var total-donations uint u0)
(define-data-var total-co2-reduced uint u0)
(define-data-var total-trees-planted uint u0)

;; Project status types
(define-constant status-active u1)
(define-constant status-completed u2)
(define-constant status-cancelled u3)
(define-constant status-suspended u4)

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    funding-goal: uint,
    amount-raised: uint,
    status: uint,
    created-at: uint,
    deadline: uint,
    category: (string-ascii 50),
    location: (string-ascii 100),
    verified: bool,
    completion-percentage: uint
  }
)

(define-map donations
  { donation-id: uint }
  {
    donor: principal,
    project-id: uint,
    amount: uint,
    timestamp: uint,
    refunded: bool,
    message: (string-ascii 200)
  }
)

(define-map donor-project-total
  { donor: principal, project-id: uint }
  { total-donated: uint }
)

(define-map impact-reports
  { report-id: uint }
  {
    project-id: uint,
    co2-reduced: uint,
    trees-planted: uint,
    energy-generated: uint,
    water-saved: uint,
    report-date: uint,
    verified: bool,
    verifier: (optional principal),
    notes: (string-ascii 300)
  }
)

(define-map project-milestones
  { milestone-id: uint }
  {
    project-id: uint,
    description: (string-ascii 200),
    target-percentage: uint,
    release-percentage: uint,
    completed: bool,
    completion-date: (optional uint),
    verified-by: (optional principal)
  }
)

(define-map project-reports-count
  { project-id: uint }
  { count: uint }
)

(define-map project-milestones-count
  { project-id: uint }
  { count: uint }
)

(define-map project-donors-count
  { project-id: uint }
  { count: uint }
)

;; Private Functions
(define-private (is-project-owner (project-id uint) (caller principal))
  (match (map-get? projects { project-id: project-id })
    project (is-eq (get owner project) caller)
    false
  )
)

(define-private (is-project-active (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (is-eq (get status project) status-active)
    false
  )
)

(define-private (increment-donors-count (project-id uint))
  (let
    (
      (current-count (default-to { count: u0 } (map-get? project-donors-count { project-id: project-id })))
    )
    (map-set project-donors-count
      { project-id: project-id }
      { count: (+ (get count current-count) u1) }
    )
  )
)

;; Public Functions

;; Create a new climate project
(define-public (create-project 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (funding-goal uint)
    (deadline uint)
    (category (string-ascii 50))
    (location (string-ascii 100))
  )
  (let
    (
      (project-id (+ (var-get project-counter) u1))
    )
    (asserts! (> funding-goal u0) err-invalid-amount)
    (asserts! (> deadline burn-block-height) err-invalid-status)
    
    (map-set projects
      { project-id: project-id }
      {
        owner: tx-sender,
        title: title,
        description: description,
        funding-goal: funding-goal,
        amount-raised: u0,
        status: status-active,
        created-at: burn-block-height,
        deadline: deadline,
        category: category,
        location: location,
        verified: false,
        completion-percentage: u0
      }
    )
    
    (var-set project-counter project-id)
    (ok project-id)
  )
)

;; Make a donation to a project
(define-public (donate (project-id uint) (amount uint) (message (string-ascii 200)))
  (let
    (
      (donation-id (+ (var-get donation-counter) u1))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (current-donor-total (default-to { total-donated: u0 } 
        (map-get? donor-project-total { donor: tx-sender, project-id: project-id })))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-eq (get status project) status-active) err-project-inactive)
    (asserts! (<= burn-block-height (get deadline project)) err-invalid-status)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (map-set donations
      { donation-id: donation-id }
      {
        donor: tx-sender,
        project-id: project-id,
        amount: amount,
        timestamp: burn-block-height,
        refunded: false,
        message: message
      }
    )
    
    (map-set projects
      { project-id: project-id }
      (merge project { amount-raised: (+ (get amount-raised project) amount) })
    )
    
    (map-set donor-project-total
      { donor: tx-sender, project-id: project-id }
      { total-donated: (+ (get total-donated current-donor-total) amount) }
    )
    
    (if (is-eq (get total-donated current-donor-total) u0)
      (increment-donors-count project-id)
      true
    )
    
    (var-set donation-counter donation-id)
    (var-set total-donations (+ (var-get total-donations) amount))
    (ok donation-id)
  )
)

;; Submit an impact report for a project
(define-public (submit-impact-report
    (project-id uint)
    (co2-reduced uint)
    (trees-planted uint)
    (energy-generated uint)
    (water-saved uint)
    (notes (string-ascii 300))
  )
  (let
    (
      (report-id (+ (var-get report-counter) u1))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (current-count (default-to { count: u0 } (map-get? project-reports-count { project-id: project-id })))
    )
    (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
    
    (map-set impact-reports
      { report-id: report-id }
      {
        project-id: project-id,
        co2-reduced: co2-reduced,
        trees-planted: trees-planted,
        energy-generated: energy-generated,
        water-saved: water-saved,
        report-date: burn-block-height,
        verified: false,
        verifier: none,
        notes: notes
      }
    )
    
    (map-set project-reports-count
      { project-id: project-id }
      { count: (+ (get count current-count) u1) }
    )
    
    (var-set report-counter report-id)
    (ok report-id)
  )
)

;; Verify an impact report (contract owner only)
(define-public (verify-impact-report (report-id uint))
  (let
    (
      (report (unwrap! (map-get? impact-reports { report-id: report-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get verified report)) err-already-verified)
    
    (map-set impact-reports
      { report-id: report-id }
      (merge report { 
        verified: true,
        verifier: (some tx-sender)
      })
    )
    
    (var-set total-co2-reduced (+ (var-get total-co2-reduced) (get co2-reduced report)))
    (var-set total-trees-planted (+ (var-get total-trees-planted) (get trees-planted report)))
    (ok true)
  )
)

;; Create a milestone for a project
(define-public (create-milestone
    (project-id uint)
    (description (string-ascii 200))
    (target-percentage uint)
    (release-percentage uint)
  )
  (let
    (
      (milestone-id (+ (var-get milestone-counter) u1))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (current-count (default-to { count: u0 } (map-get? project-milestones-count { project-id: project-id })))
    )
    (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
    (asserts! (<= target-percentage u100) err-invalid-percentage)
    (asserts! (<= release-percentage u100) err-invalid-percentage)
    
    (map-set project-milestones
      { milestone-id: milestone-id }
      {
        project-id: project-id,
        description: description,
        target-percentage: target-percentage,
        release-percentage: release-percentage,
        completed: false,
        completion-date: none,
        verified-by: none
      }
    )
    
    (map-set project-milestones-count
      { project-id: project-id }
      { count: (+ (get count current-count) u1) }
    )
    
    (var-set milestone-counter milestone-id)
    (ok milestone-id)
  )
)

;; Complete a milestone and release funds
(define-public (complete-milestone (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? project-milestones { milestone-id: milestone-id }) err-milestone-not-found))
      (project (unwrap! (map-get? projects { project-id: (get project-id milestone) }) err-not-found))
      (release-amount (/ (* (get amount-raised project) (get release-percentage milestone)) u100))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get completed milestone)) err-already-completed)
    (asserts! (>= (get completion-percentage project) (get target-percentage milestone)) err-invalid-status)
    
    (try! (as-contract (stx-transfer? release-amount tx-sender (get owner project))))
    
    (map-set project-milestones
      { milestone-id: milestone-id }
      (merge milestone {
        completed: true,
        completion-date: (some burn-block-height),
        verified-by: (some tx-sender)
      })
    )
    
    (ok release-amount)
  )
)

;; Update project completion percentage
(define-public (update-project-completion (project-id uint) (percentage uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
    (asserts! (<= percentage u100) err-invalid-percentage)
    
    (map-set projects
      { project-id: project-id }
      (merge project { completion-percentage: percentage })
    )
    (ok true)
  )
)

;; Mark project as completed
(define-public (complete-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
    (asserts! (is-eq (get status project) status-active) err-invalid-status)
    
    (map-set projects
      { project-id: project-id }
      (merge project { 
        status: status-completed,
        completion-percentage: u100
      })
    )
    (ok true)
  )
)

;; Cancel a project and enable refunds
(define-public (cancel-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
    (asserts! (is-eq (get status project) status-active) err-invalid-status)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-cancelled })
    )
    (ok true)
  )
)

;; Request refund for a cancelled project
(define-public (request-refund (donation-id uint))
  (let
    (
      (donation (unwrap! (map-get? donations { donation-id: donation-id }) err-not-found))
      (project (unwrap! (map-get? projects { project-id: (get project-id donation) }) err-not-found))
    )
    (asserts! (is-eq (get donor donation) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status project) status-cancelled) err-invalid-status)
    (asserts! (not (get refunded donation)) err-already-refunded)
    
    (try! (as-contract (stx-transfer? (get amount donation) tx-sender (get donor donation))))
    
    (map-set donations
      { donation-id: donation-id }
      (merge donation { refunded: true })
    )
    
    (ok (get amount donation))
  )
)

;; Verify a project (contract owner only)
(define-public (verify-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set projects
      { project-id: project-id }
      (merge project { verified: true })
    )
    (ok true)
  )
)

;; Withdraw funds for completed milestones
(define-public (withdraw-project-funds (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
    (asserts! (get verified project) err-unauthorized)
    (asserts! (<= amount (get amount-raised project)) err-insufficient-funds)
    
    (try! (as-contract (stx-transfer? amount tx-sender (get owner project))))
    (ok amount)
  )
)

;; Read-only functions

(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-donation (donation-id uint))
  (map-get? donations { donation-id: donation-id })
)

(define-read-only (get-impact-report (report-id uint))
  (map-get? impact-reports { report-id: report-id })
)

(define-read-only (get-milestone (milestone-id uint))
  (map-get? project-milestones { milestone-id: milestone-id })
)

(define-read-only (get-donor-project-total (donor principal) (project-id uint))
  (default-to { total-donated: u0 }
    (map-get? donor-project-total { donor: donor, project-id: project-id })
  )
)

(define-read-only (get-project-reports-count (project-id uint))
  (default-to { count: u0 }
    (map-get? project-reports-count { project-id: project-id })
  )
)

(define-read-only (get-project-milestones-count (project-id uint))
  (default-to { count: u0 }
    (map-get? project-milestones-count { project-id: project-id })
  )
)

(define-read-only (get-project-donors-count (project-id uint))
  (default-to { count: u0 }
    (map-get? project-donors-count { project-id: project-id })
  )
)

(define-read-only (get-project-counter)
  (var-get project-counter)
)

(define-read-only (get-donation-counter)
  (var-get donation-counter)
)

(define-read-only (get-report-counter)
  (var-get report-counter)
)

(define-read-only (get-milestone-counter)
  (var-get milestone-counter)
)

(define-read-only (get-total-donations)
  (var-get total-donations)
)

(define-read-only (get-total-co2-reduced)
  (var-get total-co2-reduced)
)

(define-read-only (get-total-trees-planted)
  (var-get total-trees-planted)
)

(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-verified-project (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (get verified project)
    false
  )
)

;; title: climate-donations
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

