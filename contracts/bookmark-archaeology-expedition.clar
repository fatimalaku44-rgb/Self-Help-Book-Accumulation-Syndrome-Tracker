;; Bookmark Archaeology Expedition
;; Excavates bookmarks forever frozen on page 23 of transformational books
;; A comprehensive system for tracking reading progress and confronting our literary abandonment patterns

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-page (err u105))
(define-constant err-book-completed (err u106))

;; Data Variables
(define-data-var total-books-tracked uint u0)
(define-data-var total-abandoned-books uint u0)
(define-data-var global-reading-streak uint u0)
(define-data-var last-global-activity uint u0)

;; Data Maps

;; Book registry with comprehensive tracking
(define-map books
  { book-id: (string-ascii 100) }
  {
    title: (string-ascii 100),
    total-pages: uint,
    current-page: uint,
    owner: principal,
    date-added: uint,
    last-read: uint,
    reading-sessions: uint,
    completion-status: (string-ascii 20),
    abandonment-count: uint,
    category: (string-ascii 50),
    difficulty-level: uint,
    personal-rating: uint
  }
)

;; User reading statistics and achievements
(define-map user-stats
  { user: principal }
  {
    books-added: uint,
    books-completed: uint,
    books-abandoned: uint,
    total-pages-read: uint,
    longest-streak: uint,
    current-streak: uint,
    last-activity: uint,
    achievement-points: uint,
    procrastination-level: uint
  }
)

;; Reading session tracking
(define-map reading-sessions
  { session-id: uint }
  {
    book-id: (string-ascii 100),
    reader: principal,
    start-page: uint,
    end-page: uint,
    session-date: uint,
    duration-minutes: uint,
    bookmark-moved: bool,
    notes: (string-ascii 200)
  }
)

;; Bookmark archaeology findings
(define-map abandoned-bookmarks
  { bookmark-id: uint }
  {
    book-id: (string-ascii 100),
    owner: principal,
    abandoned-page: uint,
    abandonment-date: uint,
    reason: (string-ascii 100),
    resurrection-attempts: uint,
    final-resting-page: uint,
    archaeological-status: (string-ascii 30)
  }
)

;; Achievement system
(define-map achievements
  { achievement-id: (string-ascii 50) }
  {
    name: (string-ascii 100),
    description: (string-ascii 200),
    points: uint,
    rarity: (string-ascii 20),
    unlock-condition: (string-ascii 100)
  }
)

;; User achievements earned
(define-map user-achievements
  { user: principal, achievement-id: (string-ascii 50) }
  {
    earned-date: uint,
    progress-when-earned: uint,
    celebration-level: uint
  }
)

;; Private Functions

;; Calculate reading progress percentage
(define-private (calculate-progress (current-page uint) (total-pages uint))
  (if (> total-pages u0)
    (/ (* current-page u100) total-pages)
    u0
  )
)

;; Determine if book is abandoned (no activity for 30 days)
(define-private (is-book-abandoned (last-read uint))
  (> (- stacks-block-height last-read) u4320) ;; Approximately 30 days in blocks
)

;; Calculate procrastination level based on reading patterns
(define-private (calculate-procrastination-level (books-added uint) (books-completed uint) (books-abandoned uint))
  (if (is-eq books-added u0)
    u0
    (/ (* (+ books-abandoned books-added) u100) (if (> books-added u1) books-added u1))
  )
)

;; Update user statistics after reading activity
(define-private (update-user-stats (user principal) (pages-read uint))
  (let ((current-stats (default-to
    { books-added: u0, books-completed: u0, books-abandoned: u0, total-pages-read: u0,
      longest-streak: u0, current-streak: u0, last-activity: u0, achievement-points: u0,
      procrastination-level: u0 }
    (map-get? user-stats { user: user }))))
    (map-set user-stats { user: user }
      (merge current-stats {
        total-pages-read: (+ (get total-pages-read current-stats) pages-read),
        last-activity: stacks-block-height,
        current-streak: (+ (get current-streak current-stats) u1)
      })
    )
  )
)

