# Session handoff — 2026-12-10 (BEACON trunk + STATICIPV4 bind, sail 6.5.0-28)

Customer **BEACON** (arm64 Pi, sail **6.5.0-27**, sailhpe **6.5.0-1**) could not dial in or out on voip-unlimited trunk `<beacon-trunk>`. Fixed on the box; product fix built as **6.5.0-28** and soaked on Raspi65 `.177`. Customer SSH details: operator / ProxmoxDocs (not here). Customer login user has temporary passwordless sudo via a `/etc/sudoers.d/90-*-nopasswd` drop-in (remove when done).

## Root causes (customer)

| Symptom | Cause | Fix |
|---------|-------|-----|
| Inbound to 401 → voicemail; ext→ext fails | Network panel **STATICIPV4** `.250` added as `/32` beside DHCP `.142`. Phones provisioned to `.250` (opt66), but PJSIP transports bound `0.0.0.0`, so Asterisk sourced INVITE/OPTIONS/NOTIFY from `.142`. Snom D735 "Filter packets from registrar" → **`403 Use Proxy`**. | Customer removed static IP; box now DHCP-only (reservation `.250`). Product fix below. |
| Outbound fails in ~1 s | voip-unlimited **`403 Spoofed From-URI Detected`** — From was `"Ext401" <sip:401@192.168.x.x>`. | Added to trunk stub `/etc/asterisk/sark_pjsip_<beacon-trunk>_trunk.conf` (endpoint section): `from_user=<beacon-trunk>`, `from_domain=sip.voip-unlimited.net`. Verified calls connect. |

Notes:
- The generator builds trunks from the **stub file**, not `lineio.pjsipuser`.
- Customer stub had CRLF (pre-28 edit box); `outbound_auth=` hand fix from 2026-12-09 still present, but the box's `sark_pjsip_trunk_sndreg.tmpl` is still the -27 `auth=` version until -28 is installed.
- 409 line on the Snom at `.172` fails REGISTER auth (password mismatch) — customer to fix.
- 401 voicemail was full (100); customer cleared it.

## Product fix in 6.5.0-28 (`srkGenClass`)

- `genPjsipTransport()` binds `transport-udp/tcp/tls` to **STATICIPV4** when it is a valid IPv4 **and** present on an interface (`ip -4 -o addr`); else `0.0.0.0`. WSS untouched (listener is `http.conf`). Done in the generator (regex on `bind=`), so installs with an older/LE-edited `sark_pjsip_transport.tmpl` are covered.
- If the generated `bind=` lines differ from the previous transport file, Commit runs `core restart when convenient` instead of `reload` (transport binds are not reloadable).

## Build / soak

