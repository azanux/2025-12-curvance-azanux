# Vendored libraries

Exact commits pinned by Curvance at `111fa4f8e`, trimmed to their Solidity sources and licences. They are copied here because some tools clone submodules at their latest version, which does not compile.

| Library | Commit |
|---|---|
| forge-std | `ee93fdc45d1e5e4dee883afe0103109881a83549` |
| openzeppelin-contracts | `69c8def5f222ff96f2b5beff05dfba996368aa79` |
| pendle-core-v2-public | `8240517c021c5a14e309691bd01fb326e93dea64` |
| pigeon | `a105539b515b83a937116f9b2520d9902b6889b7` |
| solady | `834bbc4fd366ca8bce8c532a0e3b34eca6be709c` |

Redstone is absent: its pinned commit no longer exists upstream. `foundry.toml` skips the three contracts that need it.
