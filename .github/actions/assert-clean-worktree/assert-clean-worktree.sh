#!/usr/bin/env bash
#
# Rejects tracked changes and unignored additions left by a CI step in the work
# tree that holds the current directory.
#
# @author      Ben Carey <ben.carey@gogigly.com>
# @copyright   2026 Gigly, Inc.

set -euo pipefail

# git prints its own reason, such as an unsafe directory, on the line above.
if [ "$(git rev-parse --is-inside-work-tree)" != true ]; then
	echo "::error title=Not a git work tree::${PWD} is not inside a git work tree - check out the repository first."
	exit 1
fi

# An assignment, so a failing git status stops the script instead of reading as clean.
status="$(git status --porcelain)"

if [ -z "${status}" ]; then
	exit 0
fi

echo '::error title=Working tree dirty::A step in this job wrote to the repository - see the job summary for the likely cause and the fix.'
echo "${status}"
git --no-pager diff HEAD

diagnosis() {
	cat <<'EOF'
## Working tree dirty

A step in this job changed files under version control, which no CI step may do. The usual causes are a formatter left
in write mode (`qlty fmt`, `qlty check --fix`), a test runner writing snapshots instead of comparing them, and an
install or build script regenerating a tracked file. Untracked entries count too: everything CI legitimately produces
belongs in an ignored path, so a `??` line means something wrote where nothing should.

Fix it on the branch, never here: run the same command locally, review what it changed, commit it and push. Adding a
commit step to CI would hide the change this guard exists to surface.
EOF
}

# Outside Actions, write to the open stderr descriptor instead of reopening /dev/stderr.
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
	diagnosis >>"${GITHUB_STEP_SUMMARY}"
else
	diagnosis >&2
fi

exit 1
