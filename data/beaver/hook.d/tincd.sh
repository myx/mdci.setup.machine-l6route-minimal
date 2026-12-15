#!/bin/sh

SRC="$1"

echo "=== TINCD ==="

if [ -n "$SRC" ]; then
	mkdir -p "$SRC/tinc/tap-l6"
	touch "$SRC/tinc/tap-l6/tinc.conf"
	rsync -rltOoDv --delete --exclude="rsa_key.priv" --exclude="rsa_key.pub" --chmod=ug+rwX "$SRC/tinc/tap-l6/" "/usr/local/etc/tinc/tap-l6/"
fi

if [ -d "/usr/local/etc/tinc/tap-l6" ] ; then
	find /usr/local/etc/tinc/tap-l6/ -type f \( -name "*-up" -o -name "*-down" \) -exec chmod 754 {} \;
fi

if [ "$(sysrc -ni l6_tincd_enable)" = "YES" ] && [ -d "/usr/local/etc/tinc/tap-l6/hosts" ]; then
	sysrc tincd_enable=YES
	/usr/local/sbin/l6route-service-tinc || true
else
	if service tincd status; then
		service tincd stop || true
	fi
	sysrc tincd_enable=NO
fi
