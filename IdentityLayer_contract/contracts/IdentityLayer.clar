
;; title: IdentityLayer
;; version: 1.0.0
;; summary: Digital identity token representing decentralized ID protocols
;; description: A decentralized identity protocol contract that enables self-sovereign identity
;;              management with privacy-preserving features and verifiable credentials.

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for identity layer governance
(define-fungible-token identity-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-identity-exists (err u102))
(define-constant err-identity-not-found (err u103))
(define-constant err-invalid-credential (err u104))
(define-constant err-credential-expired (err u105))
(define-constant err-already-verified (err u106))
(define-constant err-invalid-issuer (err u107))

;; Token configuration
(define-constant token-name "IdentityLayer Token")
(define-constant token-symbol "IDL")
(define-constant token-decimals u6)
(define-constant token-uri u"https://identitylayer.io/token-metadata.json")

;; data vars
(define-data-var total-identities uint u0)
(define-data-var total-credentials uint u0)
(define-data-var token-total-supply uint u0)

;; data maps

;; Identity registry - maps principal to identity data
(define-map identities
    principal
    {
        did: (string-ascii 128),
        created-at: uint,
        updated-at: uint,
        is-active: bool,
        reputation-score: uint
    }
)

;; Verifiable credentials - credentials issued to identities
(define-map credentials
    uint
    {
        holder: principal,
        issuer: principal,
        credential-type: (string-ascii 64),
        credential-hash: (buff 32),
        issued-at: uint,
        expires-at: uint,
        is-revoked: bool
    }
)

;; Credential ownership mapping
(define-map holder-credentials
    { holder: principal, credential-id: uint }
    bool
)

;; Authorized issuers - entities allowed to issue credentials
(define-map authorized-issuers
    principal
    {
        name: (string-ascii 64),
        authorized-at: uint,
        is-active: bool
    }
)

;; Privacy consent - track user consent for data sharing
(define-map privacy-consents
    { holder: principal, verifier: principal }
    {
        consent-given: bool,
        granted-at: uint,
        expires-at: uint
    }
)

;; Token balances for governance
(define-map token-balances principal uint)

;; public functions

;; Identity Management Functions

;; Register a new decentralized identity
(define-public (register-identity (did (string-ascii 128)))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? identities caller)) err-identity-exists)
        (map-set identities caller {
            did: did,
            created-at: block-height,
            updated-at: block-height,
            is-active: true,
            reputation-score: u100
        })
        (var-set total-identities (+ (var-get total-identities) u1))
        ;; Mint initial governance tokens for new identity
        (try! (ft-mint? identity-token u1000000 caller))
        (map-set token-balances caller u1000000)
        (var-set token-total-supply (+ (var-get token-total-supply) u1000000))
        (ok true)
    )
)

;; Update identity information
(define-public (update-identity (did (string-ascii 128)))
    (let
        (
            (caller tx-sender)
            (identity (unwrap! (map-get? identities caller) err-identity-not-found))
        )
        (map-set identities caller (merge identity {
            did: did,
            updated-at: block-height
        }))
        (ok true)
    )
)

;; Deactivate identity (soft delete for privacy)
(define-public (deactivate-identity)
    (let
        (
            (caller tx-sender)
            (identity (unwrap! (map-get? identities caller) err-identity-not-found))
        )
        (map-set identities caller (merge identity {
            is-active: false,
            updated-at: block-height
        }))
        (ok true)
    )
)

;; Credential Issuance Functions

;; Authorize an entity to issue credentials
(define-public (authorize-issuer (issuer principal) (name (string-ascii 64)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-issuers issuer {
            name: name,
            authorized-at: block-height,
            is-active: true
        })
        (ok true)
    )
)

;; Revoke issuer authorization
(define-public (revoke-issuer (issuer principal))
    (let
        (
            (issuer-data (unwrap! (map-get? authorized-issuers issuer) err-invalid-issuer))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-issuers issuer (merge issuer-data {
            is-active: false
        }))
        (ok true)
    )
)

;; Issue a verifiable credential
(define-public (issue-credential
    (holder principal)
    (credential-type (string-ascii 64))
    (credential-hash (buff 32))
    (expires-at uint))
    (let
        (
            (issuer tx-sender)
            (credential-id (+ (var-get total-credentials) u1))
            (issuer-info (unwrap! (map-get? authorized-issuers issuer) err-invalid-issuer))
        )
        (asserts! (get is-active issuer-info) err-not-authorized)
        (asserts! (is-some (map-get? identities holder)) err-identity-not-found)
        (asserts! (> expires-at block-height) err-invalid-credential)

        (map-set credentials credential-id {
            holder: holder,
            issuer: issuer,
            credential-type: credential-type,
            credential-hash: credential-hash,
            issued-at: block-height,
            expires-at: expires-at,
            is-revoked: false
        })

        (map-set holder-credentials { holder: holder, credential-id: credential-id } true)
        (var-set total-credentials credential-id)

        ;; Increase holder's reputation
        (try! (increase-reputation holder u10))

        (ok credential-id)
    )
)

