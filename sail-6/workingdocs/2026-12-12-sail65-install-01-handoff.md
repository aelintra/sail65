# Session handoff — 2026-12-12 (sail65-install-01)

Dedicated px1 guest for **repeatable sail65 installs** from a known no-sail state. **`.70` stays the SIPp DUT** — do not roll it for install loops.

## Built

| | |
|--|--|
| Guest | **`sail65-install-01`** VMID **303** · `192.168.1.73` · MAC `BC:24:11:25:D1:F8` |
| Host | `px1` `192.168.1.244` |
| Clone | Full from `tpl-ubuntu-2404-amd64` (100); `--ciuser tech`; 2 vCPU / 4 GiB / 16 G |
| Baseline | `baseline-ubuntu-2404-2026-12-12` (before any sail/sailhpe) |
| Smoke | SSH `tech@`; passwordless sudo; `dpkg` shows no sail packages |
| Vault | `ProxmoxDocs/lab/docs/vms/sail65/sail65-install-01.md` · inventory · lan · mkdocs · AGENT_HANDOFF |

## Reset

```bash
ssh root@192.168.1.244 'qm stop 303 && qm rollback 303 baseline-ubuntu-2404-2026-12-12 && qm start 303'
```

## Roles (do not blur)

| Host | Role |
|------|------|
| `.70` `sail65-app-01` | SIPp / call harness DUT |
| `.73` `sail65-install-01` | Virgin install / upgrade-from-clean soak |
| `.72` `sippuas` | Peer trunk UAS for SIPp |

## First virgin install (2026-12-12)

Followed product install doc **without Packagecloud** ( `-31` not published; Packagecloud sailhpe still `-1`):

1. `apt update` / `upgrade` / reboot  
2. `ssmtp` + `chmod +x /etc/ssmtp`  
3. `mariadb-server` (no `mysql_secure_installation` yet)  
4. disable ufw; `iptables` + `iptables-persistent`  
5. `dpkg -i sailhpe_6.5.0-2_amd64.deb sail_6.5.0-31_all.deb` + `apt-get install -f`  
6. reboot  
7. Alison extra sounds tarball (UK sounds deb needs Packagecloud)

### Results

| Check | Result |
|-------|--------|
| Packages | sail **6.5.0-31**, sailhpe **6.5.0-2** |
| Services after reboot | apache2, asterisk, shorewall, slapd, fail2ban, mariadb **active** |
| HTTPS | 302 → login.php |
| CDR | `asterisk.cdr` present |
| RINGALL | outcome **Hangup** (once SQL) |
| fail2ban mail | no `sail-mail.conf` (placeholders ignored) |
| sndreg tmpl | commented `from_user` / `from_domain` present |
| End-of-postinst generator | ran (`Re-running Asterisk generator after helper restart`) |
| Known noise | shorewall mid-postinst before `local.lan`; `sqlite_sequence` parse; asynchat warn though fail2ban **1.0.2-3ubuntu0.1** is healthy |

## Next

1. Operator: browser login + password change; optional `mysql_secure_installation`.
2. Rollback to baseline before the next virgin install loop.
3. Refine postinst asynchat warn (false positive on `ubuntu0.1`).