;; Public Functions

;; Add a new book to track
(define-public (add-book (book-id (string-ascii 100)) (title (string-ascii 100)) (total-pages uint) (category (string-ascii 50)) (difficulty uint))
  (begin
    (asserts! (> total-pages u0) err-invalid-input)
    (asserts! (<= difficulty u10) err-invalid-input)
    (asserts! (is-none (map-get? books { book-id: book-id })) err-already-exists)
    
    ;; Create book entry
    (map-set books { book-id: book-id }
      {
        title: title,
        total-pages: total-pages,
        current-page: u1,
        owner: tx-sender,
        date-added: stacks-block-height,
        last-read: stacks-block-height,
        reading-sessions: u0,
        completion-status: "in-progress",
        abandonment-count: u0,
        category: category,
        difficulty-level: difficulty,
        personal-rating: u0
      }
    )
    
    ;; Update global statistics
    (var-set total-books-tracked (+ (var-get total-books-tracked) u1))
    
    ;; Update user statistics
    (let ((current-stats (default-to
      { books-added: u0, books-completed: u0, books-abandoned: u0, total-pages-read: u0,
        longest-streak: u0, current-streak: u0, last-activity: u0, achievement-points: u0,
        procrastination-level: u0 }
      (map-get? user-stats { user: tx-sender }))))
      (map-set user-stats { user: tx-sender }
        (merge current-stats {
          books-added: (+ (get books-added current-stats) u1),
          last-activity: stacks-block-height
        })
      )
    )
    
    (ok book-id)
  )
)

;; Update reading progress
(define-public (update-progress (book-id (string-ascii 100)) (new-page uint) (session-duration uint) (notes (string-ascii 200)))
  (let ((book-data (unwrap! (map-get? books { book-id: book-id }) err-not-found)))
    (begin
      (asserts! (is-eq (get owner book-data) tx-sender) err-unauthorized)
      (asserts! (<= new-page (get total-pages book-data)) err-invalid-page)
      (asserts! (> new-page (get current-page book-data)) err-invalid-input)
      (asserts! (not (is-eq (get completion-status book-data) "completed")) err-book-completed)
      
      ;; Record reading session
      (let ((session-id (+ (var-get total-books-tracked) (get reading-sessions book-data))))
        (map-set reading-sessions { session-id: session-id }
          {
            book-id: book-id,
            reader: tx-sender,
            start-page: (get current-page book-data),
            end-page: new-page,
            session-date: stacks-block-height,
            duration-minutes: session-duration,
            bookmark-moved: true,
            notes: notes
          }
        )
      )
      
      ;; Update book progress
      (let ((pages-read (- new-page (get current-page book-data)))
            (completion-status (if (is-eq new-page (get total-pages book-data)) "completed" "in-progress")))
        
        (map-set books { book-id: book-id }
          (merge book-data {
            current-page: new-page,
            last-read: stacks-block-height,
            reading-sessions: (+ (get reading-sessions book-data) u1),
            completion-status: completion-status
          })
        )
        
        ;; Update user statistics
        (update-user-stats tx-sender pages-read)
        
        ;; Update global activity
        (var-set last-global-activity stacks-block-height)
        
        (ok { pages-read: pages-read, completion-status: completion-status })
      )
    )
  )
)