- Built `sail_6.5.0-28_all.deb` on **`.90`** (`~/build/sail65/`, tar of working tree) — ARM builder `.93` was not answering. sha256 `43fb43ef2072776e8545b84b2c784ab476e4d668fad4bca70756a9187a07e2b7`. `debuild` errors at `.changes` because tracked `debian/files` lists `-14 arm64` buildinfo; the `.deb` is fine.
- **Raspi65 `.177`**: upgraded -27 → -28 (pre-upgrade tar `~/raspi65-lab-pre628-20261210.tgz`). Restored fresh customer backup `sarkbak.1796921410.zip` CLI-mirroring the Backup panel, with Asterisk stopped and customer trunk **`<beacon-trunk>` set `active=NO`** before regen — **never enable it on the Pi** (would steal the customer's registration/inbound).
- STATICIPV4 test with Snom (filter on, 401) + 2 Yealinks ("Accept SIP Trust Server Only" — enabled by default, 402/403):
  - Set `.72` via Network panel + Commit → binds `192.168.1.72` (udp/tcp/tls), wss `0.0.0.0`, Asterisk restarted. All phones registered to `.72`, qualify OK, calls 401↔402, 403→401, voicemail OK, no 403s.
  - Commit with no bind change → reload only (binds kept).
  - Cleared static IP + Commit → `.72` removed, binds back to `0.0.0.0`, Asterisk restarted; phones back on `.177`.

## Found during restore — fixed in 6.5.0-29

1. **LDAP restore wiped `/var/lib/ldap` before `slapadd`.** Customer ldif suffix `dc=nodomain` vs Pi `dc=sark,dc=local` → slapadd failed → empty directory. -29 copies `/var/lib/ldap` to `/var/lib/ldap.prerestore` first and puts it back if slapadd fails; the log says `LDAP restore FAILED (backup suffix …)` / `LDAP Directory PRESERVED`.
2. Backup restore did not run `srkFixSndregTrunkAuth.sh`, so pre-28 trunk stubs with endpoint `auth=` came back unfixed. -29 runs it after the Asterisk files restore.
3. Tracked `sail-6/debian/files` was stale (broke `debuild` at `.changes`). Now untracked + gitignored.
4. **postinst helper race** (found installing -28 on `.70`): prerm stops `srk-ua-helper`; the reloader's generator hit `Connection to 127.0.0.1:7601 failed` and left `sark_pjsip_ready_*` stale. -29 postinst does `sv u srk-ua-helper` and waits (≤15 s, via `ss`) for `127.0.0.1:7601` to listen. `.70` was fixed by hand (`sudo -u www-data srkgenAst`).
5. Not fixed: `postinst` line ~562 `mysql: command not found` (since 2022; harmless without MySQL).

## 6.5.0-29 (2026-12-10)

- Built on `.90`; sha256 `281b4fae423cf9a52251241649c496b86249721d598b28fe4406b7b4b1985f4b`; `debuild` rc 0.
- **Raspi65 `.177`** -28 → -29: no 7601 error, `ready_*` regenerated, postinst migration fixed `<beacon-trunk-2>` endpoint `auth=`; 401/402/403 Avail.
- Backup panel tests on `.177` (crafted zips from the Pi's own config, customer trunk inactive):
  - zip with customer `dc=nodomain` ldif, LDAP only → `LDAP restore FAILED (backup suffix dc=nodomain is not served by this system)` / `PRESERVED`; 3 entries kept, slapd up.
  - zip with `dc=sark,dc=local` ldif + <beacon-trunk-2> stub carrying `auth=` (CRLF), Asterisk files + LDAP → both `RESTORED`, `SAIL Asterisk platform files reapplied`; stub came back `outbound_auth=`, CR stripped; `<beacon-trunk>` `from_user`/`from_domain` kept.
- `.177` admin password: the customer DB restore had brought the customer's admin hash; reset to a lab password (operator knows it).

## Deployed to BEACON (2026-12-10 17:40 UTC)

- Idle box; pre-upgrade backup `sarkbak.1796924368.zip`; `dpkg -i sail_6.5.0-28_all.deb` rc 0.
- `srkFixSndregTrunkAuth.sh` rewrote the trunk stubs (CR strip only — `outbound_auth`, `from_user`, `from_domain` kept); box `sndreg` template now `outbound_auth=`. Live endpoint: `auth` empty, `outbound_auth`/`from_*` set; trunk registered; 401/402/407/408 Avail; binds `0.0.0.0` (no static IP); `sark_moh.conf` asterisk 664.
- Benign install noise: `pjsip.conf` symlink exists; `sqlite_sequence` dump parse error; MySQL `CREATE USER asterisk` exists.
- **Inbound** DDI → 401 verified (17:47). **Outbound not re-tested** — customer gone for the day (UK). Endpoint config is identical to the outbound-verified state from earlier today.
- Removed `sark.db.pre-fromuser-*`.

## Next

1. Customer: confirm an **outbound** call from 401 after -28.
2. Remove the temporary `/etc/sudoers.d/90-*-nopasswd` drop-in on BEACON when access is no longer needed.
3. 409 line on Snom `.172`: fix password on the phone (customer not concerned for now).
4. Roll **-29** to `.70`, BEACON (next visit) and stage mules.
