;; Mystix - An Ethereal Energy Cultivation Contract
;; This contract allows cultivators to channel STX energy and earn mystical essence with transcendence bonuses

;; Error codes
(define-constant ERR-NOT-GRAND-MYSTIC (err u100))
(define-constant ERR-INSUFFICIENT-ENERGY (err u101))
(define-constant ERR-NO-CULTIVATION-FOUND (err u102))
(define-constant ERR-ESSENCE-DRAINED (err u103))
(define-constant ERR-ASTRAL-DISRUPTION (err u104))
(define-constant ERR-SANCTUARY-SEALED (err u105))

;; Contract constants
(define-constant GRAND-MYSTIC tx-sender)
(define-constant MIN-ENERGY-CHANNELING u1000000) ;; 1 STX minimum energy channeling
(define-constant ASTRAL-PHASES-PER-DAY u144) ;; Approximately 144 astral phases per day
(define-constant TRANSCENDENCE-THRESHOLD u21600) ;; 150 days to achieve transcendence
(define-constant TRANSCENDENCE-AMPLIFIER u200) ;; 2x amplifier (200/100)
(define-constant BASE-ESSENCE-FLOW-RATE u5) ;; 5% annual base flow rate

;; Data variables
(define-data-var sanctuary-sealed bool false)
(define-data-var total-channeled-energy uint u0)
(define-data-var mystical-essence-pool uint u0)

;; Data maps
(define-map energy-cultivations
  { cultivator: principal }
  {
    channeled-energy: uint,
    cultivation-start-phase: uint,
    last-essence-phase: uint,
    total-essence-gathered: uint
  }
)

(define-map transcendence-status
  { cultivator: principal }
  {
    is-transcended: bool,
    transcendence-phase: uint,
    cultivation-days: uint
  }
)

;; Read-only functions

;; Get cultivation information for an energy channeler
(define-read-only (get-cultivation-info (cultivator principal))
  (map-get? energy-cultivations { cultivator: cultivator })
)

;; Get transcendence status for a cultivator
(define-read-only (get-transcendence-status (cultivator principal))
  (map-get? transcendence-status { cultivator: cultivator })
)

;; Calculate pending essence for a cultivator
(define-read-only (calculate-pending-essence (cultivator principal))
  (match (map-get? energy-cultivations { cultivator: cultivator })
    cultivation-data
    (let
      (
        (phases-cultivating (- stacks-block-height (get last-essence-phase cultivation-data)))
        (base-essence (/ (* (get channeled-energy cultivation-data) BASE-ESSENCE-FLOW-RATE phases-cultivating) (* u365 ASTRAL-PHASES-PER-DAY u100)))
        (is-transcended (default-to false (get is-transcended (map-get? transcendence-status { cultivator: cultivator }))))
        (essence-amplifier (if is-transcended TRANSCENDENCE-AMPLIFIER u100))
      )
      (ok (/ (* base-essence essence-amplifier) u100))
    )
    (ok u0)
  )
)

;; Get total channeled energy
(define-read-only (get-total-channeled-energy)
  (var-get total-channeled-energy)
)

;; Get mystical essence pool
(define-read-only (get-essence-pool)
  (var-get mystical-essence-pool)
)

;; Check if sanctuary is sealed
(define-read-only (is-sanctuary-sealed)
  (var-get sanctuary-sealed)
)

;; Private functions

;; Update transcendence status based on cultivation duration
(define-private (update-transcendence-status (cultivator principal))
  (match (map-get? energy-cultivations { cultivator: cultivator })
    cultivation-data
    (let
      (
        (cultivation-duration (- stacks-block-height (get cultivation-start-phase cultivation-data)))
        (current-transcendence (default-to 
          { is-transcended: false, transcendence-phase: u0, cultivation-days: u0 }
          (map-get? transcendence-status { cultivator: cultivator })
        ))
      )
              (if (>= cultivation-duration TRANSCENDENCE-THRESHOLD)
        (map-set transcendence-status 
          { cultivator: cultivator }
          {
            is-transcended: true,
            transcendence-phase: (if (get is-transcended current-transcendence) 
              (get transcendence-phase current-transcendence) 
              stacks-block-height),
            cultivation-days: (/ cultivation-duration ASTRAL-PHASES-PER-DAY)
          }
        )
        (map-set transcendence-status 
          { cultivator: cultivator }
          {
            is-transcended: false,
            transcendence-phase: u0,
            cultivation-days: (/ cultivation-duration ASTRAL-PHASES-PER-DAY)
          }
        )
      )
      true
    )
    false
  )
)

;; Public functions

;; Channel energy into cultivation
(define-public (channel-energy (amount uint))
  (begin
    (asserts! (not (var-get sanctuary-sealed)) ERR-SANCTUARY-SEALED)
    (asserts! (>= amount MIN-ENERGY-CHANNELING) ERR-INSUFFICIENT-ENERGY)
    (asserts! (>= (stx-get-balance tx-sender) amount) ERR-ESSENCE-DRAINED)
    
    (match (stx-transfer? amount tx-sender (as-contract tx-sender))
      success
      (let
        (
          (existing-cultivation (map-get? energy-cultivations { cultivator: tx-sender }))
        )
        (match existing-cultivation
          current-cultivation
          ;; Enhance existing cultivation
          (begin
            (map-set energy-cultivations
              { cultivator: tx-sender }
              {
                channeled-energy: (+ (get channeled-energy current-cultivation) amount),
                cultivation-start-phase: (get cultivation-start-phase current-cultivation),
                last-essence-phase: stacks-block-height,
                total-essence-gathered: (get total-essence-gathered current-cultivation)
              }
            )
            (var-set total-channeled-energy (+ (var-get total-channeled-energy) amount))
            (update-transcendence-status tx-sender)
            (ok true)
          )
          ;; Begin new cultivation
          (begin
            (map-set energy-cultivations
              { cultivator: tx-sender }
              {
                channeled-energy: amount,
                cultivation-start-phase: stacks-block-height,
                last-essence-phase: stacks-block-height,
                total-essence-gathered: u0
              }
            )
            (map-set transcendence-status
              { cultivator: tx-sender }
              {
                is-transcended: false,
                transcendence-phase: u0,
                cultivation-days: u0
              }
            )
            (var-set total-channeled-energy (+ (var-get total-channeled-energy) amount))
            (ok true)
          )
        )
      )
      error ERR-ESSENCE-DRAINED
    )
  )
)

