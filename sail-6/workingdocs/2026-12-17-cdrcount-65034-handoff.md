# Session handoff — 2026-12-17 (Dashboard CDR counts → 6.5.0-34)

## Problem (CHEMSPILL)

After hot-applying **6.5.0-33** Adaptive ODBC CDR, `asterisk.cdr` populated and Dashboard counts showed, but Inbound was heavily inflated (`{"outbound":194,"inbound":1757,"internal":96}` for ~319 actual inbound calls).

## Root causes (`sarksplash/cdrcount.php`)

1. **Ring-group fan-out:** Asterisk 20 writes one CDR row per dialed destination leg for parallel `Dial(PJSIP/a&PJSIP/b&…)`. `cdrcount.php` used `COUNT(*)` with no deduplication (and `asterisk.cdr` has no `uniqueid`/`linkedid` column). Single inbound calls into a 13-member ring group wrote up to 14 rows for one `PJSIP/Gamma-*` channel.
2. **Outbound double-counted as inbound:** Outbound CLI rewriting puts a 10–11 digit CLI in `src`, so every `length(dst) > 5` row also matched `length(src) > 5`.
3. **Inbound DDIs / forwards counted as outbound:** Inbound calls ending in `mainmenu` still had the full DDI in `dst`, matching `length(dst) > 5`; forwarded/transferred legs had external `dst` on extension rows.
4. **Minor:** 5-digit numbers fell between `< 5` and `> 5`; `calldate > CURDATE()` excluded `00:00:00`.

## Fix (sail **6.5.0-34**)

Single-file change to `opt/sark/php/sarksplash/cdrcount.php` (no MySQL schema change):

- Load configured trunks from `sark.db` (`lineio` joined to `carrier`, excluding `DiD`/`CLID`/`Class`), release SQLite via `DB::closeInstance()`, and build wildcard-escaped `LIKE` patterns (`PJSIP/<name>-%`, `SIP/<name>-%` for SIP; `<tech>/<name>-%` for others; `peername` + `pkey`). Uses `dirname(__DIR__)` so Apache and CLI both work. Handles zero trunks cleanly.
- Single-pass query over `calldate >= CURDATE()`:
  - **Inbound:** `COUNT(DISTINCT channel)` where `channel` matches a trunk.
  - **Outbound:** `COUNT(DISTINCT dstchannel)` where `dstchannel` matches a trunk (all billable outbound trunk legs, including `Local/` and trunk-to-trunk forwards — operator preference).
  - **Internal:** `COUNT(DISTINCT channel)` where neither end matches a trunk, `channel` and `dstchannel` are non-empty, and `channel` is not `Local/%`.
- Default counts to `0` on MySQL error. Kept `Content-Type: application/json` omitted because `sarksplash/javascript.js` runs `JSON.parse(response)` on the jQuery `$.ajax` result.
- Note: `sarkphone/view.php` outbound history (`WHERE src = ?`) is also affected by outbound CLI rewriting (separate follow-up if needed).

## Build & verify

- Built on `arm-build-01` **`.94`**: `sail_6.5.0-34_all.deb` (bundles unpublished **-33** ODBC CDR + this fix).
  - SHA-256: `238c7448c7d6fda524fe7784c7ae6130cac2f499a8b9733ad84ff1893f373584`
  - **0** `workingdocs` entries in `.deb`.
  - Copied to Mac `~/GiT/sail65/build/sail_6.5.0-34_all.deb`. **Not yet published to Packagecloud.**
- Dry-run on lab **`.73`** (0 configured trunks): `{"outbound":0,"inbound":0,"internal":0}`.
- **CHEMSPILL hot-apply:** installed `/opt/sark/php/sarksplash/cdrcount.php` (`root:root` `0644`, backup `/tmp/cdrcount.php.pre-20261217.bak`). Still on sail **6.5.0-32** package (with **-33** ODBC + **-34** `cdrcount.php` hot-applied).
  - Before: `{"outbound":194,"inbound":1757,"internal":96}`
  - After (`www-data` CLI + local HTTPS): `{"outbound":140,"inbound":320,"internal":93}` (matched direct SQL ground truth). Operator confirmed Dashboard looks sensible.

## Next

1. Optional lab gate: install `sail_6.5.0-34_all.deb` on `.73` (`-33` → `-34`) and update ProxmoxDocs.
2. Publish `sail_6.5.0-34_all.deb` from Mac `build/` to Packagecloud (supersedes unpublished **-33**).
3. Roll **-34** to CHEMSPILL (full package so Commit/platform hooks are packaged), ATLAS, BEACON, CEDAR/DELTA.
