;; Budget Tracker Smart Contract
;; Records public expenditures, tracks project spending, enables citizen oversight, and ensures accountability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-status (err u105))

;; Expenditure categories
(define-constant category-personnel u1)
(define-constant category-operations u2)
(define-constant category-capital u3)
(define-constant category-services u4)
(define-constant category-grants u5)

;; Project status
(define-constant status-proposed u1)
(define-constant status-approved u2)
(define-constant status-in-progress u3)
(define-constant status-completed u4)
(define-constant status-on-hold u5)
(define-constant status-cancelled u6)

;; Data Variables
(define-data-var expenditure-nonce uint u0)
(define-data-var project-nonce uint u0)
(define-data-var department-nonce uint u0)

;; Data Maps

;; Departments
(define-map departments
  { department-id: uint }
  {
    name: (string-ascii 100),
    budget-allocated: uint,
    budget-spent: uint,
    created-at: uint,
    active: bool
  }
)

;; Expenditure records
(define-map expenditures
  { expenditure-id: uint }
  {
    department-id: uint,
    category: uint,
    amount: uint,
    vendor: (string-ascii 100),
    description: (string-ascii 200),
    project-id: (optional uint),
    approved-by: principal,
    recorded-at: uint,
    fiscal-year: uint
  }
)

;; Project records
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 100),
    department-id: uint,
    budget-allocated: uint,
    budget-spent: uint,
    status: uint,
    start-date: uint,
    end-date: (optional uint),
    contractor: (string-ascii 100),
    description: (string-ascii 300)
  }
)

;; Department expenditures index
(define-map department-expenditures
  { department-id: uint, expenditure-index: uint }
  { expenditure-id: uint }
)

;; Department expenditure count
(define-map department-expenditure-count
  { department-id: uint }
  { count: uint }
)

;; Project expenditures index
(define-map project-expenditures
  { project-id: uint, expenditure-index: uint }
  { expenditure-id: uint }
)

;; Project expenditure count
(define-map project-expenditure-count
  { project-id: uint }
  { count: uint }
)

;; Vendor total spending
(define-map vendor-totals
  { vendor: (string-ascii 100) }
  { total-amount: uint, transaction-count: uint }
)

;; Public Functions

