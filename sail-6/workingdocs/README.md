# workingdocs

Agent/session handoff notes for SAIL 6.5 work. Keep entries dated and factual so the next agent can continue without re-discovering context.

Do **not** store secrets (sudo passwords, AMI secrets, customer credentials) here.

## Customer anonymity (mandatory)

This repo is **public**. Every agent and every commit must anonymise customers — in workingdocs, other docs, code comments, changelogs, **commit messages**, and branch names.

- Refer to customer sites by **codename only** (**ATLAS**, **BEACON**, **CEDAR**, **DELTA**, **EMBER**, …). New customer → add a codename to `~/Documents/ProxmoxDocs/workingdocs/CUSTOMER_CODENAMES.md` (private, never GitHub) **before** writing about it here.
- Never write: customer or company names, customer box hostnames/FQDNs, public IPs, trunk/DDI/account numbers, tenant or SIP domains, SSH key-file names, sarkbak paths that embed a customer code, or customer login usernames. Use placeholders (`<atlas-fqdn>`, `<beacon-trunk>`, `<public IP>`, …).
- Fine to name: carriers/vendors (Magrathea, voip-unlimited), phone makes, lab hosts (`.70`, Raspi65, px1), and SAIL product defaults.
- **If in doubt whether a name refers to a customer, stop and ask the operator** before writing or committing it.
- Before committing, grep the diff for customer names from the codename map. A leak that is pushed needs a history rewrite (done once, 2026-12-11).

## Lab source of truth (mandatory)

**Proxmox lab inventory, IPs, VM pages, and CoP live only in:**

`~/Documents/ProxmoxDocs/` (local/iCloud — **never GitHub**)

| Need | Path |
|------|------|
| Agent entry | `~/Documents/ProxmoxDocs/workingdocs/AGENT_HANDOFF.md` |
| Repo map | `~/Documents/ProxmoxDocs/workingdocs/REPOS.md` |
| Vault (MkDocs) | `~/Documents/ProxmoxDocs/lab/docs/` |
| Compat symlink | `~/LocalGit/lab` → that `lab/` |

**Every agent that creates, changes, or retires a sail65 lab VM / IP / package-on-host must update ProxmoxDocs in the same session** (VM page + `lab/docs/vms/inventory.md` + `lab/docs/network/lan.md` + `workingdocs/AGENT_HANDOFF.md`). Then mirror the host table / open TODOs here. Do not invent parallel IP lists that drift from the vault.

Hypervisor: **`px1`** `192.168.1.244` (SSH `root@`). Default clone: tpl **100** `tpl-ubuntu-2404-amd64`, `--ciuser tech`, band VMID **300–349** / IP **`.70–.89`**.

## Lab hosts (current)

