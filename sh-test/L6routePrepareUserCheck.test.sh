#!/bin/sh
## Offline check of the deploy user in host/install/common-l6route.0.prepare.txt: runs the fragment against stand-in commands that log their calls.
## Takes: nothing. Gives: exit 0 and L6ROUTE_PREPARE_USER: OK, or exit 1 with the failing assertions.
set -eu
rigPkg="$( cd "$( dirname "$0" )/.." && pwd )"
rigFragment="$rigPkg/host/install/common-l6route.0.prepare.txt"
[ -f "$rigFragment" ] || { echo "⛔ ERROR: no fragment at $rigFragment" >&2 ; exit 1 ; }
rigTmp="$( mktemp -d "$rigPkg/sh-test/.rig-prepare-user.XXXXXX" )"
trap 'rm -rf -- "$rigTmp"' EXIT
rigPass=0 ; rigFail=0
rigBin="$rigTmp/bin" ; rigLog="$rigTmp/calls"
mkdir -p "$rigBin"
for rigName in myx.common pw sysrc kldload service mkdir chown chmod ; do
	printf '#!/bin/sh\necho "%s $*" >> "$RIG_LOG"\n' "$rigName" > "$rigBin/$rigName"
	chmod +x "$rigBin/$rigName"
done

rigRun(){ ## NAME=value... -- the fragment once, its calls in $rigLog, its status in $rigStatus
	: > "$rigLog"
	rigStatus=0
	env -i PATH="$rigBin:/bin:/usr/bin" RIG_LOG="$rigLog" "$@" /bin/sh "$rigFragment" > "$rigTmp/out" 2>&1 || rigStatus=$?
}
rigUserCalls(){ ## user -- how many of the three lines naming the deploy user carry it
	grep -c -e "lib/installUserGroupMembership $1 beaver-utils" -e "chown -R $1:$1 /usr/local/l6route" -e "lib/replaceLine /usr/local/etc/sudoers ^$1 " "$rigLog" || :
}
rigAssert(){ ## what, got, want
	if [ "$2" = "$3" ] ; then
		printf '  PASS  %s\n' "$1" ; rigPass=$(( rigPass + 1 ))
	else
		printf '  FAIL  %s\n        got:  %s\n        want: %s\n' "$1" "$2" "$3" ; rigFail=$(( rigFail + 1 ))
	fi
}

echo "-- 1. MDCI_USER mdci: the deploy user is mdci --"
rigRun MDCI_USER=mdci
rigAssert "three lines name mdci" "$( rigUserCalls mdci )" 3

echo "-- 2. MDCI_USER another name: the deploy user is that one, in the same lines --"
rigRun MDCI_USER=svcdeploy
rigAssert "three lines name svcdeploy" "$( rigUserCalls svcdeploy )" 3
rigAssert "none names mdci" "$( rigUserCalls mdci )" 0

echo "-- 3. MDCI_USER not set: the fragment stops before it touches any user or folder --"
rigRun
rigAssert "status is not 0" "$( [ "$rigStatus" -ne 0 ] && echo failed || echo passed )" failed
rigAssert "no group, owner or sudoers line ran" "$( grep -c -e installUserGroupMembership -e 'chown -R' -e 'lib/replaceLine /usr/local/etc/sudoers' "$rigLog" || : )" 0

[ "$rigFail" -eq 0 ] || { echo "⛔ L6ROUTE PREPARE USER CHECK FAILED: $rigFail of $(( rigPass + rigFail ))" >&2 ; exit 1 ; }
printf 'L6ROUTE_PREPARE_USER: OK (%d assertions, offline)\n' "$rigPass"
