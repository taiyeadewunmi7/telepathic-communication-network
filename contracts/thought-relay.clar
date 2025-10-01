;; thought-relay
;; Telepathic Communication Network - Brain-to-brain communication with blockchain verification

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-NEURAL-INTERFACE-OFFLINE (err u105))
(define-constant ERR-TRANSMISSION-FAILED (err u106))
(define-constant ERR-VERIFICATION-FAILED (err u107))
(define-constant ERR-PRIVACY-VIOLATION (err u108))
(define-constant ERR-NEURAL-SIGNATURE-INVALID (err u109))
(define-constant ERR-THOUGHT-CORRUPTED (err u110))

;; data maps and vars
(define-map neural-interfaces
  { interface-id: uint }
  {
    owner: principal,
    neural-signature: (string-ascii 128),
    interface-type: (string-ascii 50),
    calibration-data: (string-ascii 200),
    status: (string-ascii 20),
    privacy-level: uint,
    registered-at: uint,
    last-active: uint
  }
)

(define-map thought-transmissions
  { transmission-id: uint }
  {
    sender-interface: uint,
    receiver-interface: uint,
    encrypted-thought-hash: (string-ascii 128),
    transmission-type: (string-ascii 30),
    privacy-level: uint,
    verification-hash: (string-ascii 140),
    timestamp: uint,
    status: (string-ascii 30),
    integrity-score: uint
  }
)

(define-map neural-connections
  { connection-id: uint }
  {
    interface-a: uint,
    interface-b: uint,
    connection-strength: uint,
    trust-level: uint,
    shared-encryption-key: (string-ascii 128),
    established-at: uint,
    last-communication: uint,
    total-transmissions: uint
  }
)

(define-map thought-verification
  { transmission-id: uint }
  {
    neural-pattern-hash: (string-ascii 128),
    brainwave-signature: (string-ascii 128),
    consciousness-level: uint,
    authenticity-score: uint,
    tampering-detected: bool,
    verification-timestamp: uint,
    verifier-nodes: uint
  }
)

(define-map privacy-settings
  { interface-id: uint }
  {
    allow-anonymous-thoughts: bool,
    require-mutual-consent: bool,
    thought-logging-enabled: bool,
    public-thoughts-allowed: bool,
    emergency-override: bool,
    privacy-encryption-level: uint,
    blocked-interfaces: (string-ascii 500)
  }
)

(define-map neural-routing
  { route-id: uint }
  {
    source-interface: uint,
    destination-interface: uint,
    route-path: (string-ascii 200),
    latency-ms: uint,
    bandwidth-quality: uint,
    encryption-hops: uint,
    route-reliability: uint,
    created-at: uint
  }
)

(define-map thought-categories
  { category-id: uint }
  {
    category-name: (string-ascii 50),
    neural-pattern: (string-ascii 128),
    processing-complexity: uint,
    privacy-requirement: uint,
    verification-method: (string-ascii 50),
    allowed-interfaces: uint
  }
)

;; Global counters and vars
(define-data-var next-interface-id uint u1)
(define-data-var next-transmission-id uint u1)
(define-data-var next-connection-id uint u1)
(define-data-var next-route-id uint u1)
(define-data-var next-category-id uint u1)
(define-data-var total-neural-interfaces uint u0)
(define-data-var total-active-connections uint u0)
(define-data-var total-transmissions uint u0)
(define-data-var network-integrity-score uint u100)

;; private functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (get-interface-by-id (interface-id uint))
  (map-get? neural-interfaces { interface-id: interface-id })
)

(define-private (calculate-transmission-cost (privacy-level uint) (transmission-type (string-ascii 30)))
  (if (> privacy-level u5)
    (* privacy-level u100000) ;; High privacy costs more
    (* privacy-level u50000)   ;; Standard privacy cost
  )
)

(define-private (verify-neural-signature (interface-id uint) (signature (string-ascii 128)))
  (match (get-interface-by-id interface-id)
    interface (is-eq (get neural-signature interface) signature)
    false
  )
)

(define-private (is-interface-active (interface-id uint))
  (match (get-interface-by-id interface-id)
    interface (and
                (is-eq (get status interface) "active")
                (< (- block-height (get last-active interface)) u144) ;; Active within 24 hours (144 blocks)
              )
    false
  )
)

(define-private (calculate-integrity-score (transmission-data (string-ascii 128)))
  ;; Simplified integrity calculation based on hash consistency
  (if (> (len transmission-data) u64)
    u95  ;; High integrity for complex thoughts
    u80  ;; Standard integrity for simple thoughts
  )
)

