#!/bin/sh
# A Claude Code hook for PostToolUse: checks the PHP file that was just edited, and tells Claude what is wrong.
# It never changes a file, and does nothing in projects without a phpcs.xml.
# Exit codes are those of hooks: 0 is silent, 2 shows the messages to Claude, 1 is a warning for the user.

command -v jq >/dev/null 2>&1 || { echo "phpwhiff hook: jq is not installed" >&2; exit 1; }
file=$(jq -r '.tool_input.file_path // empty')
case "$file" in *.php) ;; *) exit 0 ;; esac
[ -f "$file" ] || exit 0

# The rules are those of the nearest phpcs.xml in the folder of the file or above it.
file=$(cd "$(dirname "$file")" && pwd)/$(basename "$file")
dir=$(dirname "$file")
while :; do
    for name in .phpcs.xml phpcs.xml .phpcs.xml.dist phpcs.xml.dist; do
        [ -f "$dir/$name" ] && break 2
    done
    [ "$dir" = / ] && exit 0
    dir=$(dirname "$dir")
done

PATH="$PATH:$HOME/.local/bin"
command -v phpwhiff >/dev/null 2>&1 || { echo "phpwhiff hook: phpwhiff is not installed" >&2; exit 1; }
cd "$dir" || exit 1
out=$(phpwhiff -q -n -s --no-colors --report=emacs --basepath="$dir" "$file" 2>&1)
case $? in
    0) exit 0 ;;
    1|2) ;;
    *) printf 'phpwhiff hook: nothing was checked.\n%s\n' "$out" | head -n 5 >&2; exit 1 ;;
esac

count=$(printf '%s\n' "$out" | wc -l | tr -d ' ')
{
    echo "phpwhiff: $count error(s) in this file. Fix those that your edit caused. Leave older ones alone."
    printf '%s\n' "$out" | head -n 20
    [ "$count" -le 20 ] || echo "... and $((count - 20)) more"
} >&2
exit 2
