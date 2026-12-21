#!/bin/sh
#
# Lists the packages installed in an Alpine or Debian image that the package
# index has a newer version of, one per line. Runs inside the image, as root.
#
# @author      Ben Carey <ben.carey@gogigly.com>
# @copyright   2026 Gigly, Inc.

set -eu

# Each listing is captured before its header is cut, since dash has no pipefail.
if command -v apk >/dev/null 2>&1; then
	apk update --quiet >/dev/null
	listing="$(apk version -l '<')"
elif command -v apt-get >/dev/null 2>&1; then
	apt-get update -qq >/dev/null
	# apt warns on stderr that its command line is not a stable interface.
	listing="$(apt list --upgradable 2>/dev/null)"
else
	echo 'The image has neither apk nor apt-get.' >&2
	exit 1
fi

printf '%s\n' "${listing}" | sed 1d