(define-private (establish-secure-connection (interface-a uint) (interface-b uint))
  (let
    (
      (connection-id (var-get next-connection-id))
      (encryption-key (concat "neural-key-" (int-to-ascii connection-id)))
    )
    (map-set neural-connections
      { connection-id: connection-id }
      {
        interface-a: interface-a,
        interface-b: interface-b,
        connection-strength: u75,
        trust-level: u50,
        shared-encryption-key: encryption-key,
        established-at: block-height,
        last-communication: block-height,
        total-transmissions: u0
      }
    )
    (var-set next-connection-id (+ connection-id u1))
    (var-set total-active-connections (+ (var-get total-active-connections) u1))
    connection-id
  )
)

;; public functions
(define-public (register-neural-interface
    (neural-signature (string-ascii 128))
    (interface-type (string-ascii 50))
    (calibration-data (string-ascii 200))
    (privacy-level uint)
  )
  (let
    (
      (interface-id (var-get next-interface-id))
    )
    (asserts! (<= privacy-level u10) ERR-INVALID-AMOUNT) ;; Max privacy level 10
    (asserts! (> privacy-level u0) ERR-INVALID-AMOUNT)   ;; Min privacy level 1
    
    (map-set neural-interfaces
      { interface-id: interface-id }
      {
        owner: tx-sender,
        neural-signature: neural-signature,
        interface-type: interface-type,
        calibration-data: calibration-data,
        status: "active",
        privacy-level: privacy-level,
        registered-at: block-height,
        last-active: block-height
      }
    )
    
    ;; Initialize privacy settings
    (map-set privacy-settings
      { interface-id: interface-id }
      {
        allow-anonymous-thoughts: false,
        require-mutual-consent: true,
        thought-logging-enabled: true,
        public-thoughts-allowed: false,
        emergency-override: true,
        privacy-encryption-level: privacy-level,
        blocked-interfaces: ""
      }
    )
    
    (var-set next-interface-id (+ interface-id u1))
    (var-set total-neural-interfaces (+ (var-get total-neural-interfaces) u1))
    (ok interface-id)
  )
)

