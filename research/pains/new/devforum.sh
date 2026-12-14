#!/bin/sh
# Fetches DevForum's top topics, by likes, through the forum's own JSON (no sign-in): ten pages of thirty each, all
# time and the past year, in the categories where developers ask for features and help. Writes devforum.tsv.
# Run as: sh devforum.sh /tmp/df
dest=$1; mkdir -p "$dest"
for spec in feature-requests/engine-features/23:all feature-requests/engine-features/23:yearly \
            feature-requests/studio-features/24:all feature-requests/studio-features/24:yearly \
            help-and-feedback/scripting-support/55:all help-and-feedback/scripting-support/55:yearly \
            bug-reports/engine-bugs/28:yearly; do
  c=${spec%%:*}; p=${spec##*:}; n=$(echo "$c" | tr '/' '_')
  for pg in 0 1 2 3 4 5 6 7 8 9; do
    curl -s "https://devforum.roblox.com/c/$c/l/top.json?period=$p&page=$pg" -o "$dest/${n}_${p}_$pg.json"; sleep 0.7
  done
done
python3 -I "$(dirname "$0")/devforum.py" "$dest" > "$(dirname "$0")/devforum.tsv"
