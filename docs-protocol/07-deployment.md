# 7. Deployment and live state

Chain: Monad mainnet, chain id 143. Compiler: Solidity 0.8.28, EVM `cancun`. No contract is a proxy. The full table of 133 listed addresses is in `../deployed/INDEX.csv`.

| Name | Address | Commit | Bytecode |
|---|---|---|---|
| `CentralRegistry` | `0x1310f352f1389969Ece6741671c4B919523912fF` | 111fa4f8e | Identical |
| `DAOTimelock` | `0x2677738657F27e1A3591E00AD7E5a78807688C08` | 111fa4f8e | Identical |
| `OracleManager`, listed, **inactive** | `0x32faD39e79FAc67f80d1C86CbD1598043e52CDb6` | 111fa4f8e | Identical |
| `OracleManager`, **active**, not listed | `0x65ADF8aE8420A58278De066593E6fF1713A137c5` | be57efa08 | Identical |
| `ChainlinkAdaptor`, **active**, not listed | `0x42B318abFDE82a43B3685eB65a5863B9367B22e1` | be57efa08 | Identical |
| 20 `MarketManagerIsolated`, 40 `DynamicIRM` | see INDEX.csv | 111fa4f8e | Identical |
| 16 `BorrowableCToken`, including the three main markets | see INDEX.csv | 111fa4f8e | Identical |
| 24 `BorrowableCToken`, older markets | see INDEX.csv | 259501768 | Identical |

Five listed contracts match no tested commit: the Redstone adaptor `0x0fA6…`, three zappers, and the wsrUSD `SimplePositionManager` `0x9bc31b2Ea33bD60fd606Bc2287fF65c3334071f7`. The last one is not registered in its market (`isPositionManager` is false).

The explorer source of the active `ChainlinkAdaptor` differs textually from commit be57efa08, although the compiled bytecode is identical.

## Main markets (2026-12-27, block 134,292,835)
| Market | MarketManager | Collateral cToken | Debt cToken |
|---|---|---|---|
| wsrUSD / AUSD | `0x627a15859d09C1550e2934991AA95aFc6896e3Ef` | `0x251B67Ae7e90fDc6a7B080Ee601913A8B2746A28` | `0x88e0994E8130EF72bf614CBBcF722839B167c8d1` |
| vUSD / AUSD | `0x2DB9AB1bB00d7000b21A2EbcE7D1a9b91F351E72` | `0x42369AFe4bA4225b800b8024Acc5F14f42A3836C` | `0x4806902Ec0320e5334c2B2679FFB58C830348F1c` |
| savUSD / AUSD | `0x4B0a39eCC3e5A5dA3ce6D492D4D255cD1F0209F7` | `0x2552232caBd544b67eEa900A951346D3272c7c2f` | `0xD1BFEA1728ffe98F515f26082fACfcc3341691D4` |

| Market | Collateral value | AUSD supplied | AUSD borrowed | Utilization |
|---|---|---|---|---|
| wsrUSD / AUSD | about $21.2M | 20,554,569 | 20,164,110 | 98.1% |
| vUSD / AUSD | about $26.2M | 225,028 | 217,666 | 96.7% |
| savUSD / AUSD | about $5.5M | 5,355,306 | 4,950,083 | 92.4% |

All 20 listed markets together hold about $84.5M of assets and $28.2M of debt.

## Registered markets missing from the official address page
The registry returns 31 market managers; 11 are not on the official page. Whole-token amounts, same date:

| Market | MarketManager | Collateral | Supplied | Borrowed |
|---|---|---|---|---|
| wsrUSD / USDC | `0x27a4fC8aa36d0ae896C85E8a34e80Fa061E8b4c4` | 39,816,282 | 43,057,138 | 42,178,771 |
| aguaUSDCgc / USDC | `0x00308C908d2FdF700CbBFeFCDabcF5325bF5eD92` | 8,785,747 | 7,078,535 | 6,422,017 |
| PT-USDat-14JAN2027 / AUSD | `0x7C6b999b99BEDD49CD666D24d56d673baC8c5878` | 1,962,779 | 2,106,858 | 1,765,516 |
| strUSD / AUSD | `0x3b085337249722F192061CA371eB50c6e56F51e9` | 2,125,795 | 1,430,772 | 1,288,726 |

The other seven hold less than 60,000 tokens each. Their bytecode was not compared.

## Price feeds
| Asset | Maximum age accepted | Source |
|---|---|---|
| wsrUSD | 1,920 s | `assetConfig` of the active adaptor |
| AUSD | 3,720 s | `assetConfig` of the active adaptor |
