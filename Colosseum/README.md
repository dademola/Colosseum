# Colosseum - Gladiator Arena Smart Contract

A decentralized combat sports competition system built on the Stacks blockchain, bringing the glory of ancient gladiatorial games to the modern world of DeFi.

## 🏛️ Overview

The Colosseum smart contract creates a trustless arena where gladiators can compete for glory and STX rewards. Players pay an entry fee to join the games, and a champion is randomly determined based on blockchain data, ensuring fair and unpredictable outcomes.

## ⚔️ Features

- **Decentralized Combat System**: No centralized authority controls the outcome
- **Fair Prize Distribution**: Champion receives the majority of the prize pool
- **Imperial Tax System**: 5% fee collected for arena maintenance
- **Maximum Capacity**: Up to 100 gladiators per game
- **Historical Records**: All victories are permanently recorded on-chain
- **Emergency Controls**: Emperor can manage arena operations

## 🎮 How It Works

1. **Arena Opening**: The Emperor opens the arena for new games
2. **Gladiator Registration**: Players pay 1 STX to enter the arena
3. **Combat Resolution**: When enough fighters join, a champion is randomly determined
4. **Prize Distribution**: Winner receives the prize pool minus imperial tax
5. **Victory Recording**: Results are stored permanently on the blockchain

## 💰 Economics

- **Entry Cost**: 1 STX (1,000,000 micro-STX)
- **Imperial Tax**: 5% of total prize pool
- **Champion Prize**: 95% of total prize pool
- **Minimum Players**: 2 gladiators required
- **Maximum Players**: 100 gladiators per game

## 🔧 Contract Functions

### Read-Only Functions

#### `get-arena-status()`
Returns the current state of the arena including:
- Current game number
- Arena open/closed status
- Prize vault amount
- Number of fighters
- Entry cost and maximum capacity

#### `get-current-combatants()`
Returns a list of all gladiators registered for the current game.

#### `has-gladiator-enlisted(fighter: principal)`
Checks if a specific gladiator is already registered for the current game.

#### `get-victory-record(games: uint)`
Retrieves historical victory data for a specific game number.

#### `get-arena-entry-cost()`
Returns the current entry cost (1 STX).

### Public Functions

#### `open-the-arena()`
**Caller**: Emperor only
Opens the arena for a new round of games. Resets all game state and increments the game counter.

#### `enter-the-arena()`
**Caller**: Any user
Allows a gladiator to join the current game by paying the entry fee. Automatically triggers combat resolution when maximum capacity is reached.

#### `crown-the-champion()`
**Caller**: Any user (when conditions are met)
Determines the champion and distributes prizes. Can be called when minimum fighters requirement is met.

#### `emperor-crown-champion()`
**Caller**: Emperor only
Allows the Emperor to manually trigger champion determination.

#### `close-the-arena()`
**Caller**: Emperor only
Emergency function to close the arena.

#### `emergency-treasury-seizure()`
**Caller**: Emperor only
Emergency function to withdraw all funds when arena is closed.

## 🎯 Champion Selection Algorithm

The champion is determined using a pseudo-random algorithm that combines:
- Block timestamp
- Current block height
- Total prize vault amount

This ensures outcomes are unpredictable but verifiable, making the system fair for all participants.

## 📊 Usage Examples

### Joining a Game (Clarity CLI)

```clarity
;; Check if arena is open
(contract-call? .colosseum get-arena-status)

;; Enter the arena (requires 1 STX)
(contract-call? .colosseum enter-the-arena)

;; Check current combatants
(contract-call? .colosseum get-current-combatants)
```

### Emperor Functions

```clarity
;; Open arena for new games
(contract-call? .colosseum open-the-arena)

;; Manually crown champion
(contract-call? .colosseum emperor-crown-champion)

;; Close arena
(contract-call? .colosseum close-the-arena)
```

## 🛡️ Security Features

- **Access Control**: Critical functions restricted to Emperor
- **Balance Checks**: Ensures sufficient funds before transfers
- **State Validation**: Prevents invalid state transitions
- **Double Registration Protection**: Users cannot join the same game twice
- **Emergency Controls**: Emperor can intervene if needed

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-EMPEROR | Caller is not the Emperor |
| 101 | ERR-ALREADY-ENLISTED | Gladiator already registered |
| 102 | ERR-ARENA-FULL | Maximum gladiators reached |
| 103 | ERR-INSUFFICIENT-GOLD | Insufficient STX balance |
| 104 | ERR-NOT-ENOUGH-FIGHTERS | Minimum fighters not met |
| 105 | ERR-GAMES-NOT-ACTIVE | Arena is closed |
| 106 | ERR-GOLD-TRANSFER-FAILED | STX transfer failed |

## 🚀 Deployment

1. Deploy the contract to Stacks blockchain
2. The deployer becomes the Emperor
3. Call `open-the-arena()` to start the first game
4. Players can begin entering with `enter-the-arena()`

## 📈 Game Flow

```
1. Emperor opens arena
   ↓
2. Gladiators pay entry fee and join
   ↓
3. When 2+ fighters present, champion can be crowned
   ↓
4. Random selection determines winner
   ↓
5. Prize distribution occurs
   ↓
6. Victory recorded on-chain
   ↓
7. Arena resets for next game
```

## 🏆 Victory Records

Each completed game creates a permanent record containing:
- Champion's address
- Prize amount won
- Total number of combatants
- Timestamp of victory

## 🔍 Monitoring

Track arena activity by monitoring these events:
- Arena opening/closing
- Gladiator registrations
- Champion crowning
- Prize distributions
