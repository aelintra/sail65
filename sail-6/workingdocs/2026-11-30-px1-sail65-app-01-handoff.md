# Session handoff — 2026-11-30 (px1 first sail65)

First sail65 deb server on Proxmox **`px1`**. Old Parallels/LAN test hosts retired; lab memory is **ProxmoxDocs**.

Prior product: [2026-11-25-tenant-column-statesave-handoff.md](./2026-11-25-tenant-column-statesave-handoff.md) (**6.5.0-27** packaged).

## Lab rule (bake-in)

Durable host/VM/IP/CoP docs: **`~/Documents/ProxmoxDocs/`** only (never GitHub).  
Same session as any lab mutate: update vault VM page + inventory + lan + `workingdocs/AGENT_HANDOFF.md`, then keep **this** `workingdocs/` host table in sync. See [README.md](./README.md) § Lab source of truth.

## Built

| | |
|--|--|
| Guest | **`sail65-app-01`** VMID **300** · `192.168.1.70` · MAC `BC:24:11:E7:59:99` |
| Host | `px1` `192.168.1.244` |
| Clone | Full from `tpl-ubuntu-2404-amd64` (100); `--ciuser tech`; 2 vCPU / 4 GiB / 16 G |
| Baseline | `baseline-ubuntu-2404-2026-11-30` (before product packages) |
| Packages | `sailhpe` **6.5.0-1** amd64 + `sail` **6.5.0-27** (from Mac `~/GiT`, not rebuilt) |
| Smoke | SSH `tech@`; Apache + Asterisk + Shorewall **active**; HTTPS → login; `certbot.timer` **masked**; PHP 8.3.6 OK |
| Vault | `ProxmoxDocs/lab/docs/vms/sail65/sail65-app-01.md` · inventory · lan · mkdocs nav · AGENT_HANDOFF |

## LDAP / slapd (fixed same day)

- Cause: unattended apt used `slapd/no_configuration=true` → no `slapd.d` / empty DB.
- Fix: `dpkg-reconfigure` for domain `sark.local`; admin password aligned with sail `globals` (alwaysfile set_defaults); seeded `ou=contacts` + `ou=default,ou=contacts`.
- Smoke: admin bind; contact add/search/delete under `ou=contacts,dc=sark,dc=local`; `slapd` active.

## Other notes

- Shorewall mid-postinst check failed until `debsetlan` wrote `local.lan`; started clean afterward.

## Deploy / hosts (session end)

| Host | sail | Notes |
|------|------|--------|
| **sail65-app-01** `.70` | **6.5.0-27** | First px1 lab PBX; slapd/Directory OK |
| ARM builder `.93` | — | Live; use for future `debuild` |
| amd64 builder `.90` | — | Live (`tech@`) |
| ATLAS | package **-24** + hot-patches | Unchanged this session |
| `main` | **6.5.0-27** | Already shipped (`28ca5f7`) |

## Open / next

1. Optional: browser Directory / new-tenant OU smoke on `.70`.
2. ATLAS: install **-27** when convenient.
3. Optional: guest TZ; vzdump 300 → `usb-backup`; more sail65 roles (`301+` / `.71+`).
