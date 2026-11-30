# Session handoff — 2026-11-25 (closed)

Extensions list Tenant column stayed hidden after turning multi-tenant on (browser DataTables `bStateSave`). Fixed as **6.5.0-27**, hot-patched and verified on ATLAS; packaged and pushed to **`main`** (`28ca5f7`).

Prior: [2026-11-23-certbot-timer-mask-handoff.md](./2026-11-23-certbot-timer-mask-handoff.md) (**6.5.0-26** certbot.timer mask).

## Problem

- ATLAS: `globals.CLUSTER=ON`, admin user; Extensions panel Tenant column missing on a wide viewport.
- Root cause: Extensions DataTable uses `bStateSave: true`. With CLUSTER off, `srkPerms` sets `columns('.cluster').visible(false)` and that state is saved in localStorage. Turning Tenant support on never forced visible again — only the hide path existed.
- Confirmed: same browser still hidden after enable; fresh incognito session showed Tenant correctly.

## Fix (6.5.0-27) — done

| File | Change |
|------|--------|
| `srkhead.php` (`srkPerms`) | Else branch: when CLUSTER on and admin, `columns('.cluster').visible(true)` + show `#cluster` / `.cluster`. |
| `sarkgreeting/javascript.js` | Same force-show else (local one-way hide). |
| `sarkcallback/javascript.js` | Same force-show else. |

Deb: `sail_6.5.0-27_all.deb` on `main` (built on **`.135`** — `.78` unreachable that day).

## Live (ATLAS) — done

- Hot-patched the three files; hard-refresh confirmed Tenant column appears with CLUSTER on.
- Package still older until `dpkg -i` of **-27** (includes **-25** trunk RTT + **-26** certbot mask).

## Deploy / hosts (session end)

| Host | sail | Notes |
|------|------|--------|
| ATLAS | package **-24**; hot-patches (= **-25** RTT, **-27** Tenant force-show); **certbot.timer masked** live | Install **6.5.0-27** when convenient for clean package state. |
| `.135` | **6.5.0-24** (also used as temp deb builder) | Optional upgrade to **-27**. |
| `.78` | unreachable 25/11 | Prefer restore for future builds; `.135` worked for `Architecture: all`. |
| `main` | **6.5.0-27** | `28ca5f7` + deb. |

## Open / next

1. ATLAS: `dpkg -i sail_6.5.0-27_all.deb` when convenient (team testing).
2. LDAP Directory/tenant OU smoke on ATLAS (carried).
3. Optional: upgrade `.135` to **-27**; restore `.78` builder; API pull on lab; `sark_includes`; docs; deb prune; missing **-16/17** debs.
