# Session handoff — 2026-12-12 (6.5.0-31 pre-Packagecloud gate)

## Done

| Gate | Result |
|------|--------|
| Commit / push | `65ca612` on `main` — sail **6.5.0-31** source |
| Deb | sha256 `638eacbe…`; **0** `workingdocs` entries |
| Virgin install `.73` | sailhpe **-2** + sail **-31** (no Packagecloud); HTTPS→login; CDR OK |
| Upgrade `.70` | **-30→-31** + sailhpe **-1→-2**; snap `pre-sail-650-31`; end-of-postinst regen ran |
| SIPp on `.70` | **14/14 PASS** (pack minus `dnd-cfim`) |
| ARM Raspi65 `.177` | **-30→-31** + sailhpe **-2**; BEACON trunks remain **active=NO** |

## `dnd-cfim` note (not a -31 blocker)

Harness historically wrote AstDB `/DND/<ext>`; **sarkhpe never reads that family**. Product `*18`/`*19` DND is CF-to-self via `cfim`. Even with `cfim` self-forward, SIPp `out-egress-ok` still sees a successful dialog (voicemail answers). Needs a harness assert rewrite (VM/Busy path), not a sail package hold.

sipplabs: lab-state updated to use `cfim` self-forward (pushed).

## Packagecloud publish

1. Upload **sail_6.5.0-31_all.deb** (and preferably **sailhpe 6.5.0-2** amd64+arm64 — Packagecloud still on sailhpe `-1`).
2. Smoke `apt install`/`upgrade` from Packagecloud on a reset `.73` when ready.
3. Then customer roll: ATLAS, BEACON, CEDAR/DELTA.

## Operator leftovers

- Browser password-change on `.73` (first login).
- Optional `mysql_secure_installation` on `.73`.
- Rewrite `dnd-cfim` SIPp assert.
