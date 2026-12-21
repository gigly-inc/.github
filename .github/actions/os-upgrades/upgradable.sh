#!/bin/sh
#
# Lists the packages installed in an Alpine or Debian image that the package
# index has a newer version of, one per line. Runs inside the image, as root.
#
# @author      Ben Carey <ben.carey@gogigly.com>
# @copyright   2026 Gigly, Inc.

set -eu

# Each listing is captured before it is filtered, since dash has no pipefail.
if command -v apk >/dev/null 2>&1; then
	apk update --quiet >/dev/null
	listing="$(apk version -l '<')"
	pattern=' < '
elif command -v apt-get >/dev/null 2>&1; then
	# A mirror that fails to refresh would otherwise leave a stale index reading as current.
	apt-get update -qq -o APT::Update::Error-Mode=any >/dev/null
	# apt warns on stderr that its command line is not a stable interface.
	listing="$(apt list --upgradable 2>/dev/null)"
	pattern='\[upgradable from: '
else
	echo 'The image has neither apk nor apt-get.' >&2
	exit 1
fi

# Headers such as apt's "Listing..." hold no package.
printf '%s\n' "${listing}" | sed -n "/${pattern}/p"
