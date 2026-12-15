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

- Domain: `sippuac` `192.168.1.74` (px1 VMID **304**; was Parallels `.139`)
- Peer trunk UAS: `sippuas` `192.168.1.72` (px1 VMID **302**) — LAN only, not Magrathea EIP
- DUT: `sail65-app-01` `192.168.1.70`

## Product notes for harness agents

- **No DAHDI / no multicast** automation.
- **Hotdesk** under review — do not automate until decided.
- **Serious L1 pack IDs landed (2026-12-12):** ring/hunt/pickup/OC/queue/IVR + `scripts/sail65-assert.sh`. Pack is **15** IDs. Remaining: nightly LAN gate + provision wipe harden. Details in sipplabs `workingdocs/2026-12-12-sail65-serious-l1-handoff.md`.
- **TODO — registered trunks:** fixture is trusted-only. Add **SND** (we register out to Peer) and **RCV** (Peer registers in to DUT). Tracked in sipplabs `workingdocs/TODO.md`.

Do not commit customer secrets or lab passwords here.