;; Create a new department
(define-public (create-department (name (string-ascii 100)) (budget-allocated uint))
  (let
    (
      (new-dept-id (+ (var-get department-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-amount)
    
    (map-set departments
      { department-id: new-dept-id }
      {
        name: name,
        budget-allocated: budget-allocated,
        budget-spent: u0,
        created-at: block-height,
        active: true
      }
    )
    
    (var-set department-nonce new-dept-id)
    (ok new-dept-id)
  )
)

;; Record an expenditure
(define-public (record-expenditure
    (department-id uint)
    (category uint)
    (amount uint)
    (vendor (string-ascii 100))
    (description (string-ascii 200))
    (project-id (optional uint))
    (fiscal-year uint))
  (let
    (
      (department (unwrap! (map-get? departments { department-id: department-id }) err-not-found))
      (new-exp-id (+ (var-get expenditure-nonce) u1))
      (dept-exp-count (default-to u0 (get count (map-get? department-expenditure-count { department-id: department-id }))))
      (vendor-stats (default-to { total-amount: u0, transaction-count: u0 } (map-get? vendor-totals { vendor: vendor })))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (and (>= category category-personnel) (<= category category-grants)) err-invalid-status)
    (asserts! (get active department) err-unauthorized)
    
    ;; Verify project exists if provided
    (match project-id
      proj-id (begin
        (unwrap! (map-get? projects { project-id: proj-id }) err-not-found)
        (let
          (
            (project (unwrap-panic (map-get? projects { project-id: proj-id })))
            (proj-exp-count (default-to u0 (get count (map-get? project-expenditure-count { project-id: proj-id }))))
          )
          ;; Update project spending
          (map-set projects
            { project-id: proj-id }
            (merge project { budget-spent: (+ (get budget-spent project) amount) })
          )
          ;; Link to project
          (map-set project-expenditures
            { project-id: proj-id, expenditure-index: proj-exp-count }
            { expenditure-id: new-exp-id }
          )
          (map-set project-expenditure-count
            { project-id: proj-id }
            { count: (+ proj-exp-count u1) }
          )
        )
      )
      true
    )
    
    ;; Create expenditure record
    (map-set expenditures
      { expenditure-id: new-exp-id }
      {
        department-id: department-id,
        category: category,
        amount: amount,
        vendor: vendor,
        description: description,
        project-id: project-id,
        approved-by: tx-sender,
        recorded-at: block-height,
        fiscal-year: fiscal-year
      }
    )
    
    ;; Update department spending
    (map-set departments
      { department-id: department-id }
      (merge department { budget-spent: (+ (get budget-spent department) amount) })
    )
    
    ;; Link to department
    (map-set department-expenditures
      { department-id: department-id, expenditure-index: dept-exp-count }
      { expenditure-id: new-exp-id }
    )
    
    (map-set department-expenditure-count
      { department-id: department-id }
      { count: (+ dept-exp-count u1) }
    )
    
    ;; Update vendor totals
    (map-set vendor-totals
      { vendor: vendor }
      {
        total-amount: (+ (get total-amount vendor-stats) amount),
        transaction-count: (+ (get transaction-count vendor-stats) u1)
      }
    )
    
    (var-set expenditure-nonce new-exp-id)
    (ok new-exp-id)
  )
)

;; Create a new project
(define-public (create-project
    (name (string-ascii 100))
    (department-id uint)
    (budget-allocated uint)
    (start-date uint)
    (contractor (string-ascii 100))
    (description (string-ascii 300)))
  (let
    (
      (new-proj-id (+ (var-get project-nonce) u1))
      (department (unwrap! (map-get? departments { department-id: department-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-amount)
    (asserts! (get active department) err-unauthorized)
    
    (map-set projects
      { project-id: new-proj-id }
      {
        name: name,
        department-id: department-id,
        budget-allocated: budget-allocated,
        budget-spent: u0,
        status: status-approved,
        start-date: start-date,
        end-date: none,
        contractor: contractor,
        description: description
      }
    )
    
    (var-set project-nonce new-proj-id)
    (ok new-proj-id)
  )
)

;; Update project status
(define-public (update-project-status (project-id uint) (new-status uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= new-status status-proposed) (<= new-status status-cancelled)) err-invalid-status)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: new-status })
    )
    (ok true)
  )
)

;; Complete a project
(define-public (complete-project (project-id uint) (end-date uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set projects
      { project-id: project-id }
      (merge project {
        status: status-completed,
        end-date: (some end-date)
      })
    )
    (ok true)
  )
)

;; Update department budget
(define-public (update-department-budget (department-id uint) (new-budget uint))
  (let
    (
      (department (unwrap! (map-get? departments { department-id: department-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set departments
      { department-id: department-id }
      (merge department { budget-allocated: new-budget })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get department info
(define-read-only (get-department-info (department-id uint))
  (map-get? departments { department-id: department-id })
)

;; Get expenditure info
(define-read-only (get-expenditure-info (expenditure-id uint))
  (map-get? expenditures { expenditure-id: expenditure-id })
)

;; Get project info
(define-read-only (get-project-info (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get department expenditure count
(define-read-only (get-department-expenditure-count (department-id uint))
  (default-to u0 (get count (map-get? department-expenditure-count { department-id: department-id })))
)

;; Get department expenditure by index
(define-read-only (get-department-expenditure-by-index (department-id uint) (index uint))
  (match (map-get? department-expenditures { department-id: department-id, expenditure-index: index })
    exp-ref (map-get? expenditures { expenditure-id: (get expenditure-id exp-ref) })
    none
  )
)

;; Get project expenditure count
(define-read-only (get-project-expenditure-count (project-id uint))
  (default-to u0 (get count (map-get? project-expenditure-count { project-id: project-id })))
)

;; Get project expenditure by index
(define-read-only (get-project-expenditure-by-index (project-id uint) (index uint))
  (match (map-get? project-expenditures { project-id: project-id, expenditure-index: index })
    exp-ref (map-get? expenditures { expenditure-id: (get expenditure-id exp-ref) })
    none
  )
)

;; Get vendor totals
(define-read-only (get-vendor-totals (vendor (string-ascii 100)))
  (map-get? vendor-totals { vendor: vendor })
)

;; Get department budget utilization
(define-read-only (get-department-utilization (department-id uint))
  (match (map-get? departments { department-id: department-id })
    dept (ok {
      allocated: (get budget-allocated dept),
      spent: (get budget-spent dept),
      remaining: (- (get budget-allocated dept) (get budget-spent dept)),
      utilization-rate: (if (> (get budget-allocated dept) u0)
        (/ (* (get budget-spent dept) u100) (get budget-allocated dept))
        u0)
    })
    err-not-found
  )
)

;; Get project budget status
(define-read-only (get-project-budget-status (project-id uint))
  (match (map-get? projects { project-id: project-id })
    proj (ok {
      allocated: (get budget-allocated proj),
      spent: (get budget-spent proj),
      remaining: (- (get budget-allocated proj) (get budget-spent proj)),
      over-budget: (> (get budget-spent proj) (get budget-allocated proj))
    })
    err-not-found
  )
)

;; Get current nonces
(define-read-only (get-expenditure-nonce)
  (var-get expenditure-nonce)
)

(define-read-only (get-project-nonce)
  (var-get project-nonce)
)

(define-read-only (get-department-nonce)
  (var-get department-nonce)
)


;; title: budget-tracker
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

