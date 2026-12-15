# Session end — 2026-12-12

## Shipped / lab floor

| Item | State |
|------|--------|
| sail **6.5.0-31** | On `main` (`65ca612`+); deb on GitHub as `sail_6.5.0-31_all.deb` (`99e0941`, sha256 `638eacbe…`); **Packagecloud-ready** |
| sailhpe **6.5.0-2** | On `.70` (amd64) + `.177` (arm64); publish with **-31** if possible (Packagecloud still **-1**) |
| `.73` `sail65-install-01` (303) | Install/reset mule; baseline `baseline-ubuntu-2404-2026-12-12`; virgin **-31** soak done |
| `.70` `sail65-app-01` (300) | **SIPp DUT only**; **-31** + snap `pre-sail-650-31`; pack **14/14** |
| Raspi65 `.177` | **-31** + sailhpe **-2**; BEACON trunks **active=NO** (never enable on lab) |

## Product in -31

- End-of-postinst `srkgenAst` (7601 race safety net)
- fail2ban mail ignores factory placeholders
- RINGALL factory/once → Hangup
- sndreg From-URI comment hint
- asynchat/fail2ban warn (over-broad on `ubuntu0.1` — polish later)

## sipplabs

- `dnd-cfim` assert rewrite TODO (product DND = CF-to-self → VM; harness must not expect SIPp call failure)
- SND/RCV registered-trunk pack TODO (unchanged)

## Next agent

1. Operator: upload **-31** (+ sailhpe **-2**) to Packagecloud.
2. Customer roll: ATLAS / BEACON / CEDAR (stage) as scheduled — keep BEACON lab trunks inactive.
3. Optional: browser first-login on `.73`; `mysql_secure_installation`; asynchat warn refine; sailhpe RingGroup guard.
