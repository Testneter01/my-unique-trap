# Gas Price Anomaly Detector Trap

## Overview
This trap detects excessive gas price premiums by monitoring when transaction gas prices significantly exceed the block's base fee. It identifies potential front-running attempts, priority fee manipulation, or unusual MEV activity where users are paying more than 2x the base fee. This matters because it can indicate network manipulation, sandwich attacks, or irrational bidding behavior that exploits other users.
## What makes it Unique
The trap detects individual transaction overpayment (when someone pays 2x+ the base fee), while most traps detect network-level patterns
- Monitor each transaction's gas premium
- Catches bots paying excessive gas to jump ahead
 - Identifies sandwich attacks and priority bidding
- Adapts to any network conditions automatically
 - Simple, deterministic, low gas cost.
- Discord name embedded in every alert hence creates accountability and enables collaboration
## Technical Details
- Monitors:
a. block.basefee (EIP-1559 base fee)
b. tx.gasprice (actual gas price paid by transaction)
c. Ratio calculation: (tx.gasprice / block.basefee)

- Triggers when:
a. Gas price ratio exceeds 2x threshold (gasPrice / baseFee > 2.0)
b. Version validation passes
c. Discord name is present

- Response:
a. Records anomaly with full metadata (base fee, gas price, ratio, block number, timestamp)
b. Stores in permanent on-chain history
c. Emits MismatchHandled event
d. Tracks total anomalies and last occurrence
e. Only accepts calls from authorized trap addresses

##Configuration 
-Threshold Multiplier: 2x (configurable)
-Sample Size: 5 blocks
-Standard Deviation Multiplier: 2 (for future statistical analysis)
-Discord Contact: defiengr05
-Version: 1

## Deployment
- Network: Hoodi Testnet (Chain ID: 560048)
- Trap: 0x3569227c55940490fdcac504ad7244ce16f164ce
- Response: 0xE3C7F4A9eaB46E25CDa64941ba7b0Fc0Ca30FFcD
## License
[Your license]
