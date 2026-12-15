#!/bin/sh

SRC="$1"

echo "=== DHCP ==="

if [ -n "$SRC" ]; then
	rsync -rltOoDv --delete --chmod=ug+rwX "$SRC/dhcpd.hosts" "/usr/local/etc/dhcpd.hosts"
fi

if [ "$(sysrc -ni l6_dhcpd_enable)" = "YES" ] && [ -s "/usr/local/etc/dhcpd.hosts" ]; then
	sysrc dhcpd_enable=YES
	/usr/local/sbin/l6route-service-dhcpd || true
else
	if service isc-dhcpd status; then
		service isc-dhcpd stop || true
	fi
	sysrc dhcpd_enable=NO
fi