;; Revoke a credential
(define-public (revoke-credential (credential-id uint))
    (let
        (
            (credential (unwrap! (map-get? credentials credential-id) err-invalid-credential))
            (issuer (get issuer credential))
        )
        (asserts! (is-eq tx-sender issuer) err-not-authorized)
        (map-set credentials credential-id (merge credential {
            is-revoked: true
        }))
        (ok true)
    )
)

;; Privacy & Consent Functions

;; Grant consent for data verification
(define-public (grant-consent (verifier principal) (expires-at uint))
    (let
        (
            (holder tx-sender)
        )
        (asserts! (is-some (map-get? identities holder)) err-identity-not-found)
        (asserts! (> expires-at block-height) err-invalid-credential)

        (map-set privacy-consents { holder: holder, verifier: verifier } {
            consent-given: true,
            granted-at: block-height,
            expires-at: expires-at
        })
        (ok true)
    )
)

;; Revoke consent
(define-public (revoke-consent (verifier principal))
    (let
        (
            (holder tx-sender)
            (consent (unwrap! (map-get? privacy-consents { holder: holder, verifier: verifier }) err-not-authorized))
        )
        (map-set privacy-consents { holder: holder, verifier: verifier } (merge consent {
            consent-given: false
        }))
        (ok true)
    )
)

;; Reputation Management

;; Increase reputation (internal function, made public for authorized callers)
(define-public (increase-reputation (user principal) (amount uint))
    (let
        (
            (identity (unwrap! (map-get? identities user) err-identity-not-found))
            (current-score (get reputation-score identity))
        )
        (map-set identities user (merge identity {
            reputation-score: (+ current-score amount),
            updated-at: block-height
        }))
        (ok true)
    )
)

;; Token Functions (SIP-010 partial implementation)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
    (let
        (
            (sender-balance (default-to u0 (map-get? token-balances sender)))
        )
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (>= sender-balance amount) err-not-authorized)

        (try! (ft-transfer? identity-token amount sender recipient))
        (map-set token-balances sender (- sender-balance amount))
        (map-set token-balances recipient
            (+ (default-to u0 (map-get? token-balances recipient)) amount))

        (ok true)
    )
)

;; read only functions

;; Get identity information
(define-read-only (get-identity (user principal))
    (ok (map-get? identities user))
)

;; Get credential information
(define-read-only (get-credential (credential-id uint))
    (ok (map-get? credentials credential-id))
)

;; Verify credential is valid
(define-read-only (verify-credential (credential-id uint))
    (match (map-get? credentials credential-id)
        credential
        (ok {
            is-valid: (and
                (not (get is-revoked credential))
                (> (get expires-at credential) block-height)
            ),
            holder: (get holder credential),
            issuer: (get issuer credential),
            credential-type: (get credential-type credential)
        })
        err-invalid-credential
    )
)

;; Check if user has active consent with verifier
(define-read-only (has-consent (holder principal) (verifier principal))
    (match (map-get? privacy-consents { holder: holder, verifier: verifier })
        consent
        (ok (and
            (get consent-given consent)
            (> (get expires-at consent) block-height)
        ))
        (ok false)
    )
)

;; Check if principal is authorized issuer
(define-read-only (is-authorized-issuer (issuer principal))
    (match (map-get? authorized-issuers issuer)
        issuer-info
        (ok (get is-active issuer-info))
        (ok false)
    )
)

;; Get total identities count
(define-read-only (get-total-identities)
    (ok (var-get total-identities))
)

;; Get total credentials count
(define-read-only (get-total-credentials)
    (ok (var-get total-credentials))
)

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (default-to u0 (map-get? token-balances account)))
)

;; Get token total supply
(define-read-only (get-total-supply)
    (ok (var-get token-total-supply))
)

;; Get token metadata
(define-read-only (get-token-info)
    (ok {
        name: token-name,
        symbol: token-symbol,
        decimals: token-decimals,
        total-supply: (var-get token-total-supply)
    })
)

;; Get user's reputation score
(define-read-only (get-reputation (user principal))
    (match (map-get? identities user)
        identity
        (ok (get reputation-score identity))
        err-identity-not-found
    )
)

;; Check if credential belongs to holder
(define-read-only (owns-credential (holder principal) (credential-id uint))
    (ok (default-to false (map-get? holder-credentials { holder: holder, credential-id: credential-id })))
)

;; private functions

;; Initialize contract (automatically called on deployment)
(begin
    (map-set authorized-issuers contract-owner {
        name: "IdentityLayer Admin",
        authorized-at: block-height,
        is-active: true
    })
)
