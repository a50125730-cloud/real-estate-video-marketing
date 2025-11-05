(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))

(define-map video-projects
  uint
  {
    property-address: (string-ascii 100),
    client: principal,
    video-type: (string-ascii 50),
    footage-url: (string-ascii 256),
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint)
  }
)

(define-map project-deliverables
  { project-id: uint, deliverable-id: uint }
  {
    title: (string-ascii 100),
    file-url: (string-ascii 256),
    delivered: bool,
    delivery-date: (optional uint)
  }
)

(define-data-var project-counter uint u0)

(define-public (create-video-project 
  (property-address (string-ascii 100))
  (client principal)
  (video-type (string-ascii 50))
  (footage-url (string-ascii 256))
  (created-at uint))
  (let ((project-id (+ (var-get project-counter) u1)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set video-projects project-id {
      property-address: property-address,
      client: client,
      video-type: video-type,
      footage-url: footage-url,
      status: "in-progress",
      created-at: created-at,
      completed-at: none
    })
    (var-set project-counter project-id)
    (ok project-id)
  )
)

(define-public (add-deliverable
  (project-id uint)
  (deliverable-id uint)
  (title (string-ascii 100))
  (file-url (string-ascii 256)))
  (let ((project (unwrap! (map-get? video-projects project-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set project-deliverables
      { project-id: project-id, deliverable-id: deliverable-id }
      { title: title, file-url: file-url, delivered: false, delivery-date: none }
    ))
  )
)

(define-public (mark-deliverable-delivered
  (project-id uint)
  (deliverable-id uint)
  (delivery-date uint))
  (let (
    (deliverable (unwrap! (map-get? project-deliverables { project-id: project-id, deliverable-id: deliverable-id }) err-not-found))
    (project (unwrap! (map-get? video-projects project-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set project-deliverables
      { project-id: project-id, deliverable-id: deliverable-id }
      { 
        title: (get title deliverable),
        file-url: (get file-url deliverable),
        delivered: true,
        delivery-date: (some delivery-date)
      }
    ))
  )
)

(define-public (update-project-status
  (project-id uint)
  (new-status (string-ascii 20))
  (completed-at (optional uint)))
  (let ((project (unwrap! (map-get? video-projects project-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set video-projects project-id
      (merge project { status: new-status, completed-at: completed-at })
    ))
  )
)

(define-read-only (get-project (project-id uint))
  (map-get? video-projects project-id)
)

(define-read-only (get-deliverable (project-id uint) (deliverable-id uint))
  (map-get? project-deliverables { project-id: project-id, deliverable-id: deliverable-id })
)

(define-read-only (get-project-count)
  (ok (var-get project-counter))
)
