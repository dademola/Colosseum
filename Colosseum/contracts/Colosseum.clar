;; Colosseum - Gladiator Arena Smart Contract
;; A decentralized combat sports competition system on Stacks blockchain

;; Contract constants
(define-constant EMPEROR tx-sender)
(define-constant ARENA-ENTRY-COST u1000000) ;; 1 STX in micro-STX
(define-constant MIN-GLADIATORS u2)
(define-constant MAX-GLADIATORS u100)
(define-constant IMPERIAL-TAX-PERCENT u5) ;; 5% imperial tax

;; Error constants
(define-constant ERR-NOT-EMPEROR (err u100))
(define-constant ERR-ALREADY-ENLISTED (err u101))
(define-constant ERR-ARENA-FULL (err u102))
(define-constant ERR-INSUFFICIENT-GOLD (err u103))
(define-constant ERR-NOT-ENOUGH-FIGHTERS (err u104))
(define-constant ERR-GAMES-NOT-ACTIVE (err u105))
(define-constant ERR-GOLD-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var gladiator-games uint u0)
(define-data-var arena-open bool false)
(define-data-var prize-vault uint u0)
(define-data-var fighter-count uint u0)
(define-data-var champion-gladiator principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map arena-combatants uint (list 100 principal))
(define-map gladiator-registration {games: uint, fighter: principal} bool)
(define-map victory-records uint {champion-gladiator: principal, gold-prize: uint, combatants: uint, triumph-moment: uint})

;; Read-only functions
(define-read-only (get-arena-status)
  {
    gladiator-games: (var-get gladiator-games),
    arena-open: (var-get arena-open),
    prize-vault: (var-get prize-vault),
    fighter-count: (var-get fighter-count),
    entry-cost: ARENA-ENTRY-COST,
    max-gladiators: MAX-GLADIATORS
  }
)

(define-read-only (get-current-combatants)
  (default-to (list) (map-get? arena-combatants (var-get gladiator-games)))
)

(define-read-only (has-gladiator-enlisted (fighter principal))
  (default-to false (map-get? gladiator-registration {games: (var-get gladiator-games), fighter: fighter}))
)

(define-read-only (get-victory-record (games uint))
  (map-get? victory-records games)
)

(define-read-only (get-arena-entry-cost)
  ARENA-ENTRY-COST
)

;; Private functions
(define-private (add-fighter-to-arena (fighter principal))
  (let ((current-combatants (default-to (list) (map-get? arena-combatants (var-get gladiator-games)))))
    (begin
      (map-set arena-combatants (var-get gladiator-games) (unwrap! (as-max-len? (append current-combatants fighter) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (determine-champion)
  (let (
    (combatants (default-to (list) (map-get? arena-combatants (var-get gladiator-games))))
    (total-fighters (var-get fighter-count))
    (battle-time (default-to u0 (get-block-info? time (- block-height u1))))
    (crowd-roar block-height)
    (fate-determination (+ battle-time crowd-roar (var-get prize-vault)))
    (victor-index (mod fate-determination total-fighters))
  )
    (unwrap-panic (element-at combatants victor-index))
  )
)

;; Public functions
(define-public (open-the-arena)
  (begin
    (asserts! (is-eq tx-sender EMPEROR) ERR-NOT-EMPEROR)
    (asserts! (not (var-get arena-open)) ERR-GAMES-NOT-ACTIVE)
    (var-set gladiator-games (+ (var-get gladiator-games) u1))
    (var-set arena-open true)
    (var-set prize-vault u0)
    (var-set fighter-count u0)
    (map-set arena-combatants (var-get gladiator-games) (list))
    (ok true)
  )
)

(define-public (enter-the-arena)
  (let (
    (current-games (var-get gladiator-games))
    (current-fighter-count (var-get fighter-count))
  )
    (asserts! (var-get arena-open) ERR-GAMES-NOT-ACTIVE)
    (asserts! (< current-fighter-count MAX-GLADIATORS) ERR-ARENA-FULL)
    (asserts! (not (has-gladiator-enlisted tx-sender)) ERR-ALREADY-ENLISTED)
    
    ;; Transfer entry cost from gladiator
    (try! (stx-transfer? ARENA-ENTRY-COST tx-sender (as-contract tx-sender)))
    
    ;; Add gladiator to arena
    (try! (add-fighter-to-arena tx-sender))
    (map-set gladiator-registration {games: current-games, fighter: tx-sender} true)
    (var-set fighter-count (+ current-fighter-count u1))
    (var-set prize-vault (+ (var-get prize-vault) ARENA-ENTRY-COST))
    
    ;; Check if games should conclude
    (if (is-eq (+ current-fighter-count u1) MAX-GLADIATORS)
      (begin
        (try! (crown-the-champion))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (crown-the-champion)
  (let (
    (current-fighter-count (var-get fighter-count))
    (total-gold (var-get prize-vault))
    (imperial-tax (/ (* total-gold IMPERIAL-TAX-PERCENT) u100))
    (champion-prize (- total-gold imperial-tax))
    (victorious-gladiator (determine-champion))
  )
    (asserts! (var-get arena-open) ERR-GAMES-NOT-ACTIVE)
    (asserts! (>= current-fighter-count MIN-GLADIATORS) ERR-NOT-ENOUGH-FIGHTERS)
    
    ;; Proclaim the champion
    (var-set champion-gladiator victorious-gladiator)
    
    ;; Transfer prize to champion
    (try! (as-contract (stx-transfer? champion-prize tx-sender victorious-gladiator)))
    
    ;; Transfer imperial tax to emperor
    (try! (as-contract (stx-transfer? imperial-tax tx-sender EMPEROR)))
    
    ;; Record in victory records
    (map-set victory-records (var-get gladiator-games) {
      champion-gladiator: victorious-gladiator,
      gold-prize: champion-prize,
      combatants: current-fighter-count,
      triumph-moment: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset arena state
    (var-set arena-open false)
    (var-set prize-vault u0)
    (var-set fighter-count u0)
    
    (ok victorious-gladiator)
  )
)

(define-public (emperor-crown-champion)
  (begin
    (asserts! (is-eq tx-sender EMPEROR) ERR-NOT-EMPEROR)
    (crown-the-champion)
  )
)

;; Emergency functions
(define-public (close-the-arena)
  (begin
    (asserts! (is-eq tx-sender EMPEROR) ERR-NOT-EMPEROR)
    (var-set arena-open false)
    (ok true)
  )
)

(define-public (emergency-treasury-seizure)
  (let ((arena-vault (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender EMPEROR) ERR-NOT-EMPEROR)
    (asserts! (not (var-get arena-open)) ERR-GAMES-NOT-ACTIVE)
    (try! (as-contract (stx-transfer? arena-vault tx-sender EMPEROR)))
    (ok arena-vault)
  )
)

;; Initialize contract
(var-set arena-open false)