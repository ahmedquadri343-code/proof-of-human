;; Proof of Humanity System
;; Verify and reward unique human participants in the ecosystem

(define-trait humanity-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 10) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-utf8 256)) uint))
  )
)

(define-constant REGISTRY_ADMIN tx-sender)
(define-constant ERR_ACCESS_DENIED (err u500))
(define-constant ERR_BALANCE_LOW (err u501))
(define-constant ERR_INVALID_VALUE (err u502))
(define-constant ERR_REGISTRY_FROZEN (err u503))
(define-constant ERR_VERIFIER_LISTED (err u504))
(define-constant ERR_NO_VERIFIER (err u505))
(define-constant ERR_PRINCIPAL_INVALID (err u506))
(define-constant ERR_PROOF_SUBMITTED (err u507))

(define-fungible-token humanity-credits u3000000000000000)

(define-data-var registry-title (string-ascii 32) "HumanityCredits")
(define-data-var credit-symbol (string-ascii 10) "HUMAN")
(define-data-var credit-decimals uint u6)
(define-data-var registry-uri (optional (string-utf8 256)) none)
(define-data-var verification-open bool true)

(define-map identity-verifiers principal bool)
(define-map verification-proofs 
  { proof-hash: (buff 32), verification-method: uint }
  { 
    applicant: principal,
    attestation-data: (buff 64),
    credit-allocation: uint,
    submitted-at: uint,
    approved: bool
  }
)

(define-map credit-distributions
  { distribution-hash: (buff 32), distribution-round: uint }
  {
    human: principal,
    allocated-credits: uint,
    submitted-at: uint,
    released: bool
  }
)

(define-data-var proof-sequence uint u0)

(define-private (validate-participant (user principal))
  (not (is-eq user (as-contract tx-sender)))
)

(define-read-only (get-name)
  (ok (var-get registry-title))
)

(define-read-only (get-symbol)
  (ok (var-get credit-symbol))
)

(define-read-only (get-decimals)
  (ok (var-get credit-decimals))
)

(define-read-only (get-balance (account principal))
  (ok (ft-get-balance humanity-credits account))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply humanity-credits))
)

(define-read-only (get-token-uri)
  (ok (var-get registry-uri))
)

(define-read-only (is-verifier (verifier principal))
  (default-to false (map-get? identity-verifiers verifier))
)

(define-read-only (verification-status)
  (ok (var-get verification-open))
)

(define-read-only (get-proof (proof-hash (buff 32)) (verification-method uint))
  (map-get? verification-proofs { proof-hash: proof-hash, verification-method: verification-method })
)

(define-read-only (get-distribution (distribution-hash (buff 32)) (distribution-round uint))
  (map-get? credit-distributions { distribution-hash: distribution-hash, distribution-round: distribution-round })
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) ERR_ACCESS_DENIED)
    (asserts! (> amount u0) ERR_INVALID_VALUE)
    (asserts! (validate-participant recipient) ERR_PRINCIPAL_INVALID)
    (try! (ft-transfer? humanity-credits amount sender recipient))
    (match memo data (print data) 0x)
    (ok true)
  )
)

(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender REGISTRY_ADMIN) ERR_ACCESS_DENIED)
    (asserts! (> amount u0) ERR_INVALID_VALUE)
    (asserts! (validate-participant recipient) ERR_PRINCIPAL_INVALID)
    (ft-mint? humanity-credits amount recipient)
  )
)

(define-public (burn (amount uint) (owner principal))
  (begin
    (asserts! (or (is-eq tx-sender owner) (is-eq tx-sender REGISTRY_ADMIN)) ERR_ACCESS_DENIED)
    (asserts! (> amount u0) ERR_INVALID_VALUE)
    (ft-burn? humanity-credits amount owner)
  )
)

(define-public (register-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender REGISTRY_ADMIN) ERR_ACCESS_DENIED)
    (asserts! (validate-participant verifier) ERR_PRINCIPAL_INVALID)
    (ok (map-set identity-verifiers verifier true))
  )
)

(define-public (unregister-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender REGISTRY_ADMIN) ERR_ACCESS_DENIED)
    (asserts! (validate-participant verifier) ERR_PRINCIPAL_INVALID)
    (ok (map-set identity-verifiers verifier false))
  )
)

(define-public (toggle-verification)
  (begin
    (asserts! (is-eq tx-sender REGISTRY_ADMIN) ERR_ACCESS_DENIED)
    (ok (var-set verification-open (not (var-get verification-open))))
  )
)

(define-public (allocate-credits (credit-amount uint) (human principal) (round-number uint) (verification-ref (buff 32)))
  (begin
    (asserts! (var-get verification-open) ERR_REGISTRY_FROZEN)
    (asserts! (is-verifier tx-sender) ERR_ACCESS_DENIED)
    (asserts! (> credit-amount u0) ERR_INVALID_VALUE)
    (asserts! (validate-participant human) ERR_PRINCIPAL_INVALID)
    (asserts! (> round-number u0) ERR_INVALID_VALUE)
    (asserts! (> (len verification-ref) u0) ERR_INVALID_VALUE)
    (asserts! (is-none (map-get? credit-distributions { distribution-hash: verification-ref, distribution-round: round-number })) ERR_PROOF_SUBMITTED)
    
    (try! (ft-mint? humanity-credits credit-amount human))
    
    (map-set credit-distributions
      { distribution-hash: verification-ref, distribution-round: round-number }
      {
        human: human,
        allocated-credits: credit-amount,
        submitted-at: block-height,
        released: true
      }
    )
    
    (print {
      event: "credits-allocated",
      verification-ref: verification-ref,
      human: human,
      credit-amount: credit-amount,
      round-number: round-number
    })
    
    (ok true)
  )
)

(define-public (set-registry-uri (new-uri (optional (string-utf8 256))))
  (begin
    (asserts! (is-eq tx-sender REGISTRY_ADMIN) ERR_ACCESS_DENIED)
    (match new-uri
      uri-data (var-set registry-uri (some uri-data))
      (var-set registry-uri none)
    )
    (ok true)
  )
)
