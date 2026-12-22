#!/bin/sh
#
# Lists the packages that upgrading an Alpine or Debian image would install, one
# per line, and on stderr those apt would keep back. Runs inside the image, as
# root.
#
# @author      Ben Carey <ben.carey@gogigly.com>
# @copyright   2026 Gigly, Inc.

set -eu

# Each listing is captured before it is filtered, since dash has no pipefail.
if command -v apk >/dev/null 2>&1; then
	apk update --quiet >/dev/null
	listing="$(apk version -l '<')"
	# The header holds no package.
	printf '%s\n' "${listing}" | sed -n '/ < /p'
elif command -v apt-get >/dev/null 2>&1; then
	# A mirror that fails to refresh would otherwise leave a stale index reading as current.
	apt-get update -qq -o APT::Update::Error-Mode=any >/dev/null
	# The applications' Dockerfiles upgrade with these options.
	simulation="$(apt-get upgrade --simulate --with-new-pkgs --no-install-recommends)"
	# apt warns on stderr that its command line is not a stable interface.
	listing="$(apt list --upgradable 2>/dev/null)"
	printf '%s\n' "${simulation}" | sed -n '/^Inst /p'
	printf '%s\n' "${simulation}" "${listing}" | awk '
		$1 == "Inst" { installed[$2] }
		/\[upgradable from: / {
			split($1, name, "/")
			if (!(name[1] in installed)) print "Kept back: " $0
		}' >&2
else
	echo 'The image has neither apk nor apt-get.' >&2
	exit 1
fi
