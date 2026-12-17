# Session handoff — 2026-12-16 (MySQL CDR via Adaptive ODBC → 6.5.0-33)

## Problem (CHEMSPILL)

Dashboard (sarksplash) Inbound/Outbound/Internal stayed at zero. `cdrcount.php` returned valid JSON zeros. MySQL `asterisk.cdr` existed (seeded) but had **0 rows**; CSV `Master.csv` had today’s calls.

## Root cause

`cdr_mysql` was removed in **Asterisk 19** (gone on 20). Ubuntu `asterisk-mysql` only ships `res_config_mysql.so`. SAIL still queried MySQL for Dashboard / phone history with nothing writing rows. Replacement is **`res_odbc` + `cdr_adaptive_odbc`**.

## Fix (sail **6.5.0-33**)

- Depends: `unixodbc`, `odbc-mariadb`
- `/opt/sark/scripts/srkEnsureCdrOdbc.sh` — `/etc/odbc.ini` `[sail-cdr]`, includes for `res_odbc.conf` + `cdr_adaptive_odbc.conf`
- `sark_res_odbc.conf` + `sark_cdr_adaptive_odbc.conf` (`alias start => calldate`)
- Commit / postinst / platform restore run the ensure script; drop obsolete `noload => cdr_mysql`
- Widen `amaflags` to `varchar(45)` for adaptive writes

## Lab gate (.73)

- Built on `arm-build-01` `.94`: `sail_6.5.0-33_all.deb` sha256 `ac4ef233…` (0 `workingdocs` in package).
- Installed **-33** on `.73` (`--force-confnew`); ODBC connected; test originates write `asterisk.cdr`; `cdrcount.php` non-zero.
- Source on GitHub `main` (`184f08e`). Deb artifact on builder `~/Git/sail65/sail_6.5.0-33_all.deb` (local builder commit not pushed — scp from `.94` for Packagecloud / Mac).

## CHEMSPILL (live)

- Hot-applied **-33** ODBC path (deps + `srkEnsureCdrOdbc.sh` + confs + module reload) while still on sail **6.5.0-32** package.
- `isql` / `odbc show` Connected; Adaptive ODBC registered. MySQL started at **0** (box quiet at apply time).
- **2026-12-17 update:** operator confirmed `asterisk.cdr` is now being populated and Dashboard is displaying counts. However, **inbound count looks incorrect** — deferred to next session (compare live `asterisk.cdr` rows against `cdrcount.php` `length(src) > 5` / `length(dst) > 5` heuristic).
- Full `apt install` of **-33** still recommended when Packagecloud/artifact available (ships platform copies + Commit hook).

## Next

1. Next session: inspect CHEMSPILL `asterisk.cdr` vs `sarksplash/cdrcount.php` to verify/fix inbound count discrepancy.
2. Operator: scp `sail_6.5.0-33_all.deb` from `.94` → Packagecloud (+ optional GitHub artifact).
3. Roll ATLAS / BEACON / CEDAR after publish (and any inbound-count fix).
4. Optional: CSV→MySQL backfill for pre-fix counts; also minor `cdr-mysql-setup.sql` polish (`CREATE USER IF NOT EXISTS` to silence harmless `ERROR 1396` on upgrade).
