#!/bin/sh

SRC="$1"

echo "=== HOSTS ==="

if [ -n "$SRC" ] && [ -f "$SRC/etc-hosts-generated" ]; then
	HOSTS_CLEAN="$(grep -v '# beaver' /etc/hosts)"
	HOSTS_CONTENT="$(awk '{print $0 "\t # beaver"}' "$SRC/etc-hosts-generated")"
	HOSTS_FINAL="${HOSTS_CLEAN}\n#\t ### Start of generated block. \t\t # beaver\n${HOSTS_CONTENT}\n#\t ### End of generated block. \t\t # beaver\n"
	printf "$HOSTS_FINAL" >> "$SRC/hosts.tmp" && mv -f "$SRC/hosts.tmp" /etc/hosts
fi
