# workingdocs

Agent/session handoff notes for SAIL 6.5 work. Keep entries dated and factual so the next agent can continue without re-discovering context.

Do **not** store secrets (sudo passwords, AMI secrets, customer credentials) here.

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
| **sail65 lab PBX** | `192.168.1.70` (`sail65-app-01`, VMID **300** on px1) | SSH `tech@192.168.1.70`. **Passwordless sudo**. sail **6.5.0-27** + sailhpe **6.5.0-1** ( **-2** built, not installed ). Baseline `baseline-ubuntu-2404-2026-11-30`. Vault: `ProxmoxDocs/lab/docs/vms/sail65/sail65-app-01.md`. |
| **sail66 lab mule** | `192.168.1.71` (`sail66-app-01`, VMID **301** on px1) | SSH `tech@`. sail floor **6.5.0-27** + `/opt/sail66api` `:44300` + SPA `/sark66/`. Parallel track — see `~/GiT/sail66-master/workingdocs/AGENT_HANDOFF.md`. Vault: `ProxmoxDocs/lab/docs/vms/sail66/sail66-app-01.md`. |
| **Customer staging (CEDAR)** | `192.168.1.61` (`stage-CEDAR`, VMID **401**) | SSH `tech@`. sail **6.5.0-27**. **Lab pass** — preferred first migration candidate. Vault: `ProxmoxDocs/lab/docs/vms/stage/stage-CEDAR.md`. |
| **Customer staging (DELTA)** | `192.168.1.60` (`stage-DELTA`, VMID **400**) | SSH `tech@`. sail **6.5.0-27**. Partial pass (LDAPBASE AWS-era). Vault: `ProxmoxDocs/lab/docs/vms/stage/stage-DELTA.md`. |
| **sail65 Pi (ARM64)** | `192.168.1.177` (`Raspi65`) | SSH `tech@192.168.1.177`. **Passwordless sudo**. sail **6.5.0-27** + sailhpe **6.5.0-1** arm64 ( **-2** built, not installed ). DHCP `.177` — reserve MAC `dc:a6:32:f2:51:d2`. Vault: `ProxmoxDocs/lab/docs/hosts/raspi65.md`. |
| **Deb builder (ARM)** | `192.168.1.93` (`deb11-1`, Parallels) | SSH `tech@192.168.1.93`. `Architecture: all` sail debs: `cd ~/Git/sail65/sail-6 && debuild --no-lintian -us -uc -b`. Push git from Mac. Sync with `tar`/`scp` (no Mac `rsync`). |
| **Deb / CAGI builder (amd64)** | `192.168.1.90` (`pbx3-cagi-build-01`, VMID **800** on px1) | SSH `tech@192.168.1.90`. Prefer for amd64 tooling; sail `.deb` is `all` so ARM builder also fine. |
| ATLAS cloud EC2 (customer/prod soak) | `<atlas-fqdn>` (`<atlas-eip>`) | Key ATLAS key (see ProxmoxDocs); SSH as `ubuntu`. Package **-24** + hot-patches; install **-27** when convenient. **Not** a px1 lab role. |

### Retired (do not use for sail65 lab)

| Old | Notes |
|-----|-------|
| `192.168.1.78` | Former ARM builder IP — vacated; use **`.93`**. |
| `192.168.1.135` (`ubu2204arm`) | ATLAS lab Parallels — retired with old test fleet. |
| `192.168.1.130` (`adler`) | Retired with old test fleet. |
| `192.168.1.12` (`retired-test-host`) | Retired with old test fleet. |

## Latest handoff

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

- Ship sail **6.5.0-28** with `sark_moh` / backup-restore asterisk perms fix; reinstall stage mules or keep hot-patch.
- Continue customer migration soak: **CEDAR** first; then EMBER / others via `stage-*` or rollback to `pre-restore-sail-650-27`.
- Install sailhpe **6.5.0-2** on `.70` + `.177`; sync ProxmoxDocs host pages same session.
- `sail65-app-01` (`.70`): slapd/Directory **done** (2026-11-30); optional browser Directory/tenant OU smoke.
- ATLAS: `dpkg -i sail_6.5.0-27_all.deb` when convenient (team testing).
- Optional: `/opt/sark65api_L12` on lab; `sark_includes`; docs; deb prune; missing **-16/17** debs.
- `feature/letsencrypt-apache-65018` merged to `main` (through **6.5.0-27**).