(define-public (transmit-thought
    (sender-interface uint)
    (receiver-interface uint)
    (encrypted-thought-hash (string-ascii 128))
    (transmission-type (string-ascii 30))
    (neural-signature (string-ascii 128))
  )
  (let
    (
      (transmission-id (var-get next-transmission-id))
      (sender (unwrap! (get-interface-by-id sender-interface) ERR-NOT-FOUND))
      (receiver (unwrap! (get-interface-by-id receiver-interface) ERR-NOT-FOUND))
      (privacy-level (get privacy-level sender))
      (integrity-score (calculate-integrity-score encrypted-thought-hash))
    )
    (asserts! (is-eq (get owner sender) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (verify-neural-signature sender-interface neural-signature) ERR-NEURAL-SIGNATURE-INVALID)
    (asserts! (is-interface-active sender-interface) ERR-NEURAL-INTERFACE-OFFLINE)
    (asserts! (is-interface-active receiver-interface) ERR-NEURAL-INTERFACE-OFFLINE)
    
    ;; Record the transmission
    (map-set thought-transmissions
      { transmission-id: transmission-id }
      {
        sender-interface: sender-interface,
        receiver-interface: receiver-interface,
        encrypted-thought-hash: encrypted-thought-hash,
        transmission-type: transmission-type,
        privacy-level: privacy-level,
        verification-hash: (concat "verify-" encrypted-thought-hash),
        timestamp: block-height,
        status: "transmitted",
        integrity-score: integrity-score
      }
    )
    
    ;; Create verification record
    (map-set thought-verification
      { transmission-id: transmission-id }
      {
        neural-pattern-hash: neural-signature,
        brainwave-signature: (get neural-signature sender),
        consciousness-level: u8, ;; Default consciousness level
        authenticity-score: u90,
        tampering-detected: false,
        verification-timestamp: block-height,
        verifier-nodes: u3
      }
    )
    
    ;; Update interface activity
    (map-set neural-interfaces
      { interface-id: sender-interface }
      (merge sender { last-active: block-height })
    )
    
    (var-set next-transmission-id (+ transmission-id u1))
    (var-set total-transmissions (+ (var-get total-transmissions) u1))
    (ok transmission-id)
  )
)

(define-public (establish-neural-connection
    (interface-a uint)
    (interface-b uint)
    (neural-signature-a (string-ascii 128))
    (neural-signature-b (string-ascii 128))
  )
  (let
    (
      (interface-a-data (unwrap! (get-interface-by-id interface-a) ERR-NOT-FOUND))
      (interface-b-data (unwrap! (get-interface-by-id interface-b) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get owner interface-a-data) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (verify-neural-signature interface-a neural-signature-a) ERR-NEURAL-SIGNATURE-INVALID)
    (asserts! (verify-neural-signature interface-b neural-signature-b) ERR-NEURAL-SIGNATURE-INVALID)
    (asserts! (is-interface-active interface-a) ERR-NEURAL-INTERFACE-OFFLINE)
    (asserts! (is-interface-active interface-b) ERR-NEURAL-INTERFACE-OFFLINE)
    
    (ok (establish-secure-connection interface-a interface-b))
  )
)

(define-public (verify-thought-integrity
    (transmission-id uint)
    (expected-hash (string-ascii 128))
  )
  (let
    (
      (transmission (unwrap! (map-get? thought-transmissions { transmission-id: transmission-id }) ERR-NOT-FOUND))
      (verification (unwrap! (map-get? thought-verification { transmission-id: transmission-id }) ERR-NOT-FOUND))
    )
    ;; Simple integrity check
    (if (is-eq (get encrypted-thought-hash transmission) expected-hash)
      (begin
        ;; Update verification with successful integrity check
        (map-set thought-verification
          { transmission-id: transmission-id }
          (merge verification { authenticity-score: u95 })
        )
        (ok true)
      )
      (begin
        ;; Mark as potentially tampered
        (map-set thought-verification
          { transmission-id: transmission-id }
          (merge verification { 
            tampering-detected: true,
            authenticity-score: u20
          })
        )
        (ok false)
      )
    )
  )
)

(define-public (update-privacy-settings
    (interface-id uint)
    (allow-anonymous bool)
    (require-consent bool)
    (enable-logging bool)
    (emergency-override bool)
  )
  (let
    (
      (interface (unwrap! (get-interface-by-id interface-id) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get owner interface) tx-sender) ERR-UNAUTHORIZED)
    
    (map-set privacy-settings
      { interface-id: interface-id }
      {
        allow-anonymous-thoughts: allow-anonymous,
        require-mutual-consent: require-consent,
        thought-logging-enabled: enable-logging,
        public-thoughts-allowed: false, ;; Always private by default
        emergency-override: emergency-override,
        privacy-encryption-level: (get privacy-level interface),
        blocked-interfaces: ""
      }
    )
    
    (ok true)
  )
)

(define-public (create-neural-route
    (source-interface uint)
    (destination-interface uint)
    (route-path (string-ascii 200))
    (encryption-hops uint)
  )
  (let
    (
      (route-id (var-get next-route-id))
      (source (unwrap! (get-interface-by-id source-interface) ERR-NOT-FOUND))
      (destination (unwrap! (get-interface-by-id destination-interface) ERR-NOT-FOUND))
    )
    (asserts! (or 
      (is-eq (get owner source) tx-sender)
      (is-contract-owner)
    ) ERR-UNAUTHORIZED)
    (asserts! (<= encryption-hops u5) ERR-INVALID-AMOUNT) ;; Max 5 encryption hops
    
    (map-set neural-routing
      { route-id: route-id }
      {
        source-interface: source-interface,
        destination-interface: destination-interface,
        route-path: route-path,
        latency-ms: u50, ;; Default 50ms latency
        bandwidth-quality: u90,
        encryption-hops: encryption-hops,
        route-reliability: u85,
        created-at: block-height
      }
    )
    
    (var-set next-route-id (+ route-id u1))
    (ok route-id)
  )
)

(define-public (update-interface-status
    (interface-id uint)
    (new-status (string-ascii 20))
  )
  (let
    (
      (interface (unwrap! (get-interface-by-id interface-id) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get owner interface) tx-sender) ERR-UNAUTHORIZED)
    
    (map-set neural-interfaces
      { interface-id: interface-id }
      (merge interface { 
        status: new-status,
        last-active: block-height
      })
    )
    
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-neural-interface (interface-id uint))
  (map-get? neural-interfaces { interface-id: interface-id })
)

(define-read-only (get-thought-transmission (transmission-id uint))
  (map-get? thought-transmissions { transmission-id: transmission-id })
)

(define-read-only (get-neural-connection (connection-id uint))
  (map-get? neural-connections { connection-id: connection-id })
)

(define-read-only (get-thought-verification (transmission-id uint))
  (map-get? thought-verification { transmission-id: transmission-id })
)

(define-read-only (get-privacy-settings (interface-id uint))
  (map-get? privacy-settings { interface-id: interface-id })
)

(define-read-only (get-neural-route (route-id uint))
  (map-get? neural-routing { route-id: route-id })
)

(define-read-only (get-network-stats)
  {
    total-neural-interfaces: (var-get total-neural-interfaces),
    total-active-connections: (var-get total-active-connections),
    total-transmissions: (var-get total-transmissions),
    network-integrity-score: (var-get network-integrity-score),
    next-interface-id: (var-get next-interface-id)
  }
)

(define-read-only (is-neural-interface-online (interface-id uint))
  (is-interface-active interface-id)
)

(define-read-only (can-transmit-thought (sender-interface uint) (receiver-interface uint))
  (and
    (is-interface-active sender-interface)
    (is-interface-active receiver-interface)
    (is-some (get-interface-by-id sender-interface))
    (is-some (get-interface-by-id receiver-interface))
  )
)
