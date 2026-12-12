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

## Open

- Roll **-30** to ATLAS first (it carries `/workingdocs` from -29), then `.70`, Raspi65, BEACON, stage mules.
- Operator: rotate the JUNIPER trunk credential that was public in the old history.
- Check/delete old clones on bzy54n, Kildare, px1.
