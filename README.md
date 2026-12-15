# setup.machine-l6route-minimal

An apps reverse-proxy machine profile: tinc mesh join
(`standard/setup.feature-tincd`) plus nginx with its full ability set (ACME
certs, beaver-driven config reload). For a **standalone service server**, not
a gateway — no DHCP, no NAT/port-forward tables, no authoritative DNS. It is
that server's own outward-facing interface, nothing more.

`setup.machine-l6route-full` extends this with the gateway-only pieces
(`named`, `dhcpd`, ipfw NAT tables, CARP HA).

Maintainer notes: `MAGIC.md`. How the packages compose: `../MAGIC.md`.

## Requires

- `standard/setup.feature-tincd` (and through it the FreeBSD floor).
- `standard/setup.feature-monit`.
- `standard/setup.feature-myx.common`, listed first so it also lands before `setup.feature-monit`.

## What it installs and configures

Packages (`OS_PACKAGES`): `pam_helper`, `nginx`.

Steps, in order (`host/install/common-l6route.*.txt`):

- `0.prepare`
  - `myx.common setup/server --postfix-mta` and `setup/console`.
  - Group `beaver-utils`; deploy user `MDCI_USER` in it, installed with its key by its account project; `/usr/local/l6route` owned by it.
  - `myx.common setup/ipfw-open --force`.
  - `mac_portacl`: uid 53 may bind ports 53 and 953.
  - Accept filters `accf_data`, `accf_dns`; loader modules `ipfw`, `ipfw_nat`, `dummynet`, `ipdivert`, `if_tap`, `carp`.
  - `gateway_enable=YES`, IP forwarding, CARP sysctls, socket and buffer tuning.
  - **sshd listens on port 27.** Then `service sysctl restart` and `service sshd restart`.
- `1.ntpd` — `ntpd` with `/usr/local/etc/ntp.conf` from `data/ntpd/`.
- `1.nginx` — `data/nginx/` to `/usr/local/etc/nginx/`; `maps/beaver_xff_map.conf` only when there is none; an empty `nginx-http-custom.conf`.
- `1.tincd` — `tincd_cfg="tap-l6"`, `l6_tincd_enable`, log `/var/log/tinc.tap-l6.log`. After all steps, prints the host's tinc public key.
- `1.beaver` — `beaverd` service; user `bobot` (no login shell); beaver from `git+https://github.com/vlapan/beaver-node.git` with yarn; certs, `conf.d/`, `hook`, `hook.d/` and ACME hooks to `/usr/local/etc/beaver/`. After all steps, runs the beaver hook and restarts `beaverd`.

Files deployed through other packages' contracts:

- `data/monit/monitrc-l6route.conf` and `data/monit/scripts/` (through `setup.feature-monit`).
- `data/os-commands/`, `data/os-services-rc.d/beaverd`, `data/syslog.d/`, `data/newsyslog.conf.d/` (through the FreeBSD floor).

## Inputs

Defined here: `TINCD_NETWORK_NAME=tap-l6`, `MDCI_SERVICE_NAME=l6route`.

| variable | default | effect |
|---|---|---|
| `MDCI_USER` | — | the deploy user, set by the deploy client; the fragment stops where it is not set |
| `L6_NTPD_ENABLE` | `YES` | enable and restart `ntpd`; otherwise stop it |
| `L6_NGINX_ENABLE` | `YES` | `nginx_enable` |
| `L6_TINCD_ENABLE` | `YES` | `l6_tincd_enable`, read by the beaver tincd hook |
| `L6_BEAVERD_ENABLE` | `YES` | `beaverd_enable` |
| `BOBOT_AUTH` | — | password for `bobot`; else taken from `data/beaver/bobot.auth` |

## Commands

On the host, in `/usr/local/sbin`:

| command | does |
|---|---|
| `beaver-apply-configuration` | reads a routing config on stdin and applies it with beaver |
| `beaver-prepare-diff` | saves the current namedb, nginx, tinc, dhcpd, ipfw and hosts files to `~/.beaver-compare` |
| `beaver-compare-diff` | shows the difference against that saved point |
| `beaver-restore-diff` | restores the saved point |
| `beaver-force-git` | touches `/usr/local/etc/beaver/git-static/git-static.json` |
| `beaver-upgrade-daemon` | upgrades beaver with yarn and restarts `beaverd` |
| `l6route-public-key` | prints the host's `tap-l6` tinc public key on one line |
| `l6route-service-nginx [op]` | reloads nginx (`op`, default `reload`), upgrades when the binary changed, starts when stopped; alerts Slack on warnings or errors |
| `l6route-service-tinc` | reloads or starts tincd; alerts Slack on errors |
