#!/bin/bash
set -euo pipefail

# A rerun of an old workflow must never replace a newer release.
if [[ $(gh api "repos/$GITHUB_REPOSITORY/commits/main" --jq .sha) != "$GITHUB_SHA" ]]; then
    echo "main has advanced; skipping this build."
    exit 0
fi
if git show-ref --verify --quiet "refs/tags/$VERSION"; then
    echo "Tag $VERSION already exists; refusing to replace it." >&2
    exit 1
fi

read -ra games <<< "${GAMES:?Missing game list}"
registry="ghcr.io/${GITHUB_REPOSITORY,,}"
notes="$RUNNER_TEMP/release.md"
{
    echo "Linux amd64 · Xonotic $XONOTIC_VERSION · [Configuration guides]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/tree/$VERSION/docs)"
    echo
    echo '```sh'
    for game in "${games[@]}"; do
        echo "docker pull $registry/$game:$VERSION"
    done
    echo '```'
    echo
    echo '| Server | Image digest |'
    echo '| --- | --- |'
} > "$notes"

# Resolve every candidate before moving any release tags.
declare -A digests
for game in "${games[@]}"; do
    digest=$(docker buildx imagetools inspect "$registry/$game:build-$GITHUB_RUN_ID" \
        --format '{{json .Manifest}}' | jq -er '.digest')
    [[ $digest =~ ^sha256:[0-9a-f]{64}$ ]]
    digests[$game]=$digest
    echo "| $game | \`$digest\` |" >> "$notes"
done
for game in "${games[@]}"; do
    image="$registry/$game"
    docker buildx imagetools create --prefer-index=false \
        --tag "$image:$VERSION" --tag "$image:latest" "$image@${digests[$game]}"
done

# GitHub creates the missing tag at this exact commit with the release.
gh release create "$VERSION" --target "$GITHUB_SHA" \
    --title "Game servers $VERSION" --notes-file "$notes"
