# 2026-12-11 — Customer anonymity history rewrite; 6.5.0-30 packaging fix

## What happened

Customer identities had leaked into this public repo (workingdocs, changelog, commit messages) and into the seven public `pbx3-oss` repos. All eight repos were rewritten with `git-filter-repo` (text, commit messages, and the committed `.deb` files) and then deleted and recreated on GitHub. Old commit SHAs now return "No commit found".

- **sail65:** history rewritten twice — the second pass replaced every committed `sail_6.5.0-*_all.deb` with a repack that has no `/workingdocs` (those debs had shipped the unanonymised docs). Repack keeps each deb's original compression. Dependabot + CodeQL default setup re-enabled. New `main` before today's fix: `3d02c43`.
- **pbx3-oss:** all seven repos recreated; branch protection, Pages (app.pbx3.com), Dependabot and open PRs restored. PR numbers restarted at #1 (old PR history archived privately in `pbx3-ops/pr-archive/`).
- **Clones re-pointed:** Mac (`~/GiT/sail65`, `~/GiT/pbx3-master/*`), golden, `.93` (`~/Git/sail65`). **Not checked:** bzy54n, Kildare, px1 — delete any old clones there and re-clone; **never push from an old clone** (it would restore the leaked history).
- Policy: `.cursor/rules/customer-anonymity.mdc` (always applied) + README § Customer anonymity. Codename map is private: `~/Documents/ProxmoxDocs/workingdocs/CUSTOMER_CODENAMES.md`.

## 6.5.0-30 (committed `e967ba7`, `main`)

- `debian/rules`: the top-level copy now skips `workingdocs/`, so the deb no longer installs `/workingdocs` on boxes. Upgrading to -30 removes the existing `/workingdocs`.
- Changelog entry is `UNRELEASED`. Test build on `.93` (`dpkg-buildpackage -us -uc -ui -b`): OK, 0 `workingdocs` entries.
- **Deb not built/committed yet.** -27..-29 debs were zstd; `.93` (Debian 11) builds xz — either is installable on noble.

## Open

- Build + commit `sail_6.5.0-30_all.deb`; roll to ATLAS first (it carries `/workingdocs` from -29), then `.70`, Raspi65, BEACON, stage mules.
- Operator: rotate the JUNIPER trunk credential that was public in the old history.
- Check/delete old clones on bzy54n, Kildare, px1.
