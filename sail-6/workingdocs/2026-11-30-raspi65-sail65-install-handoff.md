# Session handoff — 2026-11-30 (Raspi65 sail65 install)

Bare-metal Raspberry Pi **`Raspi65`** @ `192.168.1.177` (Ubuntu 24.04 aarch64) installed with sail **6.5.0-27**.

Prior same day: [2026-11-30-px1-sail65-app-01-handoff.md](./2026-11-30-px1-sail65-app-01-handoff.md) (px1 **300** / `.70`).

## Built

| | |
|--|--|
| Host | `Raspi65` · `192.168.1.177` · MAC `dc:a6:32:f2:51:d2` · aarch64 |
| Packages | `sailhpe` **6.5.0-1** arm64 + `sail` **6.5.0-27** from Mac `~/GiT` |
| Smoke | Apache + Asterisk + Shorewall + slapd **active**; HTTPS → login; `certbot.timer` masked |
| LDAP | Admin bind OK; seeded `ou=contacts` + `ou=default,ou=contacts` |
| Vault | `ProxmoxDocs/lab/docs/hosts/raspi65.md` · lan · inventory · AGENT_HANDOFF |

## Install notes

1. Operator added `/etc/sudoers.d/tech` NOPASSWD (required for agent install).
2. Pi apt had **no `noble-updates`** → slapd/libldap version skew. Enabled `noble-updates` (+ backports) in `ubuntu.sources`.
3. Prefer `apt-get install -y ./sail_*.deb` (local `dpkg -i` + `apt-get -f` removed sail instead of pulling Depends).
4. Preseeded slapd for `sark.local` before install (avoids `.70`-style empty config).

## Open / next

1. Ubiquiti DHCP **reservation** for the Pi MAC (or move into `.70–.89`).
2. Optional reboot for kernel `6.8.0-1068-raspi`.
3. Browser Directory smoke on `.177` if desired.
