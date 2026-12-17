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
| **sail65 SIPp DUT** | `192.168.1.70` (`sail65-app-01`, VMID **300** on px1) | SSH `tech@192.168.1.70`. **Passwordless sudo**. sail **6.5.0-31** + sailhpe **6.5.0-2**. **Keep for SIPp** — do not roll for virgin installs. Snap `pre-sail-650-31`. Vault: `ProxmoxDocs/lab/docs/vms/sail65/sail65-app-01.md`. Harness: private `sipplabs` `targets/sail65/` (see [pointer](./2026-12-12-sipplab-sail65-harness-pointer.md)). |
| **sail65 install mule** | `192.168.1.73` (`sail65-install-01`, VMID **303** on px1) | SSH `tech@192.168.1.73`. **Passwordless sudo**. sail **6.5.0-33** + sailhpe **6.5.0-2** (Adaptive ODBC CDR gate). Baseline `baseline-ubuntu-2404-2026-12-12` for reset. Vault: `ProxmoxDocs/lab/docs/vms/sail65/sail65-install-01.md`. |
| **sipplab Domain (phones)** | `192.168.1.74` (`sippuac`, VMID **304** on px1) | SSH `tech@`. SIPp Domain for sail65 — was Parallels `.139`. Vault/handoff in private `sipplabs`. |
| **sipplab Peer (trunk UAS)** | `192.168.1.72` (`sippuas`, VMID **302** on px1) | SSH `tech@`. SIPp Peer for sail65 tests — vault `ProxmoxDocs/lab/docs/vms/sipplab/sippuas.md`. |
| **sail66 lab mule** | `192.168.1.71` (`sail66-app-01`, VMID **301** on px1) | SSH `tech@`. sail floor **6.5.0-27** + `/opt/sail66api` `:44300` + SPA `/sark66/`. Parallel track — see `~/GiT/sail66-master/workingdocs/AGENT_HANDOFF.md`. Vault: `ProxmoxDocs/lab/docs/vms/sail66/sail66-app-01.md`. |
| **Customer staging (CEDAR)** | `192.168.1.61` (VMID **401**) | SSH `tech@`. sail **6.5.0-30**. **Lab pass** — preferred first migration candidate. Vault: ProxmoxDocs stage page for VMID 401. |
| **Customer staging (DELTA)** | `192.168.1.60` (VMID **400**) | SSH `tech@`. sail **6.5.0-30**. Partial pass (LDAPBASE AWS-era). Vault: ProxmoxDocs stage page for VMID 400. |
| **sail65 Pi (ARM64)** | `192.168.1.177` (`Raspi65`) | SSH `tech@192.168.1.177`. **Passwordless sudo**. sail **6.5.0-31** + sailhpe **6.5.0-2** arm64. **Holds BEACON customer data** — trunks **active=NO, keep it so**. DHCP `.177` — reserve MAC `dc:a6:32:f2:51:d2`. Vault: `ProxmoxDocs/lab/docs/hosts/raspi65.md`. |
| **Deb builder (ARM)** | `192.168.1.94` (`arm-build-01`, VMware Fusion) | SSH `tech@192.168.1.94`. `Architecture: all` sail debs: `cd ~/Git/sail65/sail-6 && debuild --no-lintian -us -uc -b`. Push git from Mac. Sync with `rsync` from Mac `~/GiT`. |
| **Deb / CAGI builder (amd64)** | `192.168.1.90` (`pbx3-cagi-build-01`, VMID **800** on px1) | SSH `tech@192.168.1.90`. Prefer for amd64 tooling; sail `.deb` is `all` so ARM builder also fine. |
| ATLAS cloud EC2 (customer/prod soak) | `<atlas-fqdn>` (`<atlas-eip>`) | Key + FQDN in ProxmoxDocs; SSH as `ubuntu`. sail **6.5.0-30** + sailhpe **6.5.0-2** (2026-12-12; `/workingdocs` removed). **Not** a px1 lab role. |

### Retired (do not use for sail65 lab)

| Old | Notes |
|-----|-------|
| `192.168.1.78` | Former ARM builder IP — vacated; use **`.94`** (`arm-build-01`). |
| `192.168.1.93` (`deb11-1`) | Former Parallels ARM builder — prefer **`.94`**. |
| `192.168.1.139` (`sippuac` Parallels) | Domain SIPp — moved to px1 **`.74`** / VMID **304**. |
| `192.168.1.135` (`ubu2204arm`) | ATLAS lab Parallels — retired with old test fleet. |
| `192.168.1.130` (`adler`) | Retired with old test fleet. |
| `192.168.1.12` (`retired-test-host`) | Retired with old test fleet. |

