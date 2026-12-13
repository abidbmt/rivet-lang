#!/bin/sh
# Fetches the sources research/alloy.md and research/flamework.md read,
# at the versions they read, into one folder:
#
#   research/scripts/fetch.sh /tmp/rival-src
#
# Nothing fetched is built or run.
set -eu

out=${1:?usage: fetch.sh DIR}
mkdir -p "$out"
cd "$out"

# name, repository, the ref the notes link to
while read -r name repo ref; do
	if [ ! -d "$name" ]; then
		git clone --quiet "https://github.com/$repo.git" "$name"
	fi
	git -C "$name" checkout --quiet "$ref"
	echo "$name $(git -C "$name" log -1 --format='%h %ad' --date=short)"
done <<'EOF'
alloy alloy-luau/alloy v0.2.1
alloy-rfcs alloy-luau/rfcs 7da2029
flamework-core rbxts-flamework/core v1.3.2
flamework-networking rbxts-flamework/networking v1.3.2
flamework-components rbxts-flamework/components v1.3.2
flamework-transformer rbxts-flamework/transformer v1.3.2
flamework-documentation rbxts-flamework/documentation 4c26388
fw-binary-serializer Fireboltofdeath/flamework-binary-serializer v0.7.0
EOF

# @rbxts/t has no git tag for 3.2.1, so it comes from npm.
mkdir -p npm-t
curl -sSL https://registry.npmjs.org/@rbxts/t/-/t-3.2.1.tgz | tar -xz -C npm-t
echo "npm-t @rbxts/t $(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' npm-t/package/package.json)"
