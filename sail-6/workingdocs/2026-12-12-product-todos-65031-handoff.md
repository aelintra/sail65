# Session handoff — 2026-12-12 (open product TODOs → 6.5.0-31)

Picked up the open product TODOs from `workingdocs/README.md` and landed them in tree as **sail 6.5.0-31** (UNRELEASED).

## Deb built (2026-12-12)

- Builder: **`.93`** (`~/build/sail65-31/`, tar of Mac working tree — uncommitted).
- Artifact: `sail_6.5.0-31_all.deb` — sha256 `638eacbea48472dfddd99b469495bcadd15d40310504c3196d25a9368be716af`.
- Mac copy: `~/GiT/sail65/build/sail_6.5.0-31_all.deb` (gitignored if `build/` is ignored).
- `dpkg-deb`: **0** `workingdocs` entries; includes RINGALL once SQL, updated `srkFail2banMail.sh`, sndreg From-URI hint.
- **Not installed** yet — prefer first virgin install on **`.73`** (`sail65-install-01`); keep **`.70`** for SIPp. Then labs / BEACON / stage / ATLAS.

## Done in this tree

| TODO | Fix |
|------|-----|
| postinst 7601 race | Re-link helper if missing after prerm; wait 30s (was 15); after final `sv d`/`sv u`, wait again + `sudo -u www-data srkgenAst` + `core reload` |
| `srkFail2banMail` placeholders | Ignore `admin@yourco.com` / `admin@pbx3.com`; ignore `mailhub=mail` unless `mail` resolves |
| RINGALL self-loop | Factory outcome `Hangup` / class `101`; once `1797120000.db_v4_ringall_hangup.sql` for existing Operator rows |
| SND From-URI | Commented `from_user` / `from_domain` hint in both sndreg templates (not enabled by default) |
| fail2ban / noble-updates | postinst warns when `python3 -c 'import asynchat'` fails; README updated |

## Not done here (still open)

- **sailhpe RingGroup guard** (outcome resolving back to same group → busy/hangup) — other repo.
- Install sailhpe **6.5.0-2** on `.70` / `.177`.
- Build/ship **-31** deb; roll labs / BEACON / stage / ATLAS.
- CEDAR migration soak; BEACON outbound re-test; old pre-rewrite clones.
- Optional UI fields for trunk From-URI (hint only for now).

## Verify before ship

1. Build on `.93` or `.90`: `debuild --no-lintian -us -uc -b`.
2. Upgrade lab `.70` from -30 → -31; confirm postinst logs the end-of-postinst generator and `sark_pjsip_ready_*` mtimes refresh without hand regen.
3. On a factory-default (or placeholder SMTP) box: `srkFail2banMail.sh` must **remove** `sail-mail.conf`, not write it.
4. After reloader: `SELECT outcome,outcomerouteclass FROM speed WHERE pkey='RINGALL';` → Hangup / 101.
5. New SND trunk stub shows the commented From-URI hint.
