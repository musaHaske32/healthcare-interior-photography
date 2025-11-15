
(define-constant err-not-found (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-invalid-price (err u102))

(define-data-var photographer-count uint u0)
(define-data-var photo-count uint u0)
(define-data-var gallery-count uint u0)
(define-data-var tour-count uint u0)

(define-map photographers
  { id: uint }
  {
    name: (string-ascii 128),
    principal: principal,
    rating: uint,
    active: bool
  }
)

(define-map photos
  { id: uint }
  {
    photographer-id: uint,
    title: (string-ascii 64),
    location: (string-ascii 128),
    price-usd: uint,
    licensed: bool
  }
)

(define-map galleries
  { id: uint }
  {
    photographer-id: uint,
    facility-name: (string-ascii 128),
    photo-count: uint,
    created-block: uint
  }
)

(define-data-var current-block uint u0)

(define-map virtual-tours
  { id: uint }
  {
    gallery-id: uint,
    url-hash: (string-ascii 64),
    views: uint
  }
)

(define-public (register-photographer (name (string-ascii 128)))
  (let ((id (var-get photographer-count)))
    (map-set photographers { id: id } { name: name, principal: tx-sender, rating: u0, active: true })
    (var-set photographer-count (+ id u1))
    (ok id)
  )
)

(define-public (upload-photo (photographer-id uint) (title (string-ascii 64)) (location (string-ascii 128)) (price uint))
  (let ((id (var-get photo-count)))
    (if (is-some (map-get? photographers { id: photographer-id }))
      (begin
        (map-set photos { id: id } { photographer-id: photographer-id, title: title, location: location, price-usd: price, licensed: false })
        (var-set photo-count (+ id u1))
        (ok id)
      )
      err-not-found
    )
  )
)

(define-public (create-gallery (photographer-id uint) (facility-name (string-ascii 128)))
  (let ((id (var-get gallery-count)))
    (if (is-some (map-get? photographers { id: photographer-id }))
      (begin
        (map-set galleries { id: id } { photographer-id: photographer-id, facility-name: facility-name, photo-count: u0, created-block: u0 })
        (var-set gallery-count (+ id u1))
        (ok id)
      )
      err-not-found
    )
  )
)

(define-public (publish-virtual-tour (gallery-id uint) (url-hash (string-ascii 64)))
  (let ((id (var-get tour-count)))
    (if (is-some (map-get? galleries { id: gallery-id }))
      (begin
        (map-set virtual-tours { id: id } { gallery-id: gallery-id, url-hash: url-hash, views: u0 })
        (var-set tour-count (+ id u1))
        (ok id)
      )
      err-not-found
    )
  )
)

(define-public (license-photo (photo-id uint))
  (let ((photo (map-get? photos { id: photo-id })))
    (if (is-some photo)
      (begin
        (map-set photos { id: photo-id } (merge (unwrap-panic photo) { licensed: true }))
        (ok true)
      )
      err-not-found
    )
  )
)

(define-read-only (get-photographer (id uint))
  (map-get? photographers { id: id })
)

(define-read-only (get-photo (id uint))
  (map-get? photos { id: id })
)

(define-read-only (get-gallery (id uint))
  (map-get? galleries { id: id })
)

(define-read-only (get-virtual-tour (id uint))
  (map-get? virtual-tours { id: id })
)

