# Session handoff — 2026-12-15 (PJSIP BLF → 6.5.0-32)

## Problem (CHEMSPILL)

Mass `res_pjsip_exten_state` NOTICEs: state subscription failed — extension does not exist in context **`internal`**. Pre-existing (seen on **6.5.0-14**); volume spiked after reboot. Not a **-31** regression.

## Root cause

1. chan_sip had `subscribecontext=extensions`; PJSIP phone endpoints had empty `subscribe_context` → SUBSCRIBE used dial `context=internal` (no hints).
2. Dialplan hints hardcoded `SIP/` while `SIPDRIVER=PJSIP` and `chan_sip` noload.

## Fix (sail **6.5.0-32**)

- Templates: `subscribe_context=extensions` (phone + WebRTC; `etc/` + `cache/asterisk-platform/`).
- `xlatePjsipBuff`: inject if missing (existing per-phone stubs need no hand-edit).
- SIP-tech hints: use `$globals['SIPDRIVER']`.

Deb: `sail_6.5.0-32_all.deb` sha256 `f4c9e179…`. Lab gate on `.73` (inject + hint + **-31** downgrade drill) then CHEMSPILL.

## CHEMSPILL apply

- Backup: `/tmp/chemspill-pre-65032-20261215-212937/` (+ `asterisk-etc.tgz`).
- Rollback debs on host: `/tmp/sail_6.5.0-31_all.deb`, `/tmp/sail_6.5.0-32_all.deb`.
- Installed **-32**, Commit (`srkgenAst`). Quiet window (0 channels).

### Verify

- Endpoints: `subscribe_context: extensions`.
- Hints: **485** `PJSIP/`, **0** `SIP/`; many hints with Watchers (BLF live).
- Post-settle NOTICEs only for **missing BLF targets** in context `extensions` (dead buttons / absent exts) — wrong-context `internal` storm stopped.

## Back out

```bash
sudo apt-get install -y --allow-downgrades /tmp/sail_6.5.0-31_all.deb
sudo -u www-data /opt/sark/scripts/srkgenAst
# if needed: restore /tmp/chemspill-pre-65032-*/asterisk-etc.tgz then reload
```

## Follow-ups

- Packagecloud **-32** not published yet (GitHub yes after session-end commit).
- Residual missing-hint NOTICEs are data/phone-button hygiene — customer list in private ProxmoxDocs `2026-12-15-CHEMSPILL-blf-missing-targets.md` (also other findings).
- `.73` left on **-31** after drill.
