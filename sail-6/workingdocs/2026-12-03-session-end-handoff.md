# Session end — 2026-12-03 (sail65 lab track)

Closed this agent session. No new package release. Lab hosts from **2026-11-30** remain the floor.

## Lab state (unchanged since 30/11)

| Host | sail | Notes |
|------|------|--------|
| **sail65-app-01** `.70` (px1 VMID **300**) | **6.5.0-27** | slapd/Directory OK; Directory UI entry verified |
| **Raspi65** `.177` (bare metal arm64) | **6.5.0-27** | noble-updates enabled; LDAP seeded; DHCP — reserve MAC |
| `main` | **6.5.0-27** | already on origin |

## Docs rule (still in force)

Update **`~/Documents/ProxmoxDocs/`** in the same session as any lab mutate; mirror hosts here. See [README.md](./README.md).

Detail handoffs: [px1 app-01](./2026-11-30-px1-sail65-app-01-handoff.md) · [Raspi65](./2026-11-30-raspi65-sail65-install-handoff.md).

## Open / next (operator)

1. ATLAS: install **-27** when convenient.
2. Raspi65: Ubiquiti DHCP reservation (MAC `dc:a6:32:f2:51:d2`); optional kernel reboot.
3. Optional: more sail65 roles on px1 (`301+` / `.71+`); vzdump **300** → `usb-backup`.