| Role | Host | Access |
|------|------|--------|
| **sail65 lab PBX** | `192.168.1.70` (`sail65-app-01`, VMID **300** on px1) | SSH `tech@192.168.1.70`. **Passwordless sudo**. sail **6.5.0-30** + sailhpe **6.5.0-1** ( **-2** built, not installed ). Baseline `baseline-ubuntu-2404-2026-11-30`. Vault: `ProxmoxDocs/lab/docs/vms/sail65/sail65-app-01.md`. SIPp harness: private `sipplabs` `targets/sail65/` (see [pointer](./2026-12-12-sipplab-sail65-harness-pointer.md)). |
| **sipplab Peer (trunk UAS)** | `192.168.1.72` (`sippuas`, VMID **302** on px1) | SSH `tech@`. SIPp Peer for sail65 tests — vault `ProxmoxDocs/lab/docs/vms/sipplab/sippuas.md`. |
| **sail66 lab mule** | `192.168.1.71` (`sail66-app-01`, VMID **301** on px1) | SSH `tech@`. sail floor **6.5.0-27** + `/opt/sail66api` `:44300` + SPA `/sark66/`. Parallel track — see `~/GiT/sail66-master/workingdocs/AGENT_HANDOFF.md`. Vault: `ProxmoxDocs/lab/docs/vms/sail66/sail66-app-01.md`. |
| **Customer staging (CEDAR)** | `192.168.1.61` (VMID **401**) | SSH `tech@`. sail **6.5.0-30**. **Lab pass** — preferred first migration candidate. Vault: ProxmoxDocs stage page for VMID 401. |
| **Customer staging (DELTA)** | `192.168.1.60` (VMID **400**) | SSH `tech@`. sail **6.5.0-30**. Partial pass (LDAPBASE AWS-era). Vault: ProxmoxDocs stage page for VMID 400. |
| **sail65 Pi (ARM64)** | `192.168.1.177` (`Raspi65`) | SSH `tech@192.168.1.177`. **Passwordless sudo**. sail **6.5.0-30** + sailhpe **6.5.0-1** arm64 ( **-2** built, not installed ). **Holds BEACON customer data** (2026-12-10) — trunk `<beacon-trunk>` **inactive, keep it so**. LDAP re-seeded (`dc=sark,dc=local`, 3 entries); admin password reset to a lab one (customer hash came with the restore). DHCP `.177` — reserve MAC `dc:a6:32:f2:51:d2`. Vault: `ProxmoxDocs/lab/docs/hosts/raspi65.md`. |
| **Deb builder (ARM)** | `192.168.1.93` (`deb11-1`, Parallels) | SSH `tech@192.168.1.93`. `Architecture: all` sail debs: `cd ~/Git/sail65/sail-6 && debuild --no-lintian -us -uc -b`. Push git from Mac. Sync with `tar`/`scp` (no Mac `rsync`). |
| **Deb / CAGI builder (amd64)** | `192.168.1.90` (`pbx3-cagi-build-01`, VMID **800** on px1) | SSH `tech@192.168.1.90`. Prefer for amd64 tooling; sail `.deb` is `all` so ARM builder also fine. |
| ATLAS cloud EC2 (customer/prod soak) | `<atlas-fqdn>` (`<atlas-eip>`) | Key + FQDN in ProxmoxDocs; SSH as `ubuntu`. sail **6.5.0-30** + sailhpe **6.5.0-2** (2026-12-12; `/workingdocs` removed). **Not** a px1 lab role. |

### Retired (do not use for sail65 lab)

| Old | Notes |
|-----|-------|
| `192.168.1.78` | Former ARM builder IP — vacated; use **`.93`**. |
| `192.168.1.135` (`ubu2204arm`) | ATLAS lab Parallels — retired with old test fleet. |
| `192.168.1.130` (`adler`) | Retired with old test fleet. |
| `192.168.1.12` (`retired-test-host`) | Retired with old test fleet. |

## Latest handoff