;; Gather mystical essence
(define-public (gather-essence)
  (begin
    (asserts! (not (var-get sanctuary-sealed)) ERR-SANCTUARY-SEALED)
    
    (match (map-get? energy-cultivations { cultivator: tx-sender })
      cultivation-data
      (let
        (
          (pending-essence (unwrap! (calculate-pending-essence tx-sender) ERR-INSUFFICIENT-ENERGY))
        )
        (asserts! (> pending-essence u0) ERR-INSUFFICIENT-ENERGY)
        (asserts! (>= (var-get mystical-essence-pool) pending-essence) ERR-ESSENCE-DRAINED)
        
        (match (as-contract (stx-transfer? pending-essence tx-sender tx-sender))
          success
          (begin
            (map-set energy-cultivations
              { cultivator: tx-sender }
              (merge cultivation-data 
                {
                  last-essence-phase: stacks-block-height,
                  total-essence-gathered: (+ (get total-essence-gathered cultivation-data) pending-essence)
                }
              )
            )
            (var-set mystical-essence-pool (- (var-get mystical-essence-pool) pending-essence))
            (update-transcendence-status tx-sender)
            (ok pending-essence)
          )
          error ERR-ESSENCE-DRAINED
        )
      )
      ERR-NO-CULTIVATION-FOUND
    )
  )
)

;; Release channeled energy
(define-public (release-energy (amount uint))
  (begin
    (asserts! (not (var-get sanctuary-sealed)) ERR-SANCTUARY-SEALED)
    (asserts! (> amount u0) ERR-INSUFFICIENT-ENERGY)
    
    (match (map-get? energy-cultivations { cultivator: tx-sender })
      cultivation-data
      (begin
        (asserts! (>= (get channeled-energy cultivation-data) amount) ERR-ESSENCE-DRAINED)
        
        ;; Gather any pending essence first
        (try! (gather-essence))
        
        (let
          (
            (remaining-energy (- (get channeled-energy cultivation-data) amount))
          )
          (if (is-eq remaining-energy u0)
            ;; End cultivation completely
            (begin
              (map-delete energy-cultivations { cultivator: tx-sender })
              (map-delete transcendence-status { cultivator: tx-sender })
            )
            ;; Update cultivation with remaining energy
            (map-set energy-cultivations
              { cultivator: tx-sender }
              (merge cultivation-data { channeled-energy: remaining-energy })
            )
          )
          
          (match (as-contract (stx-transfer? amount tx-sender tx-sender))
            success
            (begin
              (var-set total-channeled-energy (- (var-get total-channeled-energy) amount))
              (ok amount)
            )
            error ERR-ESSENCE-DRAINED
          )
        )
      )
      ERR-NO-CULTIVATION-FOUND
    )
  )
)

;; Emergency energy dispersion (forfeits essence)
(define-public (emergency-energy-dispersion)
  (begin
    (match (map-get? energy-cultivations { cultivator: tx-sender })
      cultivation-data
      (let
        (
          (channeled-amount (get channeled-energy cultivation-data))
        )
        (map-delete energy-cultivations { cultivator: tx-sender })
        (map-delete transcendence-status { cultivator: tx-sender })
        
        (match (as-contract (stx-transfer? channeled-amount tx-sender tx-sender))
          success
          (begin
            (var-set total-channeled-energy (- (var-get total-channeled-energy) channeled-amount))
            (ok channeled-amount)
          )
          error ERR-ESSENCE-DRAINED
        )
      )
      ERR-NO-CULTIVATION-FOUND
    )
  )
)

;; Grand Mystic functions

;; Infuse essence into the pool
(define-public (infuse-essence-pool (amount uint))
  (begin
    (asserts! (is-eq tx-sender GRAND-MYSTIC) ERR-NOT-GRAND-MYSTIC)
    (asserts! (> amount u0) ERR-INSUFFICIENT-ENERGY)
    
    (match (stx-transfer? amount tx-sender (as-contract tx-sender))
      success
      (begin
        (var-set mystical-essence-pool (+ (var-get mystical-essence-pool) amount))
        (ok true)
      )
      error ERR-ESSENCE-DRAINED
    )
  )
)

;; Seal/unseal the sanctuary
(define-public (set-sanctuary-sealed (sealed bool))
  (begin
    (asserts! (is-eq tx-sender GRAND-MYSTIC) ERR-NOT-GRAND-MYSTIC)
    (var-set sanctuary-sealed sealed)
    (ok true)
  )
)

;; Mystic sanctuary withdrawal
(define-public (mystic-sanctuary-withdrawal (amount uint))
  (begin
    (asserts! (is-eq tx-sender GRAND-MYSTIC) ERR-NOT-GRAND-MYSTIC)
    (asserts! (> amount u0) ERR-INSUFFICIENT-ENERGY)
    
    (match (as-contract (stx-transfer? amount tx-sender GRAND-MYSTIC))
      success (ok true)
      error ERR-ESSENCE-DRAINED
    )
  )
)