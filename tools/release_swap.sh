#!/bin/sh
# Puts a file on a release in place of the one of the same name there, never
# leaving the release without it (21 December: the baked Mac app came to
# 2.27 GB, over GitHub's 2 GB limit for a release file; `gh release upload
# --clobber` took the Linux build off first and then the upload was refused,
# so the Mac release was left with nothing to download). The new file goes
# up under a name of its own first; only once it's there is the old one
# deleted and the new one renamed. A file at or over the limit isn't tried:
# the one there stays, and it says so. Exit 0 once it's on the release; 3
# when it was too big and 1 when the upload failed (the one there stays).
#   tools/release_swap.sh <release tag> <file>
set -e
tag="$1"
file="$2"
repo="${GITHUB_REPOSITORY:-fg29cw8knf-wq/covenant-war}"
limit=2147483648
size=$(wc -c < "$file" | tr -d ' ')
name=$(basename "$file")
if [ "$size" -ge "$limit" ]; then
	echo "release_swap: $name is $size bytes, over GitHub's 2 GB limit for a release file: the $name already on the $tag release stays."
	exit 3
fi
tmpdir=$(mktemp -d)
new="$tmpdir/new-$name"
cp "$file" "$new"
gh release delete-asset "$tag" "new-$name" --repo "$repo" --yes 2>/dev/null || true
if ! gh release upload "$tag" "$new" --repo "$repo"; then
	echo "release_swap: the upload of $name failed: the one already on the $tag release stays."
	gh release delete-asset "$tag" "new-$name" --repo "$repo" --yes 2>/dev/null || true
	exit 1
fi
gh release delete-asset "$tag" "$name" --repo "$repo" --yes 2>/dev/null || true
id=$(gh api "repos/$repo/releases/tags/$tag" --jq ".assets[] | select(.name == \"new-$name\") | .id")
gh api -X PATCH "repos/$repo/releases/assets/$id" -f name="$name" > /dev/null
rm -rf "$tmpdir"
echo "release_swap: $name ($size bytes) is on the $tag release."
