#!/bin/sh

SRC="$1"

echo "=== Beaver SSL ==="

mkdir -p /usr/local/etc/beaver/ssl/
if [ -n "$SRC" ] && [ -d "$SRC/beaver-ssl/" ]; then
	rsync -rlpgtOoDziv --delete --delete-excluded --chmod=ug+rwX \
		--include "*.ca" \
		--include "*.key" \
		--include "*.crt" \
		--exclude "*" \
		"$SRC/beaver-ssl/" "/usr/local/etc/beaver/ssl/"
fi
