# 8. Glossary

| Term | Meaning |
|---|---|
| Adaptor | Contract that reads one type of price feed for `OracleManager` |
| Auction liquidation | Liquidation using an incentive set for one transaction by an auction caller |
| Bad debt | Debt that the borrower's collateral cannot cover |
| BPS | Basis points; 10000 = 100% |
| Close factor | Share of the debt that one liquidation can repay |
| Correlated market | Market whose two tokens should move together, with higher limits |
| cToken | Share token of one asset in one market |
| Debt index | Growing multiplier that applies interest to every debt |
| Delegate | Address allowed by a user to act for that user |
| Elevated permissions | Timelock or emergency council rights |
| Hard liquidation | `lFactor` = 1e18; maximum size and penalty |
| Hold period | 20 minutes after a borrow or collateral post |
| IRM | Interest rate model |
| `lFactor` | Liquidation factor, 0 (healthy) to 1e18 (hard) |
| Position manager | Contract that performs leverage and deleverage |
| Posted collateral | Shares committed to back a debt |
| Soft liquidation | `lFactor` between 0 and 1e18 |
| Utilization | Borrowed assets divided by available plus borrowed assets |
| Vertex | Utilization at which the rate slope increases |
| Vesting | Gradual recognition of interest over a rate period |
| Zapper | Contract that swaps, then deposits or repays |
