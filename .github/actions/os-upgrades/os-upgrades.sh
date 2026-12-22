#!/usr/bin/env bash
#
# Decides whether a release run that no push started rebuilds the commit's
# image, and under which tag: the run's own tag when the commit's newest image
# has OS packages to upgrade, when the run forces a rebuild, or when an earlier
# attempt of the run pushed it, and the commit's own tag when it has no image
# yet.
#
# @author      Ben Carey <ben.carey@gogigly.com>
# @copyright   2026 Gigly, Inc.

set -euo pipefail

if [[ ! ${COMMIT} =~ ^[0-9a-f]{40}$ ]]; then
	echo "::error title=Not a commit::'${COMMIT}' is not a full commit SHA."
	exit 1
fi

if [[ ${FORCE} != true && ${FORCE} != false ]]; then
	echo "::error title=Not a boolean::force is '${FORCE}', not 'true' or 'false'."
	exit 1
fi

run_tag="${COMMIT}-${GITHUB_RUN_ID}"

decide() {
	echo "rebuild=$1" >>"${GITHUB_OUTPUT}"
	echo "tag=$2" >>"${GITHUB_OUTPUT}"
}

# One listing, so a failed call stops the run instead of reading as no image.
images="$(aws ecr describe-images --repository-name "${REPOSITORY}" --filter tagStatus=TAGGED --output json)"

if jq -e --arg tag "${run_tag}" 'any(.imageDetails[].imageTags[]; . == $tag)' <<<"${images}" >/dev/null; then
	echo "An earlier attempt of this run pushed ${run_tag}."
	decide true "${run_tag}"
	exit 0
fi

digest="$(jq -r --arg commit "${COMMIT}" '
	[.imageDetails[] | select(any(.imageTags[]; . == $commit or startswith($commit + "-")))]
	| sort_by(.imagePushedAt) | last | .imageDigest // empty' <<<"${images}")"

if [ -z "${digest}" ]; then
	echo "${COMMIT} has no image yet."
	decide true "${COMMIT}"
	exit 0
fi

if [ "${FORCE}" = true ]; then
	echo 'Forced: rebuilding without checking for packages to upgrade.'
	decide true "${run_tag}"
	exit 0
fi

image="${REGISTRY}/${REPOSITORY}@${digest}"
echo "Checking ${image} for OS packages to upgrade."
# As root: the image's own user cannot refresh the package index.
upgradable="$(docker run --rm --interactive --user 0 --entrypoint sh "${image}" -s \
	<"$(dirname "$0")/upgradable.sh")"

if [ -z "${upgradable}" ]; then
	echo 'Nothing to upgrade.'
	decide false ''
	exit 0
fi

echo "${upgradable}"
decide true "${run_tag}"
