#!/bin/sh

SRC="$1"

echo "=== NGINX ==="

if [ -n "$SRC" ]; then
	mkdir -p /usr/local/etc/nginx/sites/
	rsync -rltOoDv --delete --chmod=ug+rwX "$SRC/nginx/sites-enabled/" "/usr/local/etc/nginx/sites/"
	mkdir -p /usr/local/etc/nginx/maps/
	rsync -rltOoDv --delete --chmod=ug+rwX "$SRC/nginx/maps/" "/usr/local/etc/nginx/maps/"
	[ -d "$SRC/nginx/cert/" ] && (
		rsync -rltOoDv --delete --chmod=ug+rwX "$SRC/nginx/cert/" "/usr/local/etc/beaver/cert/"

		rsync -rlpgoDzivtO --delete --delete-excluded --chmod=ug+rwX,o-rw \
			--include "*.key" \
			--include "*.crt" \
			--exclude "*" \
			"$SRC/nginx/cert/" "/usr/local/etc/nginx/cert/"
	)
fi
# mv /var/log/nginx/error.log /var/log/nginx/error.log.0
# service nginx start || service nginx reload
/usr/local/sbin/l6route-service-nginx