;; Mark book as abandoned and create archaeological record
(define-public (abandon-book (book-id (string-ascii 100)) (reason (string-ascii 100)))
  (let ((book-data (unwrap! (map-get? books { book-id: book-id }) err-not-found)))
    (begin
      (asserts! (is-eq (get owner book-data) tx-sender) err-unauthorized)
      (asserts! (not (is-eq (get completion-status book-data) "completed")) err-book-completed)
      
      ;; Create abandonment record
      (let ((bookmark-id (+ (var-get total-abandoned-books) u1)))
        (map-set abandoned-bookmarks { bookmark-id: bookmark-id }
          {
            book-id: book-id,
            owner: tx-sender,
            abandoned-page: (get current-page book-data),
            abandonment-date: stacks-block-height,
            reason: reason,
            resurrection-attempts: u0,
            final-resting-page: (get current-page book-data),
            archaeological-status: "recently-abandoned"
          }
        )
      )
      
      ;; Update book status
      (map-set books { book-id: book-id }
        (merge book-data {
          completion-status: "abandoned",
          abandonment-count: (+ (get abandonment-count book-data) u1)
        })
      )
      
      ;; Update global abandoned count
      (var-set total-abandoned-books (+ (var-get total-abandoned-books) u1))
      
      ;; Update user abandonment statistics
      (let ((current-stats (unwrap! (map-get? user-stats { user: tx-sender }) err-not-found)))
        (map-set user-stats { user: tx-sender }
          (merge current-stats {
            books-abandoned: (+ (get books-abandoned current-stats) u1),
            procrastination-level: (calculate-procrastination-level
              (get books-added current-stats)
              (get books-completed current-stats)
              (+ (get books-abandoned current-stats) u1)
            )
          })
        )
      )
      
      (ok "Book marked as abandoned and archived for archaeological study")
    )
  )
)

;; Attempt to resurrect an abandoned book
(define-public (resurrect-book (book-id (string-ascii 100)))
  (let ((book-data (unwrap! (map-get? books { book-id: book-id }) err-not-found)))
    (begin
      (asserts! (is-eq (get owner book-data) tx-sender) err-unauthorized)
      (asserts! (is-eq (get completion-status book-data) "abandoned") err-invalid-input)
      
      ;; Update book status
      (map-set books { book-id: book-id }
        (merge book-data {
          completion-status: "resurrected",
          last-read: stacks-block-height
        })
      )
      
      ;; Find and update abandonment record
      ;; This is a simplified approach - in a full implementation, you'd search through abandonment records
      (ok "Book successfully resurrected! Time for a fresh start.")
    )
  )
)

;; Rate completed book
(define-public (rate-book (book-id (string-ascii 100)) (rating uint))
  (let ((book-data (unwrap! (map-get? books { book-id: book-id }) err-not-found)))
    (begin
      (asserts! (is-eq (get owner book-data) tx-sender) err-unauthorized)
      (asserts! (is-eq (get completion-status book-data) "completed") err-invalid-input)
      (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
      
      (map-set books { book-id: book-id }
        (merge book-data { personal-rating: rating })
      )
      
      (ok "Book rating recorded")
    )
  )
)

;; Read-only functions

;; Get book details
(define-read-only (get-book (book-id (string-ascii 100)))
  (map-get? books { book-id: book-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-books-tracked: (var-get total-books-tracked),
    total-abandoned-books: (var-get total-abandoned-books),
    global-reading-streak: (var-get global-reading-streak),
    last-global-activity: (var-get last-global-activity)
  }
)

;; Check if book is abandoned based on time
(define-read-only (check-abandonment-status (book-id (string-ascii 100)))
  (match (map-get? books { book-id: book-id })
    book-data (ok (is-book-abandoned (get last-read book-data)))
    err-not-found
  )
)

;; Get reading progress percentage
(define-read-only (get-reading-progress (book-id (string-ascii 100)))
  (match (map-get? books { book-id: book-id })
    book-data (ok (calculate-progress (get current-page book-data) (get total-pages book-data)))
    err-not-found
  )
)

;; Get abandonment record
(define-read-only (get-abandonment-record (bookmark-id uint))
  (map-get? abandoned-bookmarks { bookmark-id: bookmark-id })
)

;; Get reading session
(define-read-only (get-reading-session (session-id uint))
  (map-get? reading-sessions { session-id: session-id })
)

;; title: bookmark-archaeology-expedition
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

