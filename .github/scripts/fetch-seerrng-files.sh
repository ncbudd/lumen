#!/usr/bin/env bash
# Copies the SeerrNG files Lumen builds against (src/, server/, config/, seerr-api.yml,
# package.json, tsconfig.json) into the workspace root. By default they come from the
# snapetech-org/seerrng commit named in UPSTREAM. A manual run can name another SeerrNG repo
# and ref (SEERRNG_REPO / SEERRNG_REF, e.g. a fork branch with matching server changes).
set -euo pipefail
repo="${SEERRNG_REPO:-snapetech-org/seerrng}"
ref="${SEERRNG_REF:-}"
[[ "$repo" =~ ^[A-Za-z0-9-]+/seerrng$ ]] || { echo "SEERRNG_REPO must be <owner>/seerrng"; exit 1; }
if [[ -z "$ref" ]]; then
  ref="$(tr -d '[:space:]' < UPSTREAM)"
  [[ "$ref" =~ ^[0-9a-f]{40}$ ]] || { echo "UPSTREAM does not hold a commit id"; exit 1; }
else
  [[ "$ref" =~ ^[A-Za-z0-9._/-]{1,100}$ && "$ref" != *..* ]] || { echo "SEERRNG_REF is not a plain branch, tag or commit"; exit 1; }
fi
up="${RUNNER_TEMP:-/tmp}/seerrng-upstream"
rm -rf "$up"
git init -q "$up"
git -C "$up" remote add origin "https://github.com/${repo}.git"
git -C "$up" sparse-checkout set --no-cone /src/ /server/ /config/ /seerr-api.yml /package.json /tsconfig.json
git -C "$up" fetch -q --depth 1 --filter=blob:none origin "$ref"
git -C "$up" checkout -q FETCH_HEAD
cp -r "$up/src" "$up/server" "$up/config" "$up/seerr-api.yml" "$up/package.json" "$up/tsconfig.json" "${GITHUB_WORKSPACE:-$PWD}/"
echo "Using ${repo}@$(git -C "$up" rev-parse --short HEAD)"
