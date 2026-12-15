#!/usr/bin/env bash
set -Eeuo pipefail
folder=${1:?Specify source folder}
dest=${2:?Specify owner/repository}
branch=${3:-master}
folder=${folder%/}
[[ -n "$folder" && "$folder" != /* && "$folder" != -* ]]
[[ "$dest" =~ ^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$ ]]
source_repo=${GITHUB_REPOSITORY:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}
[[ "${dest,,}" != "${source_repo,,}" ]]
[[ "${dest%%/*}" == "${source_repo%%/*}" ]]
git check-ref-format --branch "$branch" >/dev/null
git fetch origin "refs/heads/$branch"
source_commit=$(git rev-parse FETCH_HEAD)
[[ "$(git cat-file -t "$source_commit:$folder")" == tree ]]
expected=$(git rev-parse "$source_commit:$folder")
split=$(git subtree split --prefix="$folder" "$source_commit")
[[ "$(git rev-parse "$split^{tree}")" == "$expected" ]]
if [[ "${DRY_RUN:-false}" == true ]]; then
  printf 'Verified local split: %s tree %s\n' "$split" "$expected"
  exit 0
fi
gh auth status
gh auth setup-git
if ! gh repo view "$dest" --json nameWithOwner >/dev/null 2>&1; then
  gh repo create "$dest" --private
fi
[[ "$(gh repo view "$dest" --json visibility --jq .visibility)" == PRIVATE ]]
url="https://github.com/$dest.git"
refs=$(git ls-remote "$url")
if [[ -n "$refs" ]]; then
  [[ "$(git ls-remote "$url" refs/heads/main | cut -f1)" == "$split" ]] || { echo 'Destination not empty; refusing overwrite'; exit 1; }
else
  git push "$url" "$split:refs/heads/main"
fi
[[ "$(git ls-remote "$url" refs/heads/main | cut -f1)" == "$split" ]]
printf 'Verified: %s\nCommit: %s\nTree: %s\nSource unchanged.\n' "$url" "$split" "$expected"
