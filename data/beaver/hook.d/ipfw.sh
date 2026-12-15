#!/bin/sh

SRC="$1"

echo "=== IPFW ==="

if [ -n "$SRC" ]; then
	rsync -rltOoDv --delete --chmod=ug+rwX "$SRC/ipfw.sh" "/usr/local/etc/ipfw-beaver.sh"
	chown root:wheel /usr/local/etc/ipfw.sh /usr/local/etc/ipfw-*.sh
	chmod ug=rwx,o= /usr/local/etc/ipfw.sh /usr/local/etc/ipfw-*.sh
	if kldload ipfw_nat ; then
		service ipfw restart
	else
		/usr/local/etc/ipfw-beaver.sh
	fi
fi
