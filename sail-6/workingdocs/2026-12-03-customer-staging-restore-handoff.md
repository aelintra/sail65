# Session handoff — 2026-12-03 (customer staging restore + Commit perms)

Customer migration soak on Proxmox `px1`: restore old-sail sarkbaks onto fresh sail **6.5.0-27**, plus a Commit failure fix after Asterisk restore.

Lab inventory/IPs: **`~/Documents/ProxmoxDocs/`** only (never GitHub).

## Built / exercised

| Guest | VMID | IP | Backup | Result |
|-------|------|-----|--------|--------|
| `stage-CEDAR` | **401** | `.61` | `customer/<CEDAR>/sarkbak.1796270401.zip` (~32 M) | **Lab pass** — 15 exts / 25 lineio; LDAPBASE `dc=sark,dc=local`; chan_sip→PJSIP; Shorewall recovered; preferred **first cutover candidate** |
| `stage-DELTA` | **400** | `.60` | `customer/<DELTA>/sarkbak.1796270401.zip` (~59 M) | **Partial pass** — 78 exts / 120 lineio; LDAPBASE AWS-era in globals after restore; Commit OK after perms fix |

Both: clone tpl **100**, `tech@`, 2/4 GiB/**32 G**, sailhpe **6.5.0-1** + sail **6.5.0-27**, snaps `baseline-ubuntu-2404-2026-12-03` + `pre-restore-sail-650-27`. Keep **`sail65-app-01` (.70)** clean.

Vault pages: `ProxmoxDocs/lab/docs/vms/stage/stage-CEDAR.md`, `stage-DELTA.md`.

## Restore mule recipe (repeatable)

1. Clone tpl 100 → stage band VMID **400–449** / IP **`.60–.69`**; baseline snap; install sail floor; slapd `sark.local`; pre-restore snap.
2. Copy latest zip from USB via CT **123** / host `/mnt/px1-usb1/customer/{code}/`.
3. CLI mirror of Backup UI: DB → `srkV4reloader`; Asterisk → `srkEnsureAsteriskPlatform`; greetings/vmail/LDAP as present; then **`srkgenAst`** (PJSIP endpoints empty until regen).
4. Post-restore often needed: `SIPDRIVER=PJSIP` if customer was chan_sip; Shorewall `stoppedrules` NUL gunk / empty `shorewall.conf` / `STARTUP_ENABLED`; LDAP ldif may be AWS suffix while globals stay `sark.local`.

## Product fix (this tree — not yet a new deb)

Commit after restore failed: `Could not open file sark_moh.conf!`

- Cause: zip/`cp -a` as root + `sudo srkgenAst` left `/etc/asterisk/sark_moh.conf` **root:root 644**; UI Commit is **www-data** (group `asterisk`) and needs **664**.
- Fix in source:
  - [`srkGenClass`](../opt/sark/php/srkGenClass) — `checkFileIsWriteable` repairs unwritable existing files; `genMoh()` uses it + post-write chown/chmod.
  - [`sarkbackup/view.php`](../opt/sark/php/sarkbackup/view.php) — Asterisk restore `chown -R` + `chmod 664`/`755`.
- Hot-patched onto `.60` / `.61`. Operator confirmed Commit works on DELTA.
- **Still need** sail deb bump (e.g. **6.5.0-28**) so rebuilds pick this up.

## Open / next

1. Desk soak on **CEDAR** `.61` (first migration candidate); optional EMBER next stage guest.
2. Package **6.5.0-28** with the Commit/restore perms fix; install on stage mules (or rely on hot-patch until then).
3. LDAPBASE / slapadd naming-context for AWS-era dumps (DELTA) — Directory follow-up.
4. Prior TODOs unchanged: sailhpe **-2** on `.70`/`.177`; ATLAS → **-27**.
