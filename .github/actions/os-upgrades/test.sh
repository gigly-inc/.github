#!/usr/bin/env bash
#
# Tests os-upgrades.sh against stand-ins for the AWS CLI and Docker.
#
# @author      Ben Carey <ben.carey@gogigly.com>
# @copyright   2026 Gigly, Inc.

set -euo pipefail

script="$(cd "$(dirname "$0")" && pwd)/os-upgrades.sh"
root="$(mktemp -d)"
trap 'rm -rf "${root}"' EXIT
failures=0

commit=0123456789abcdef0123456789abcdef01234567
other=fedcba9876543210fedcba9876543210fedcba98

# The stand-ins log their arguments and answer from files the case writes.
mkdir "${root}/bin"
cat >"${root}/bin/aws" <<'EOF'
#!/usr/bin/env bash
echo "$*" >>"${CASE}/aws.log"
[ ! -e "${CASE}/aws-fails" ] || exit 254
cat "${CASE}/images.json"
EOF
cat >"${root}/bin/docker" <<'EOF'
#!/usr/bin/env bash
echo "$*" >>"${CASE}/docker.log"
cat >"${CASE}/docker.stdin"
cat "${CASE}/upgradable"
exit "$(cat "${CASE}/docker-code")"
EOF
chmod +x "${root}/bin/aws" "${root}/bin/docker"

begin() {
	name="$1"
	CASE="$(mktemp -d "${root}/case.XXXXXX")"
	export CASE
	echo '{"imageDetails": []}' >"${CASE}/images.json"
	: >"${CASE}/upgradable"
	echo 0 >"${CASE}/docker-code"
	COMMIT="${commit}"
	FORCE=false
}

# Each argument is one image as <digest> <pushed at> <tag>...
images() {
	local image
	for image in "$@"; do
		# shellcheck disable=SC2086
		set -- ${image}
		jq -n --arg digest "$1" --arg pushed "$2" '{imageDigest: $digest, imagePushedAt: $pushed, imageTags: $ARGS.positional}' \
			--args "${@:3}"
	done | jq -s '{imageDetails: .}' >"${CASE}/images.json"
}

run() {
	: >"${CASE}/output"
	code=0
	PATH="${root}/bin:${PATH}" COMMIT="${COMMIT}" FORCE="${FORCE}" GITHUB_RUN_ID=4242 GITHUB_OUTPUT="${CASE}/output" \
		REGISTRY=registry.example REPOSITORY=app "${script}" >"${CASE}/stdout" 2>&1 || code=$?
}

fail() {
	echo "FAIL ${name}: $1"
	failures=$((failures + 1))
}

expect_code() {
	[ "${code}" -eq "$1" ] || fail "exited ${code}, not $1"
}

expect_output() {
	local actual
	actual="$(cat "${CASE}/output")"
	[ "${actual}" = "$(printf 'rebuild=%s\ntag=%s' "$1" "$2")" ] || fail "output was '${actual}'"
}

expect_contains() {
	grep -qF -- "$2" "${CASE}/$1" || fail "$1 lacks '$2'"
}

expect_absent() {
	[ ! -e "${CASE}/$1" ] || fail "$1 exists"
}

begin 'rebuilds under the run tag when the newest image has packages to upgrade'
images "sha256:old 2026-12-01T00:00:00+00:00 ${commit}" "sha256:new 2026-12-10T00:00:00+00:00 ${commit}-1111"
echo 'busybox-1.37.0-r31 < 1.37.0-r35' >"${CASE}/upgradable"
run
expect_code 0
expect_output true "${commit}-4242"
expect_contains docker.log "registry.example/app@sha256:new"
expect_contains docker.log '--user 0'
expect_contains stdout 'busybox-1.37.0-r31 < 1.37.0-r35'

begin 'feeds the image the package check'
images "sha256:new 2026-12-10T00:00:00+00:00 ${commit}"
run
expect_contains docker.stdin "apk version -l '<'"
expect_contains docker.stdin 'apt-get upgrade --simulate --with-new-pkgs --no-install-recommends'

begin 'skips the rebuild when nothing is upgradable'
images "sha256:new 2026-12-10T00:00:00+00:00 ${commit}"
run
expect_code 0
expect_output false ''

begin "ignores other commits' images however new"
images "sha256:mine 2026-12-01T00:00:00+00:00 ${commit}" "sha256:theirs 2026-12-10T00:00:00+00:00 ${other}"
run
expect_contains docker.log "registry.example/app@sha256:mine"

begin 'ignores a commit that only shares a prefix with this one'
images "sha256:theirs 2026-12-10T00:00:00+00:00 ${commit}9"
run
expect_output true "${commit}"
expect_absent docker.log

begin 'reads back the image an earlier attempt of the run pushed, without checking it'
images "sha256:new 2026-12-10T00:00:00+00:00 ${commit}-4242"
run
expect_code 0
expect_output true "${commit}-4242"
expect_absent docker.log

begin 'builds under the commit tag when the commit has no image'
images "sha256:theirs 2026-12-10T00:00:00+00:00 ${other} sha256-abc.sig"
run
expect_code 0
expect_output true "${commit}"
expect_absent docker.log

begin 'fails when the registry cannot be listed'
touch "${CASE}/aws-fails"
run
expect_code 254
expect_absent docker.log

begin 'fails when the image cannot be checked'
images "sha256:new 2026-12-10T00:00:00+00:00 ${commit}"
echo 1 >"${CASE}/docker-code"
run
expect_code 1
[ ! -s "${CASE}/output" ] || fail 'decided despite the failed check'

begin 'rebuilds under the run tag without checking when forced'
images "sha256:new 2026-12-10T00:00:00+00:00 ${commit}"
FORCE=true
run
expect_code 0
expect_output true "${commit}-4242"
expect_absent docker.log

begin 'builds under the commit tag when forced and the commit has no image'
FORCE=true
run
expect_code 0
expect_output true "${commit}"
expect_absent docker.log

begin 'reads back the run tag when forced and an earlier attempt pushed it'
images "sha256:new 2026-12-10T00:00:00+00:00 ${commit}-4242"
FORCE=true
run
expect_output true "${commit}-4242"
expect_absent docker.log

begin 'checks the packages when not forced'
images "sha256:new 2026-12-10T00:00:00+00:00 ${commit}"
FORCE=false
run
expect_output false ''
expect_contains docker.log "registry.example/app@sha256:new"

begin 'refuses a force that is not a boolean'
FORCE=yes
run
expect_code 1
expect_contains stdout '::error title=Not a boolean::'
expect_absent aws.log

begin 'refuses a commit that is not a full SHA'
COMMIT="${commit:0:7}"
run
expect_code 1
expect_contains stdout '::error title=Not a commit::'
expect_absent aws.log

if [ "${failures}" -gt 0 ]; then
	echo "${failures} failed"
	exit 1
fi

echo 'All cases passed'
