# Session end — 2026-12-15

## Cleanup

- **`sail_6.5.0-31_all.deb`** is on GitHub `main` (`99e0941`) — was missing earlier (source-only); sha256 `638eacbe…`.
- ARM builder docs already point at **`arm-build-01` `.94`** (`ebab14d`, unpushed until this close).
- sipplabs Domain already **`sippuac` `.74`** / VMID **304** (`7abd626`, unpushed until this close); public sail65 harness pointer updated to match.

## Floor (unchanged)

| Host | Role | sail / sailhpe |
|------|------|----------------|
| `.70` | SIPp DUT | **6.5.0-31** / **-2** |
| `.73` | install mule | **6.5.0-31** / **-2** |
| `.177` Raspi65 | ARM soak (BEACON data; trunks off) | **6.5.0-31** / **-2** |
| `.72` sippuas | Peer UAS | — |
| `.74` sippuac | Domain phones | — |

## Next

1. Packagecloud: publish **-31** (+ sailhpe **-2**).
2. Customer roll ATLAS / BEACON / CEDAR.
3. sipplabs: `dnd-cfim` assert rewrite; SND/RCV trunks.
