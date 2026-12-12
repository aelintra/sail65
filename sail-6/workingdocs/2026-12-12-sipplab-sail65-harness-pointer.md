# Pointer — sail65 SIPp harness

**2026-12-12:** Automated call tests for sail65 live in private **sipplabs** (`~/GiT/sipplab` → `aelintra/sipplabs`), not this public repo.

## Where to work

| Item | Path in sipplabs |
|------|------------------|
| Adapter | `targets/sail65/` |
| Pack IDs | `targets/sail65/pack-ids.txt` |
| Strategy / next tranche | `docs/TESTING.md`, `workingdocs/2026-12-12-sail65-testing-next-agent.md` |
| Handoff | `workingdocs/AGENT_HANDOFF.md` |
| Smoke (no DUT) | `./tests/smoke-harness.sh` |
| sail66 stub | `targets/sail66/` |

## Lab roles

- Domain: `sippuac` `192.168.1.139`
- Peer trunk UAS: `sippuas` `192.168.1.72` (px1 VMID **302**) — LAN only, not Magrathea EIP
- DUT: `sail65-app-01` `192.168.1.70`

## Product notes for harness agents

- **No DAHDI / no multicast** automation.
- **Hotdesk** under review — do not automate until decided.
- Next serious L1: groups/IVR/pickup/OC/queue + asserts + nightly gate (~15–22 engineer-days). Details in sipplabs next-agent doc.

Do not commit customer secrets or lab passwords here.
