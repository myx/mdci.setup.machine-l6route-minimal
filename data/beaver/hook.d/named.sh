#!/bin/sh

SRC="$1"

echo "=== NAMED ==="

if [ -n "$SRC" ]; then
	rsync -rltOoDv --delete --chmod=ug+rwX "$SRC/dns/" "/usr/local/etc/namedb/primary/beaver/"
	cp /usr/local/etc/namedb/named.conf.template /usr/local/etc/namedb/named.conf
fi

touch /usr/local/etc/namedb/primary/beaver/default.conf

chown bind:wheel /usr/local/etc/namedb /usr/local/etc/namedb/*
chmod 770 /usr/local/etc/namedb
if [ -f "/usr/local/etc/namedb/rndc.key" ]; then
	chmod 640 /usr/local/etc/namedb/rndc.key
fi

if [ "$(sysrc -ni l6_named_enable)" = "YES" ]; then
	sysrc named_enable=YES
	service named start || service named reload
else
	if service named status; then
		service named stop || true
	fi
	sysrc named_enable=NO
fi
