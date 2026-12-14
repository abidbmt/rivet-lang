#!/bin/sh
# The npm packages the forms mount as npm/<name>/package, at the versions timed, each checked
# against the sha256 it had then. Usage: sh bench/targets/fetch-npm.sh [folder], /tmp/rc/npm by default.
set -eu
NPM="${1:-${NPM:-/tmp/rc/npm}}"
mkdir -p "$NPM"
while read -r name package version sum; do
	file="$NPM/$name.tgz"
	base="${package##*/}"
	if [ ! -f "$file" ]; then
		curl -fsSL "https://registry.npmjs.org/$package/-/$base-$version.tgz" -o "$file"
	fi
	echo "$sum  $file" | sha256sum -c --quiet
	rm -rf "$NPM/$name"
	mkdir -p "$NPM/$name"
	tar -xzf "$file" -C "$NPM/$name"
done <<'LIST'
anatta @rbxts/anatta 0.0.0-a-ts 40b7aebfb0dc843a3ec6e80e92c3884beda71316b02acb94b4e6e29ab761f178
djecs @rbxts/djecs 0.1.0 6ba187e5f64dde8bcf4b9ac304c581bbd267882e7af86df484c0e258efd55b1d
ecr @rbxts/ecr 0.9.0-ts.0 fb73a1720ecd86d8d1210d1bc8a0f77f0a5aa36f3e57e9f53ba59ac546c2e4b0
ecs-lite @rbxts/ecs-lite 2.0.0 10e81fd4b1d332574fc17838ff9ea25201efadc86fc0580d1635d84ca3e0553f
rblx-ecs @rbxts/rblx-ecs 1.3.2 a7a06ad91fbc5d89a8c016d80d9caa18a0b3140881a18fd688be71f722551f80
rblx-object-utils @rbxts/rblx-object-utils 1.0.3 28f75c07895cdb6eca34ee01d34a5eb01c88eb90da3ec5f9a4d5c2971d076e32
stitch @rbxts/stitch 1.0.5 d6c5ac809610cfe18ab0cd385b06b6dcf6f52b491b0e41f2f09435ac8e16bf08
roblox-ts roblox-ts 3.0.0 94e7ee8db40d0fab605601312838ca8d6d72242e78a8f01e02467f53c4232757
LIST
