# MAGIC.md — setup.machine-l6route-minimal

Maintainer notes. Users read `README.md`. How the packages compose: `../MAGIC.md`.

## `tap-l6` is written literally in many places

- `project.inf` defines `TINCD_NETWORK_NAME=tap-l6`, which only `setup.feature-tincd` reads.
- The same name is a literal in `1.tincd.txt` (`tincd_cfg`, `/var/log/tinc.tap-l6.log`), `data/syslog.d/tinc.tap-l6.conf`, `data/newsyslog.conf.d/tinc.tap-l6.conf`, `data/os-commands/l6route-public-key` and the `tincd` pidfile in `data/monit/monitrc-l6route.conf`.
- Changing the variable alone does not move any of these.

## Most of this profile's files are deployed by other packages

- `project.inf` syncs only `data/ntpd` (`*`), `data/nginx` (`**`) and `data/beaver` (`*`).
- `data/monit/` goes through `setup.feature-monit`'s `*` sync. `data/os-commands/`, `data/os-services-rc.d/`, `data/syslog.d/` and `data/newsyslog.conf.d/` go through the FreeBSD floor's `**` syncs.

## The Slack-alerting commands read monit's env file

- `l6route-service-nginx` and `l6route-service-tinc` source `/usr/local/etc/.mdci-monit-env`, which `setup.feature-monit` writes. Its `SLACK_*` values are the ones they use.

## `monitrc-l6route.conf` reaches beyond this profile

- `monitrc-l6route.conf` has `check process dhcpd` and `check process named`. `isc-dhcp44-server` and `bind920` are installed by `setup.machine-l6route-full`, not here.
- It also runs `/usr/local/etc/carp-hetzner-deferred.sh` when that file exists and is older than 10 seconds. No package in this repo creates that file.
- `check host 8.8.8.8` reboots the host when the ping fails 20 times within 30 cycles.

## The `beaver-utils` group and its sudo rule live in different packages

- `0.prepare.txt` creates the group and puts `MDCI_USER` in it. The user itself comes from its account project.
- The rule `%beaver-utils ALL=(ALL) NOPASSWD: /usr/local/sbin/beaver-*` ships in `setup.machine-l6route-full/data/sudoers.d/beaver-utils`.
