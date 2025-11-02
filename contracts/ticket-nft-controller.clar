;; Ticket NFT Controller
;; Anti-scalping NFT ticketing system with price caps and transfer restrictions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-sold-out (err u104))
(define-constant err-price-too-high (err u105))
(define-constant err-not-for-sale (err u106))
(define-constant err-invalid-transfer (err u107))

;; Data Variables
(define-data-var event-counter uint u0)
(define-data-var ticket-counter uint u0)

;; Data Maps
(define-map events
  uint
  {
    organizer: principal,
    name: (string-ascii 100),
    venue: (string-ascii 100),
    event-date: uint,
    total-tickets: uint,
    tickets-sold: uint,
    original-price: uint,
    max-resale-price: uint,
    active: bool
  }
)

(define-map tickets
  uint
  {
    event-id: uint,
    owner: principal,
    original-buyer: principal,
    purchase-price: uint,
    for-resale: bool,
    resale-price: uint,
    used: bool
  }
)

(define-map event-tickets
  uint
  (list 1000 uint)
)

(define-map owner-tickets
  principal
  (list 100 uint)
)

;; Read-only functions
(define-read-only (get-event (event-id uint))
  (map-get? events event-id)
)

(define-read-only (get-ticket (ticket-id uint))
  (map-get? tickets ticket-id)
)

(define-read-only (get-event-count)
  (ok (var-get event-counter))
)

(define-read-only (get-ticket-count)
  (ok (var-get ticket-counter))
)

(define-read-only (verify-ticket (ticket-id uint))
  (match (map-get? tickets ticket-id)
    ticket
      (ok {
        valid: (not (get used ticket)),
        owner: (get owner ticket),
        event-id: (get event-id ticket)
      })
    err-not-found
  )
)

;; Public functions
(define-public (create-event
    (name (string-ascii 100))
    (venue (string-ascii 100))
    (event-date uint)
    (total-tickets uint)
    (original-price uint)
    (max-resale-multiplier uint)
  )
  (let
    (
      (event-id (+ (var-get event-counter) u1))
    )
    (map-set events event-id {
      organizer: tx-sender,
      name: name,
      venue: venue,
      event-date: event-date,
      total-tickets: total-tickets,
      tickets-sold: u0,
      original-price: original-price,
      max-resale-price: (* original-price max-resale-multiplier),
      active: true
    })
    (var-set event-counter event-id)
    (ok event-id)
  )
)

(define-public (mint-ticket (event-id uint))
  (let
    (
      (event (unwrap! (map-get? events event-id) err-not-found))
      (ticket-id (+ (var-get ticket-counter) u1))
    )
    (asserts! (get active event) err-not-authorized)
    (asserts! (< (get tickets-sold event) (get total-tickets event)) err-sold-out)
    (map-set tickets ticket-id {
      event-id: event-id,
      owner: tx-sender,
      original-buyer: tx-sender,
      purchase-price: (get original-price event),
      for-resale: false,
      resale-price: u0,
      used: false
    })
    (map-set events event-id
      (merge event { tickets-sold: (+ (get tickets-sold event) u1) })
    )
    (map-set event-tickets event-id
      (unwrap-panic (as-max-len? 
        (append (default-to (list) (map-get? event-tickets event-id)) ticket-id) 
        u1000))
    )
    (map-set owner-tickets tx-sender
      (unwrap-panic (as-max-len? 
        (append (default-to (list) (map-get? owner-tickets tx-sender)) ticket-id) 
        u100))
    )
    (var-set ticket-counter ticket-id)
    (ok ticket-id)
  )
)

(define-public (list-for-resale (ticket-id uint) (price uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets ticket-id) err-not-found))
      (event (unwrap! (map-get? events (get event-id ticket)) err-not-found))
    )
    (asserts! (is-eq (get owner ticket) tx-sender) err-not-authorized)
    (asserts! (<= price (get max-resale-price event)) err-price-too-high)
    (map-set tickets ticket-id
      (merge ticket { for-resale: true, resale-price: price })
    )
    (ok true)
  )
)

(define-public (complete-resale (ticket-id uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets ticket-id) err-not-found))
      (seller (get owner ticket))
    )
    (asserts! (get for-resale ticket) err-not-for-sale)
    (map-set tickets ticket-id
      (merge ticket {
        owner: tx-sender,
        purchase-price: (get resale-price ticket),
        for-resale: false,
        resale-price: u0
      })
    )
    (ok true)
  )
)

(define-public (use-ticket (ticket-id uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets ticket-id) err-not-found))
      (event (unwrap! (map-get? events (get event-id ticket)) err-not-found))
    )
    (asserts! (is-eq (get organizer event) tx-sender) err-not-authorized)
    (asserts! (not (get used ticket)) err-invalid-transfer)
    (map-set tickets ticket-id (merge ticket { used: true }))
    (ok true)
  )
)

(define-public (cancel-listing (ticket-id uint))
  (let
    (
      (ticket (unwrap! (map-get? tickets ticket-id) err-not-found))
    )
    (asserts! (is-eq (get owner ticket) tx-sender) err-not-authorized)
    (map-set tickets ticket-id
      (merge ticket { for-resale: false, resale-price: u0 })
    )
    (ok true)
  )
)

(define-public (deactivate-event (event-id uint))
  (let
    (
      (event (unwrap! (map-get? events event-id) err-not-found))
    )
    (asserts! (is-eq (get organizer event) tx-sender) err-not-authorized)
    (map-set events event-id (merge event { active: false }))
    (ok true)
  )
)
