# 2026-12-11 — Customer anonymity history rewrite; 6.5.0-30 packaging fix

## What happened

Customer identities had leaked into this public repo (workingdocs, changelog, commit messages) and into the seven public `pbx3-oss` repos. All eight repos were rewritten with `git-filter-repo` (text, commit messages, and the committed `.deb` files) and then deleted and recreated on GitHub. Old commit SHAs now return "No commit found".

- **sail65:** history rewritten twice — the second pass replaced every committed `sail_6.5.0-*_all.deb` with a repack that has no `/workingdocs` (those debs had shipped the unanonymised docs). Repack keeps each deb's original compression. Dependabot + CodeQL default setup re-enabled. New `main` before today's fix: `3d02c43`.
- **pbx3-oss:** all seven repos recreated; branch protection, Pages (app.pbx3.com), Dependabot and open PRs restored. PR numbers restarted at #1 (old PR history archived privately in `pbx3-ops/pr-archive/`).
- **Clones re-pointed:** Mac (`~/GiT/sail65`, `~/GiT/pbx3-master/*`), golden, `.93` (`~/Git/sail65`). **Not checked:** bzy54n, Kildare, px1 — delete any old clones there and re-clone; **never push from an old clone** (it would restore the leaked history).
- Policy: `.cursor/rules/customer-anonymity.mdc` (always applied) + README § Customer anonymity. Codename map is private: `~/Documents/ProxmoxDocs/workingdocs/CUSTOMER_CODENAMES.md`.

## 6.5.0-30 (committed `e967ba7`, `main`)

- `debian/rules`: the top-level copy now skips `workingdocs/`, so the deb no longer installs `/workingdocs` on boxes. Upgrading to -30 removes the existing `/workingdocs`.
- Changelog entry is `UNRELEASED`.

## Deb shipped (2026-12-11 evening)

- Built on **`.93`** (`debuild --no-lintian -us -uc -b`): `sail_6.5.0-30_all.deb`, xz payload, sha256 `54b03bad8e65115eaa58e1f89ad1e4f9011a0593dffe6feffc1efc75fb9262d7`.
- `dpkg-deb` / `tar -t`: **0** `workingdocs` entries. Depends still `sailhpe (>= 6.5.0)` — **no sailhpe -3** (current **-2** is enough; no pending AGI changes).

## ATLAS deploy (2026-12-12)

- `-29` → `-30` on `<atlas-fqdn>` (`dpkg -i`); sailhpe stayed **6.5.0-2**.
- `/workingdocs` **removed** (was present from -29).
- Benign noise: `pjsip.conf` symlink exists; `sqlite_sequence` parse; MySQL `CREATE USER asterisk` exists.
- **postinst 7601 race again** despite the -29 `ss` wait — generator left `sark_pjsip_ready_*` stale until hand-run `sudo -u www-data sh /opt/sark/scripts/srkgenAst` + `core reload` (mtimes refreshed). Still open product TODO: end-of-postinst generator re-run.

## `.70` deploy (2026-12-12)

- `-28` → `-30` on `sail65-app-01`; sailhpe stayed **6.5.0-1**. `/workingdocs` removed.
- Same **7601 race**; hand `srkgenAst` + `core reload` (mtimes refreshed). Benign: `pjsip.conf` symlink, `sqlite_sequence`, `mysql: command not found`.

## Raspi65 + BEACON deploy (2026-12-12)

- **Raspi65** `.177`: `-29` → `-30`; `/workingdocs` removed; generator OK in postinst (no 7601 miss); `<beacon-trunk>` still **active=NO**.
- **BEACON**: `-28` → `-30` via new direct SSH (access in private `CUSTOMER_CODENAMES.md` only); `/workingdocs` removed; generator OK (`ready_*` refreshed in postinst); sailhpe stayed **-1**.

## Stage mules (2026-12-12)

- **CEDAR** `.61`: `-27` → `-30`; `/workingdocs` removed; **7601 race** → hand regen.
- **DELTA** `.60`: `-27` → `-30`; `/workingdocs` removed; generator OK; PHP `$cos` foreach warning in `srkGenClass` (partial-pass noise).

**-30 roll done** for planned hosts: ATLAS, `.70`, Raspi65, BEACON, CEDAR, DELTA.

## Open

- Operator: rotate the JUNIPER trunk credential that was public in the old history.
- Check/delete old clones on bzy54n, Kildare, px1.
- BEACON: remove temp sudoers drop-in when access no longer needed; outbound re-test still pending with customer.
- Product: end-of-postinst generator re-run (7601 race still on some upgrades).
