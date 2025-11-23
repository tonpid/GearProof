;; title: GearProof
;; version: 1.0.0
;; summary: NFT certificate of authenticity for tools and equipment
;; description: Issues NFTs for tools and equipment, serving as an immutable,
;; on-chain certificate of authenticity and provenance.

;; traits
;; This contract implements SIP-009 NFT standard

;; token definitions
(define-non-fungible-token gear-proof uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-not-authorized (err u104))
(define-constant err-invalid-manufacturer (err u105))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps
;; Equipment metadata stored on-chain
(define-map equipment-data
  uint
  {
    name: (string-ascii 50),
    manufacturer: (string-ascii 50),
    model: (string-ascii 50),
    serial-number: (string-ascii 50),
    manufacture-date: (string-ascii 10),
    category: (string-ascii 30),
    uri: (optional (string-utf8 256))
  }
)

;; Track provenance/ownership history
(define-map provenance-history
  uint
  (list 50 {
    from: principal,
    to: principal,
    block-height: uint,
    timestamp: uint
  })
)

;; Authorized manufacturers who can mint certificates
(define-map authorized-manufacturers principal bool)

;; public functions

;; SIP-009 NFT trait functions
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (is-eq (unwrap! (nft-get-owner? gear-proof token-id) err-token-not-found) sender) err-not-token-owner)
    (try! (nft-transfer? gear-proof token-id sender recipient))
    (try! (record-transfer token-id sender recipient))
    (ok true)
  )
)

(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (get uri (unwrap! (map-get? equipment-data token-id) err-token-not-found)))
)

(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? gear-proof token-id))
)

;; Mint a new equipment certificate
(define-public (mint-certificate
  (recipient principal)
  (name (string-ascii 50))
  (manufacturer (string-ascii 50))
  (model (string-ascii 50))
  (serial-number (string-ascii 50))
  (manufacture-date (string-ascii 10))
  (category (string-ascii 30))
  (uri (optional (string-utf8 256)))
)
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    ;; Only authorized manufacturers or contract owner can mint
    (asserts! (or (is-eq tx-sender contract-owner)
                  (default-to false (map-get? authorized-manufacturers tx-sender)))
              err-not-authorized)

    ;; Mint the NFT
    (try! (nft-mint? gear-proof token-id recipient))

    ;; Store equipment metadata
    (map-set equipment-data token-id {
      name: name,
      manufacturer: manufacturer,
      model: model,
      serial-number: serial-number,
      manufacture-date: manufacture-date,
      category: category,
      uri: uri
    })

    ;; Initialize provenance record
    (map-set provenance-history token-id (list {
      from: tx-sender,
      to: recipient,
      block-height: stacks-block-height,
      timestamp: burn-block-height
    }))

    ;; Update last token ID
    (var-set last-token-id token-id)

    (ok token-id)
  )
)

;; Authorize a manufacturer to mint certificates
(define-public (authorize-manufacturer (manufacturer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-manufacturers manufacturer true))
  )
)

;; Revoke manufacturer authorization
(define-public (revoke-manufacturer (manufacturer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete authorized-manufacturers manufacturer))
  )
)

;; Burn a certificate (only owner can burn)
(define-public (burn (token-id uint))
  (let
    (
      (owner (unwrap! (nft-get-owner? gear-proof token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (try! (nft-burn? gear-proof token-id owner))
    (ok true)
  )
)

;; read only functions

;; Get equipment metadata
(define-read-only (get-equipment-data (token-id uint))
  (ok (map-get? equipment-data token-id))
)

;; Get provenance history
(define-read-only (get-provenance-history (token-id uint))
  (ok (map-get? provenance-history token-id))
)

;; Check if address is authorized manufacturer
(define-read-only (is-authorized-manufacturer (manufacturer principal))
  (default-to false (map-get? authorized-manufacturers manufacturer))
)

;; Get complete certificate information
(define-read-only (get-certificate-info (token-id uint))
  (ok {
    owner: (nft-get-owner? gear-proof token-id),
    data: (map-get? equipment-data token-id),
    history: (map-get? provenance-history token-id)
  })
)

;; private functions

;; Record ownership transfer in provenance history
(define-private (record-transfer (token-id uint) (sender principal) (recipient principal))
  (let
    (
      (current-history (default-to (list) (map-get? provenance-history token-id)))
      (new-entry {
        from: sender,
        to: recipient,
        block-height: stacks-block-height,
        timestamp: burn-block-height
      })
    )
    (ok (map-set provenance-history token-id (unwrap! (as-max-len? (append current-history new-entry) u50) err-token-not-found)))
  )
)