- [2026-12-12-sipplab-sail65-harness-pointer.md](./2026-12-12-sipplab-sail65-harness-pointer.md) — SIPp serious L1 pack IDs green (15); work in private `sipplabs`.
- [2026-12-11-history-rewrite-and-6.5.0-30-handoff.md](./2026-12-11-history-rewrite-and-6.5.0-30-handoff.md) — Customer-anonymity history rewrite; **6.5.0-30** stops shipping `workingdocs/`; roll complete (ATLAS, labs, BEACON, stage mules).
- [2026-12-10-beacon-bind-fromuser-handoff.md](./2026-12-10-beacon-bind-fromuser-handoff.md) — BEACON: STATICIPV4 vs PJSIP `0.0.0.0` bind (Snom `403 Use Proxy`) + voip-unlimited `from_user`; **6.5.0-28** built (bind fix) and soaked on Raspi65 with customer restore; **6.5.0-29** restore/postinst fixes.
- [2026-12-03-customer-staging-restore-handoff.md](./2026-12-03-customer-staging-restore-handoff.md) — px1 stage **CEDAR** (pass) + **DELTA** (partial); Commit/`sark_moh.conf` perms fix in tree (hot-patched; needs **-28** deb).
- [2026-12-03-sailhpe-6502-and-session-close.md](./2026-12-03-sailhpe-6502-and-session-close.md) — sailhpe **6.5.0-2** rebuilt (peername + outboundClip); labs still on sailhpe **-1**; API Laravel DoS fixed.
- [2026-12-03-session-end-handoff.md](./2026-12-03-session-end-handoff.md) — Earlier close same day; lab floor sail **6.5.0-27** on `.70` + Raspi65 `.177`.
- [2026-11-30-raspi65-sail65-install-handoff.md](./2026-11-30-raspi65-sail65-install-handoff.md) — **Raspi65** `.177` arm64: sail **6.5.0-27**; noble-updates; LDAP seeded.
- [2026-11-30-px1-sail65-app-01-handoff.md](./2026-11-30-px1-sail65-app-01-handoff.md) — First sail65 on Proxmox `px1`: clone **300** / `.70`, install **6.5.0-27**; ProxmoxDocs + workingdocs sync rule.
- [2026-11-25-tenant-column-statesave-handoff.md](./2026-11-25-tenant-column-statesave-handoff.md) — **6.5.0-27** Tenant column / `bStateSave` (packaged on `main`).
- [2026-11-23-certbot-timer-mask-handoff.md](./2026-11-23-certbot-timer-mask-handoff.md) — **6.5.0-26** mask `certbot.timer`.
- [2026-11-23-trunk-static-contact-rtt-handoff.md](./2026-11-23-trunk-static-contact-rtt-handoff.md) — **6.5.0-25** static trunk RTT/IP.
- [2026-11-19-lab23-webrtc-dependabot-handoff.md](./2026-11-19-lab23-webrtc-dependabot-handoff.md) — **6.5.0-24** rtp→sark_rtp.
- [2026-11-18-ldap-asterisk-tls-handoff.md](./2026-11-18-ldap-asterisk-tls-handoff.md) — LDAP **6.5.0-23**; ATLAS WSS.
- [2026-11-17-ldap-contact-and-tenant-ou-fixes.md](./2026-11-17-ldap-contact-and-tenant-ou-fixes.md) — LDAP fix detail / OU backfill snippet.
- [2026-11-17-letsencrypt-apache-handoff.md](./2026-11-17-letsencrypt-apache-handoff.md) — LE Apache HTTP-01 + Shorewall :80.
- [2026-11-16-webrtc-atlas-audit-handoff.md](./2026-11-16-webrtc-atlas-audit-handoff.md) — WebRTC audit (old `.135`).
- [2026-11-11-apache-harden-console-handoff.md](./2026-11-11-apache-harden-console-handoff.md) — audio Aliases, Console cookie gate, **6.5.0-17**.
- [2026-11-04-fail2ban-refresh-handoff.md](./2026-11-04-fail2ban-refresh-handoff.md) — Fail2Ban jail.d + Net panel, **6.5.0-15**.
- [2026-10-28-29-vmail-pjsip-trunk-handoff.md](./2026-10-28-29-vmail-pjsip-trunk-handoff.md) — vmail ageing, PJSIP trunk recreate, **6.5.0-13 / 14**.
- [2026-10-26-27-ami-recordings-handoff.md](./2026-10-26-27-ami-recordings-handoff.md) — AMI bulk contacts, recording lockdown, **6.5.0-11 / 12**.
- [2026-10-25-26-php2shell-restore-ami.md](./2026-10-25-26-php2shell-restore-ami.md) — PHP2Shell, restore/AMI, **6.5.0-9 / 10**.

## Open TODOs

