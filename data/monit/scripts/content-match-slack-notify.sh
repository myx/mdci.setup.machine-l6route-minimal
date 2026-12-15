#!/bin/sh
## it generates message from monit content match variable

. /usr/local/etc/.mdci-monit-env

PATH=${PATH}:/usr/local/sbin:/usr/local/bin

ERRORLINES=$(echo "$MONIT_DESCRIPTION" | tail -n +2 | sed '/^$/d' | while read -r LINE; do
	echo "🟥 $LINE"
done)
FROM="${MONIT_HOST}:monit:${MONIT_SERVICE}"
MESSAGE="${ERRORLINES}"
SLACK_TOKEN=${SLACK_TOKEN} SLACK_ALERT=${SLACK_ALERT} SLACK_DEBUG=${SLACK_DEBUG} /usr/local/bin/myx.common lib/notifySlack --alert --emoji ":meow_fire:" --user "${FROM}" --text "${MESSAGE}"
