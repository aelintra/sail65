# Session end — 2026-12-15

## Cleanup

- **`sail_6.5.0-31_all.deb`** on GitHub `main` (`99e0941`); sha256 `638eacbe…`.
- **Packagecloud:** sail **6.5.0-31** published (operator, 2026-12-15).
- ARM builder **`arm-build-01` `.94`**; Domain **`sippuac` `.74`** / VMID **304** (pushed).

## Floor (unchanged)

| Host | Role | sail / sailhpe |
|------|------|----------------|
| `.70` | SIPp DUT | **6.5.0-31** / **-2** |
| `.73` | install mule | **6.5.0-31** / **-2** |
| `.177` Raspi65 | ARM soak (BEACON data; trunks off) | **6.5.0-31** / **-2** |
| `.72` sippuas | Peer UAS | — |
| `.74` sippuac | Domain phones | — |

## Next

1. Customer roll ATLAS / BEACON / CEDAR (Packagecloud **-31** live).
2. sipplabs: `dnd-cfim` assert rewrite; SND/RCV trunks.