- **6.5.0-30 roll complete (2026-12-12):** ATLAS, `.70`, Raspi65, BEACON, CEDAR `.61`, DELTA `.60` all on **-30**; `/workingdocs` removed everywhere. 7601 race: ATLAS, `.70`, CEDAR (hand regen); Raspi65, BEACON, DELTA OK in postinst. DELTA postinst also warned `$cos` undefined in `srkGenClass` (pre-existing partial-pass noise). sha256 `54b03bad…`.
- **Old clones after the 2026-12-11 rewrite:** bzy54n, Kildare, px1 not checked — delete and re-clone; never push from a pre-rewrite clone.
- Ship sail **6.5.0-28** with `sark_moh` / backup-restore asterisk perms fix; reinstall stage mules or keep hot-patch.
- **6.5.0-28 (committed 2026-12-10):** SND trunk `outbound_auth=` + migration; trunk-name regexp; CR strip; Commit perms; **PJSIP bind to STATICIPV4** (+ restart when convenient on bind change). Installed + soaked on Raspi65 `.177`. **Deployed to customer BEACON 2026-12-10** (inbound verified; outbound re-test pending with customer). Installed on `.70` 2026-12-10 (snapshot `pre-sail-650-28`; generator hand-rerun after postinst 7601 race).
- **6.5.0-29 (committed 2026-12-10):** backup restore keeps/rolls back `/var/lib/ldap` when slapadd fails (suffix mismatch) and runs `srkFixSndregTrunkAuth.sh` after Asterisk files; postinst waits for `srk-ua-helper` before the reloader (fixes `127.0.0.1:7601` race); `debian/files` untracked. Installed + Backup-panel tested on Raspi65 `.177`. **TODO:** roll to `.70`, BEACON, stage mules (+ ATLAS).
- **SND trunk From-URI:** some carriers (voip-unlimited) reject outbound with `403 Spoofed From-URI Detected` unless the endpoint has `from_user=<account>` + `from_domain=<host>`. No UI field — hand-edit the trunk stub today. Consider optional trunk fields or a commented hint in `sark_pjsip_trunk_sndreg.tmpl` (not a default). Same TODO logged for sail66 (item 8) and pbx3 (0w).
- **Ubuntu 24.04 without `noble-updates` → fail2ban dead since install (2026-12-09, BEACON Pi):** stock `fail2ban 1.0.2-3` crashes on Python 3.12 (`No module named 'asynchat'`); fixed in `1.0.2-3ubuntu0.1` (noble-updates). Box `ubuntu.sources` had only `noble` + `noble-security` (same gap as Raspi65 2026-11-30). Fixed on BEACON by adding `noble-updates noble-backports` + `apt-get install fail2ban`. **TODO:** check other customer Pi images / install docs; consider postinst or install script warning when `noble-updates` is missing or fail2ban is `1.0.2-3`.
- **`srkFail2banMail.sh` enables mail on factory placeholders:** turns on `action_mw` when Globals `SUPEMAIL` is the default `admin@yourco.com` and ssmtp `mailhub=mail` (stock, unresolvable) → "sendmail: Cannot open mail:25" / "Script error" on every jail start and ban (bans still work via shorewall). **TODO:** treat `admin@yourco.com` (and other default SUPEMAIL) as unset; treat `mail` hub as unset unless it resolves. BEACON still on placeholders — configure SMTP + alert email or set `f2b-mail.pref` off.
- **RINGALL self-loop (factory default):** `SYSOP=RINGALL` + speed `RINGALL.outcome=Operator` + tenant operator `System Operator` → RINGALL re-rings itself forever (tight CPU/log loop when no phones registered). RINGALL is hidden in callgroup UI. Workaround: set tenant Operator to a real ext/group (done on BEACON: `401`). **TODO:** sailhpe `RingGroup` guard (outcome resolving back to same group → busy/hangup) and/or change RINGALL default outcome + once-SQL for existing installs.
- Continue customer migration soak: **CEDAR** first; then EMBER / others via `stage-*` or rollback to `pre-restore-sail-650-27`.
- Install sailhpe **6.5.0-2** on `.70` + `.177`; sync ProxmoxDocs host pages same session.
- `sail65-app-01` (`.70`): slapd/Directory **done** (2026-11-30); optional browser Directory/tenant OU smoke.
- **postinst 7601 race not fully fixed in -29:** ATLAS -24 → -29 (2026-12-11) still hit `Connection to 127.0.0.1:7601 failed` at the reloader's generator despite the `ss` wait; `sark_pjsip_ready_*` stale until hand-run `sudo -u www-data sh /opt/sark/scripts/srkgenAst` + `core reload`. (prerm `rm -rf /etc/service/srk*` → runsvdir rescan timing?) **TODO:** investigate; consider rerunning the generator at the end of postinst after the helper restart.
- Optional: `/opt/sark65api_L12` on lab; `sark_includes`; docs; deb prune; missing **-16/17** debs.
- `feature/letsencrypt-apache-65018` merged to `main` (through **6.5.0-27**).