## Latest handoff

- [2026-12-17-cdrcount-65034-handoff.md](./2026-12-17-cdrcount-65034-handoff.md) — **-34** Dashboard `cdrcount.php` trunk-based direction + per-channel deduplication; built on `.94` (copied to Mac `build/`); hot-applied & confirmed on CHEMSPILL.
- [2026-12-17-session-end-cdr-65033.md](./2026-12-17-session-end-cdr-65033.md) — **-33** session end; CHEMSPILL DB populating + Dashboard showing counts; inbound count check queued next.
- [2026-12-16-cdr-adaptive-odbc-65033-handoff.md](./2026-12-16-cdr-adaptive-odbc-65033-handoff.md) — **-33** MySQL CDR via Adaptive ODBC (Ast 19+); Dashboard counts; lab `.73` gated.
- [2026-12-15-session-end-blf-65032.md](./2026-12-15-session-end-blf-65032.md) — **-32** BLF fix on GitHub + **Packagecloud published**; **CHEMSPILL** live.
- [2026-12-15-pjsip-blf-65032-handoff.md](./2026-12-15-pjsip-blf-65032-handoff.md) — PJSIP BLF detail; lab gate + **CHEMSPILL** apply.
- [2026-12-15-session-end-handoff.md](./2026-12-15-session-end-handoff.md) — **-31** on GitHub + **Packagecloud published**; Domain **`.74`**; ARM **`.94`**.
- [2026-12-12-session-end-handoff.md](./2026-12-12-session-end-handoff.md) — **-31** lab gate; `.73` mule; `.70`/Raspi65 on **-31** + sailhpe **-2**.
- [2026-12-12-65031-pre-packagecloud-handoff.md](./2026-12-12-65031-pre-packagecloud-handoff.md) — Lab gate detail (virgin / SIPp 14/14 / ARM).
- [2026-12-12-sail65-install-01-handoff.md](./2026-12-12-sail65-install-01-handoff.md) — Install/reset mule **`.73`** / VMID **303**; `.70` stays SIPp-only.
- [2026-12-12-product-todos-65031-handoff.md](./2026-12-12-product-todos-65031-handoff.md) — Product TODOs landed as **6.5.0-31**.
- [2026-12-12-sipplab-sail65-harness-pointer.md](./2026-12-12-sipplab-sail65-harness-pointer.md) — SIPp harness in private `sipplabs`.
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

- **Publish **-34** (Adaptive ODBC CDR + Dashboard CDR counts; supersedes unpublished **-33**):** built on `.94` and copied to Mac `build/sail_6.5.0-34_all.deb` (sha256 `238c7448…`, 0 `workingdocs`). Optional upgrade smoke on `.73` (currently `-33`); CHEMSPILL has `-33` ODBC + `-34` `cdrcount.php` hot-applied (still package `-32`). Operator to upload **-34** to Packagecloud, then roll full pkg to CHEMSPILL, ATLAS, BEACON, CEDAR/DELTA. Residual CHEMSPILL BLF NOTICEs = missing targets (private ProxmoxDocs). Never enable BEACON trunks on Raspi65 lab.
- **Customer roll (Packagecloud **-32** published 2026-12-15):** still needed where **-34** not yet applied.
- **Old clones after the 2026-12-11 rewrite:** bzy54n, Kildare, px1 not checked — delete and re-clone; never push from a pre-rewrite clone.
- **SIPp (sipplabs TODO):** rewrite `dnd-cfim` assert (CF-to-self → VM); add **SND**/**RCV** registered-trunk pack IDs.
- **SND trunk From-URI UI (optional):** commented hint in **-31**; no dedicated fields yet.
- **asynchat warn polish:** postinst warns on missing module even when fail2ban `1.0.2-3ubuntu0.1` is healthy.
- **RINGALL sailhpe guard:** factory/once fixed in **-31**; AGI same-group loop guard still open in sailhpe.
- Continue customer migration soak: **CEDAR** first; then EMBER / others.
- BEACON: outbound re-test pending; remove temp sudoers drop-in when access no longer needed.
- Optional: browser Directory smoke on `.70`; `/opt/sark65api_L12`; `sark_includes`; docs prune.
