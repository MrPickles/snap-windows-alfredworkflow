#!/bin/zsh

set -euo pipefail

script_directory=${0:A:h}
cd -- "$script_directory"

plutil -lint info.plist >/dev/null

workflow_name=$(/usr/libexec/PlistBuddy -c 'Print :name' info.plist)
if [[ -z "$workflow_name" ]]; then
	print -u2 'error: info.plist has an empty workflow name'
	exit 1
fi

temporary_directory=$(mktemp -d "${TMPDIR:-/tmp}/alfred-workflow-build.XXXXXX")
trap 'rm -rf -- "$temporary_directory"' EXIT

# Compile as a local validation step; GitHub's runner does not have Chrome or
# Obsidian installed, so release CI explicitly skips this app-aware check.
if [[ "${SKIP_APPLESCRIPT_COMPILE:-0}" != "1" ]]; then
	osacompile -o "$temporary_directory/layout.scpt" layout.applescript
fi

workflow_files=(info.plist layout.applescript)
if [[ -f icon.png ]]; then
	workflow_files+=(icon.png)
fi

output_path="$script_directory/$workflow_name.alfredworkflow"
temporary_archive="$temporary_directory/$workflow_name.alfredworkflow"

/usr/bin/zip -j -q "$temporary_archive" "${workflow_files[@]}"
mv -f -- "$temporary_archive" "$output_path"

print "Built $output_path"
