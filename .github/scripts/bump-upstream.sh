#!/usr/bin/env bash
# Opens or updates a PR bumping the add-on to the latest anki-notes-mcp-server release.
set -euo pipefail

tag=$(gh release view --repo ledhed2222/anki-notes-mcp-server --json tagName --jq .tagName)
new_image=${tag#v}
old_image=$(sed -n 's|^FROM ghcr.io/ledhed2222/anki-notes-mcp-server:||p' anki_mcp/Dockerfile)
echo "current=$old_image latest=$new_image"
[ "$new_image" = "$old_image" ] && exit 0

# The release exists before upstream's image job finishes pushing; try again next run.
docker manifest inspect "ghcr.io/ledhed2222/anki-notes-mcp-server:$new_image" >/dev/null || exit 0

# One branch, rebuilt from master each time, so later releases replace an unmerged bump instead of conflicting with it.
branch=upstream/anki-notes-mcp-server
pr=$(gh pr list --head "$branch" --state open --json number --jq '.[0].number // empty')
if [ -n "$pr" ] && git fetch -q origin "$branch" \
    && git show FETCH_HEAD:anki_mcp/Dockerfile | grep -F "anki-notes-mcp-server:$new_image" >/dev/null; then
  echo "PR #$pr already bumps to $new_image"
  exit 0
fi

old_version=$(sed -n 's/^version: "\(.*\)"$/\1/p' anki_mcp/config.yaml)
IFS=. read -r major minor _ <<<"$old_version"
new_version="$major.$((minor + 1)).0"

sed -i "s|anki-notes-mcp-server:$old_image|anki-notes-mcp-server:$new_image|" anki_mcp/Dockerfile anki_mcp/DOCS.md
sed -i "s/^version: \"$old_version\"$/version: \"$new_version\"/" anki_mcp/config.yaml
.github/scripts/changelog-entry.sh anki_mcp "$new_version" "Bump anki-notes-mcp-server to $new_image"
git add anki_mcp/CHANGELOG.md
git diff --stat

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git switch -C "$branch"
git commit -am "Bump anki-notes-mcp-server to $new_image"
git push --force origin "$branch"
title="Bump anki-notes-mcp-server to $new_image"
body="Upstream release: https://github.com/ledhed2222/anki-notes-mcp-server/releases/tag/$tag. Add-on version $old_version -> $new_version."
if [ -n "$pr" ]; then
  gh pr edit "$pr" --title "$title" --body "$body"
else
  gh pr create --base master --head "$branch" --title "$title" --body "$body"
fi
# PRs opened with GITHUB_TOKEN don't fire pull_request workflows, but a dispatch does, and its checks land on the PR's head commit.
gh workflow run ci.yml --ref "$branch"
