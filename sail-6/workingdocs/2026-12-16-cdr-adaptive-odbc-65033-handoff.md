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

- Installed ODBC packages; hot-applied ensure script + confs (pre-deb).
- `isql sail-cdr` Connected; `odbc show` active connection; Adaptive ODBC registered.
- `channel originate Local/s@default application Wait 2` → row(s) in `asterisk.cdr`; `cdrcount.php` non-zero.

## Next

1. Build/publish **6.5.0-33**; roll CHEMSPILL (and others) — Dashboard should populate after new calls (historical MySQL stays empty unless backfilled from CSV).
2. Optional: one-shot CSV→MySQL backfill if customer wants today’s pre-upgrade counts in MySQL.
