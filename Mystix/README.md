# 🌟 Mystix - Ethereal Energy Cultivation Contract

An enchanted smart contract built on the Stacks blockchain that allows cultivators to channel STX energy and earn mystical essence rewards through a transcendent staking mechanism.

## ✨ Overview

Mystix is a DeFi staking protocol disguised as a mystical energy cultivation system. Users can "channel" their STX tokens into the sanctuary, where they accumulate "mystical essence" (rewards) over time. Long-term cultivators can achieve "transcendence" status for enhanced rewards.

## 🔮 Key Features

- **Energy Channeling**: Stake STX tokens to begin your cultivation journey
- **Mystical Essence**: Earn 5% annual base rewards on staked tokens
- **Transcendence System**: Double rewards after 150 days of cultivation
- **Flexible Withdrawals**: Withdraw staked tokens at any time
- **Emergency Functions**: Quick exit option for urgent situations
- **Grand Mystic Controls**: Administrative functions for contract management

## 📋 Contract Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `MIN-ENERGY-CHANNELING` | 1 STX | Minimum stake amount |
| `ASTRAL-PHASES-PER-DAY` | 144 | Blocks per day approximation |
| `TRANSCENDENCE-THRESHOLD` | 21,600 blocks | ~150 days to transcendence |
| `TRANSCENDENCE-AMPLIFIER` | 200% (2x) | Reward multiplier for transcended users |
| `BASE-ESSENCE-FLOW-RATE` | 5% | Annual base reward rate |

## 🎯 Core Functions

### For Cultivators (Users)

#### `channel-energy(amount)`
Begin or enhance your energy cultivation by staking STX tokens.

**Parameters:**
- `amount` (uint): Amount of STX to stake (minimum 1 STX)

**Requirements:**
- Sanctuary must not be sealed
- Amount must meet minimum threshold
- User must have sufficient STX balance

#### `gather-essence()`
Claim your accumulated mystical essence (rewards).

**Returns:**
- Amount of essence gathered (STX rewards)

**Features:**
- Automatically calculates pending rewards
- Updates transcendence status
- Applies transcendence multiplier if eligible

#### `release-energy(amount)`
Withdraw a portion of your staked energy.

**Parameters:**
- `amount` (uint): Amount of STX to withdraw

**Features:**
- Automatically claims pending rewards before withdrawal
- Maintains remaining stake if partial withdrawal
- Closes position completely if withdrawing full amount

#### `emergency-energy-dispersion()`
Emergency withdrawal that forfeits any unclaimed rewards.

**Use Case:**
- Quick exit when immediate liquidity is needed
- Bypasses normal reward claiming process

### For Grand Mystic (Admin)

#### `infuse-essence-pool(amount)`
Add STX to the reward pool to ensure liquidity for payouts.

#### `set-sanctuary-sealed(sealed)`
Seal or unseal the sanctuary (pause/unpause functionality).

#### `mystic-sanctuary-withdrawal(amount)`
Administrative withdrawal from contract balance.

## 📊 Read-Only Functions

#### `get-cultivation-info(cultivator)`
Returns cultivation details for a specific user:
- Channeled energy (staked amount)
- Cultivation start phase (block height)
- Last essence phase (last reward claim)
- Total essence gathered (lifetime rewards)

#### `get-transcendence-status(cultivator)`
Returns transcendence information:
- Transcendence status (true/false)
- Transcendence phase (when achieved)
- Total cultivation days

#### `calculate-pending-essence(cultivator)`
Calculates unclaimed rewards for a user.

#### `get-total-channeled-energy()`
Returns total STX staked across all users.

#### `get-essence-pool()`
Returns current reward pool balance.

#### `is-sanctuary-sealed()`
Returns whether the sanctuary is currently sealed.

## 💰 Reward Calculation

The reward system uses the following formula:

```
Base Essence = (Staked Amount × 5% × Blocks Since Last Claim) / (365 × 144 blocks/day)
Final Reward = Base Essence × Transcendence Multiplier
```

### Transcendence System

- **Threshold**: 150 days (~21,600 blocks) of continuous staking
- **Benefit**: 2x reward multiplier on all future earnings
- **Status**: Permanent once achieved (as long as stake remains)

## 🔒 Security Features

### Error Handling
- `ERR-NOT-GRAND-MYSTIC`: Unauthorized admin function access
- `ERR-INSUFFICIENT-ENERGY`: Insufficient funds or below minimum
- `ERR-NO-CULTIVATION-FOUND`: User has no active stake
- `ERR-ESSENCE-DRAINED`: Insufficient contract balance
- `ERR-ASTRAL-DISRUPTION`: General transaction failure
- `ERR-SANCTUARY-SEALED`: Contract is paused

### Access Controls
- Grand Mystic functions restricted to deployer
- User functions validate ownership and balances
- Emergency functions available to all users

## 🚀 Getting Started

### For Users

1. **Begin Cultivation**:
   ```clarity
   (contract-call? .mystic-sanctuary channel-energy u1000000) ;; Stake 1 STX
   ```

2. **Check Your Status**:
   ```clarity
   (contract-call? .mystic-sanctuary get-cultivation-info 'YOUR-ADDRESS)
   ```

3. **Claim Rewards**:
   ```clarity
   (contract-call? .mystic-sanctuary gather-essence)
   ```

4. **Withdraw Stakes**:
   ```clarity
   (contract-call? .mystic-sanctuary release-energy u500000) ;; Withdraw 0.5 STX
   ```

### For Administrators

1. **Fund Reward Pool**:
   ```clarity
   (contract-call? .mystic-sanctuary infuse-essence-pool u10000000) ;; Add 10 STX
   ```

2. **Pause Contract**:
   ```clarity
   (contract-call? .mystic-sanctuary set-sanctuary-sealed true)
   ```

## 📈 Economic Model

- **Staking Rewards**: 5% annual base rate
- **Transcendence Bonus**: 100% multiplier (total 10% APR)
- **Minimum Stake**: 1 STX
- **Lock Period**: None (flexible withdrawals)
- **Reward Frequency**: Continuous accrual, claim anytime

## 🔧 Technical Details

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token**: STX (native Stacks token)
- **Architecture**: Single contract with multiple data maps
- **Time Tracking**: Block height-based calculations

## ⚠️ Important Notes

1. **Reward Pool Dependency**: Rewards are paid from the essence pool funded by the Grand Mystic
2. **Block Time Variations**: Reward calculations assume 144 blocks per day
3. **Transcendence Permanence**: Once achieved, transcendence status persists while stake remains
4. **Emergency Exits**: Using `emergency-energy-dispersion` forfeits unclaimed rewards

## 🤝 Contributing

This contract is designed for mystical energy cultivation enthusiasts and DeFi yield farmers alike. The thematic overlay provides an engaging user experience while maintaining robust financial mechanics.