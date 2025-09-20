
;; title: ScholarReview
;; version: 1.0.0
;; summary: Decentralized peer evaluation platform for academic paper acceptance and journal decisions
;; description: A smart contract that manages the submission, review, and evaluation process for academic papers

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PAPER-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-REVIEWED (err u102))
(define-constant ERR-INVALID-SCORE (err u103))
(define-constant ERR-PAPER-ALREADY-EXISTS (err u104))
(define-constant ERR-INSUFFICIENT-REVIEWS (err u105))
(define-constant ERR-REVIEW-PERIOD-ENDED (err u106))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MIN-REVIEWS u3)
(define-constant REVIEW-PERIOD u144) ;; ~24 hours in blocks (10 min blocks)

;; Data variables
(define-data-var next-paper-id uint u1)
(define-data-var next-review-id uint u1)

;; Paper status enum
(define-constant STATUS-SUBMITTED u0)
(define-constant STATUS-UNDER-REVIEW u1)
(define-constant STATUS-ACCEPTED u2)
(define-constant STATUS-REJECTED u3)

;; Data maps
(define-map papers
  { paper-id: uint }
  {
    author: principal,
    title: (string-ascii 256),
    abstract: (string-ascii 1024),
    submission-block: uint,
    status: uint,
    total-score: uint,
    review-count: uint
  }
)

(define-map reviews
  { review-id: uint }
  {
    paper-id: uint,
    reviewer: principal,
    score: uint, ;; 1-10 scale
    comments: (string-ascii 512),
    review-block: uint
  }
)

(define-map paper-reviews
  { paper-id: uint, reviewer: principal }
  { review-id: uint }
)

(define-map authorized-reviewers
  { reviewer: principal }
  { authorized: bool }
)

;; Public functions

;; Submit a new paper for review
(define-public (submit-paper (title (string-ascii 256)) (abstract (string-ascii 1024)))
  (let
    (
      (paper-id (var-get next-paper-id))
    )
    (asserts! (> (len title) u0) ERR-NOT-AUTHORIZED)
    (asserts! (> (len abstract) u0) ERR-NOT-AUTHORIZED)

    (map-set papers
      { paper-id: paper-id }
      {
        author: tx-sender,
        title: title,
        abstract: abstract,
        submission-block: block-height,
        status: STATUS-SUBMITTED,
        total-score: u0,
        review-count: u0
      }
    )

    (var-set next-paper-id (+ paper-id u1))
    (ok paper-id)
  )
)

;; Authorize a reviewer (only contract owner can do this)
(define-public (authorize-reviewer (reviewer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-reviewers { reviewer: reviewer } { authorized: true })
    (ok true)
  )
)

;; Submit a review for a paper
(define-public (submit-review (paper-id uint) (score uint) (comments (string-ascii 512)))
  (let
    (
      (paper (unwrap! (map-get? papers { paper-id: paper-id }) ERR-PAPER-NOT-FOUND))
      (reviewer-authorized (default-to false (get authorized (map-get? authorized-reviewers { reviewer: tx-sender }))))
      (existing-review (map-get? paper-reviews { paper-id: paper-id, reviewer: tx-sender }))
      (review-id (var-get next-review-id))
      (submission-block (get submission-block paper))
    )
    ;; Validate inputs
    (asserts! reviewer-authorized ERR-NOT-AUTHORIZED)
    (asserts! (is-none existing-review) ERR-ALREADY-REVIEWED)
    (asserts! (and (>= score u1) (<= score u10)) ERR-INVALID-SCORE)
    (asserts! (<= block-height (+ submission-block REVIEW-PERIOD)) ERR-REVIEW-PERIOD-ENDED)

    ;; Create the review
    (map-set reviews
      { review-id: review-id }
      {
        paper-id: paper-id,
        reviewer: tx-sender,
        score: score,
        comments: comments,
        review-block: block-height
      }
    )

    ;; Link paper and reviewer
    (map-set paper-reviews
      { paper-id: paper-id, reviewer: tx-sender }
      { review-id: review-id }
    )

    ;; Update paper statistics
    (let
      (
        (new-total-score (+ (get total-score paper) score))
        (new-review-count (+ (get review-count paper) u1))
        (new-status (if (>= new-review-count MIN-REVIEWS)
                      (if (>= (/ new-total-score new-review-count) u6)
                        STATUS-ACCEPTED
                        STATUS-REJECTED)
                      STATUS-UNDER-REVIEW))
      )
      (map-set papers
        { paper-id: paper-id }
        (merge paper {
          total-score: new-total-score,
          review-count: new-review-count,
          status: new-status
        })
      )
    )

    (var-set next-review-id (+ review-id u1))
    (ok review-id)
  )
)

;; Read-only functions

;; Get paper details
(define-read-only (get-paper (paper-id uint))
  (map-get? papers { paper-id: paper-id })
)

;; Get review details
(define-read-only (get-review (review-id uint))
  (map-get? reviews { review-id: review-id })
)

;; Get paper's average score
(define-read-only (get-paper-average-score (paper-id uint))
  (match (map-get? papers { paper-id: paper-id })
    paper
    (if (> (get review-count paper) u0)
      (ok (/ (get total-score paper) (get review-count paper)))
      (ok u0))
    ERR-PAPER-NOT-FOUND
  )
)

;; Check if a reviewer is authorized
(define-read-only (is-reviewer-authorized (reviewer principal))
  (default-to false (get authorized (map-get? authorized-reviewers { reviewer: reviewer })))
)

;; Get review by paper and reviewer
(define-read-only (get-paper-review (paper-id uint) (reviewer principal))
  (match (map-get? paper-reviews { paper-id: paper-id, reviewer: reviewer })
    paper-review-link
    (map-get? reviews { review-id: (get review-id paper-review-link) })
    none
  )
)

;; Get current paper ID counter
(define-read-only (get-next-paper-id)
  (var-get next-paper-id)
)

;; Get current review ID counter
(define-read-only (get-next-review-id)
  (var-get next-review-id)
)

;; Check if paper review period is still active
(define-read-only (is-review-period-active (paper-id uint))
  (match (map-get? papers { paper-id: paper-id })
    paper
    (<= block-height (+ (get submission-block paper) REVIEW-PERIOD))
    false
  )
)
