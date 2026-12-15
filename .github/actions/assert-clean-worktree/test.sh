#!/usr/bin/env bash
#
# Tests assert-clean-worktree.sh against throwaway repositories.
#
# @author      Ben Carey <ben.carey@gogigly.com>
# @copyright   2026 Gigly, Inc.

set -euo pipefail

script="$(cd "$(dirname "$0")" && pwd)/assert-clean-worktree.sh"
root="$(mktemp -d)"
trap 'rm -rf "${root}"' EXIT
failures=0

# Starts a case in a repository holding one committed file; the summary and output land beside it.
begin() {
	name="$1"
	dir="$(mktemp -d "${root}/case.XXXXXX")"
	mkdir "${dir}/repository"
	cd "${dir}/repository"
	git -c init.defaultBranch=master init --quiet
	git config user.name Tests
	git config user.email tests@gogigly.com
	echo 'as committed' >tracked.txt
	git add tracked.txt
	git commit --quiet --no-gpg-sign --message 'the tree a CI step was handed'
}

run() {
	: >"${dir}/summary"
	code=0
	GITHUB_STEP_SUMMARY="${dir}/summary" "${script}" >"${dir}/stdout" 2>"${dir}/stderr" || code=$?
}

fail() {
	echo "FAIL ${name}: $1"
	failures=$((failures + 1))
}

expect_code() {
	[ "${code}" -eq "$1" ] || fail "exited ${code}, not $1"
}

expect_contains() {
	grep -qF -- "$2" "${dir}/$1" || fail "$1 lacks '$2'"
}

expect_empty() {
	[ ! -s "${dir}/$1" ] || fail "$1 is not empty"
}

begin 'passes silently on the tree the job was handed'
run
expect_code 0
expect_empty stdout
expect_empty summary

begin 'fails when a step rewrote a tracked file, and shows what it wrote'
echo 'as some step left it' >tracked.txt
run
expect_code 1
expect_contains stdout '::error title=Working tree dirty::'
expect_contains stdout ' M tracked.txt'
expect_contains stdout '+as some step left it'

begin 'fails on an untracked file'
echo 'produced by a step' >left-behind.txt
run
expect_code 1
expect_contains stdout '?? left-behind.txt'

begin 'passes when the file a step wrote is ignored'
echo 'build/' >.gitignore
git add .gitignore
git commit --quiet --no-gpg-sign --message 'ignore the build directory'
mkdir build
echo '{}' >build/output.json
run
expect_code 0

begin 'checks the whole work tree from a subdirectory'
mkdir nested
echo 'kept' >nested/kept.txt
git add nested
git commit --quiet --no-gpg-sign --message 'add a subdirectory'
echo 'as some step left it' >tracked.txt
cd nested
run
expect_code 1
expect_contains stdout ' M tracked.txt'

begin 'explains the usual causes and the fix in the job summary'
echo 'as some step left it' >tracked.txt
run
expect_contains summary '## Working tree dirty'
# The backticks are the Markdown the summary must hold.
# shellcheck disable=SC2016
expect_contains summary '`qlty fmt`'
expect_contains summary 'Fix it on the branch, never here'

begin 'prints the diagnosis to stderr where there is no summary file'
echo 'as some step left it' >tracked.txt
code=0
env -u GITHUB_STEP_SUMMARY "${script}" >"${dir}/stdout" 2>"${dir}/stderr" || code=$?
expect_code 1
expect_contains stderr '## Working tree dirty'

begin 'fails when the directory is not in a git work tree'
mkdir "${dir}/plain"
cd "${dir}/plain"
GIT_CEILING_DIRECTORIES="${dir}" run
expect_code 1
expect_contains stdout '::error title=Not a git work tree::'

if [ "${failures}" -gt 0 ]; then
	echo "${failures} failed"
	exit 1
fi

echo 'All cases passed'
