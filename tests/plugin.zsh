#!/usr/bin/env zsh
# Run with zsh -f tests/plugin.zsh. No installed cowsay or network required.
set -eu
root=${${(%):-%x}:A:h:h}
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
unset COWSAY_ZSH_STARTUP COWSAY_ZSH_COW COWSAY_ZSH_JOKES_FILE

expect() {
  if [[ $1 != "$2" ]]; then
    print -ru2 -- "Expected '$2', got '$1' at $funcfiletrace[1]"
    exit 1
  fi
}

# A manager can source the plugin from a function, a compiled file or a symlink.
plugin="$tmp/with spaces"
mkdir -p "$plugin/cowsay" "$tmp/bin"
cp "$root"/{cowsay.plugin.zsh,init.zsh} "$plugin/"
ln -s "$plugin/cowsay.plugin.zsh" "$tmp/link.zsh"
zcompile -U "$plugin/cowsay.plugin.zsh"
sample='-n $HOME * \n "moo"'
printf ' \t\r\n  %s \r' "$sample" > "$plugin/cowsay/jokes.txt"

cat > "$tmp/bin/cowsay" <<'SH'
#!/bin/sh
if [ "$1" = -l ]; then
  case "$0" in
    *cowthink) printf 'tux\n' ;;
    *) printf 'Cow files in /some path:\n  moose-2\n' ;;
  esac
  exit "${LIST_STATUS:-0}"
fi
IFS= read -r message
printf '%s|%s|%s\n' "${0##*/}" "$*" "$message"
exit "${RENDER_STATUS:-0}"
SH
ln -s cowsay "$tmp/bin/cowthink"
chmod +x "$tmp/bin/cowsay"

cd "$tmp"
() { source ./link.zsh }
cd /
# Restrict PATH so accidental dependencies on shuf, rg, or ls fail.
expect "$(PATH=$tmp/bin joke)" "cowsay|-f moose-2|$sample"
expect "$(PATH=$tmp/bin dadjoke)" "cowthink|-f tux|$sample"
expect "$(PATH=$tmp/bin LIST_STATUS=1 joke)" "cowsay||$sample"
expect "$(PATH=$tmp/bin COWSAY_ZSH_COW=dragon joke)" "cowsay|-f dragon|$sample"
expect "$(PATH=$tmp/bin COWSAY_ZSH_COW=dragon dadjoke -f tux -W 30)" "cowthink|-f tux -W 30|$sample"

custom="$tmp/my jokes"
print -r -- 'Custom joke' > "$custom"
expect "$(PATH=$tmp/bin COWSAY_ZSH_JOKES_FILE=$custom joke)" 'cowsay|-f moose-2|Custom joke'
rc=0
PATH=$tmp/bin RENDER_STATUS=42 joke >/dev/null || rc=$?
expect "$rc" 42

expect_error() {
  local output rc=0
  output=$("$3" 2>&1) || rc=$?
  expect "$rc" "$1"
  [[ $output == *"$2"* ]] || { print -ru2 -- "Unexpected error: $output"; exit 1; }
}

PATH=$tmp expect_error 127 'cowsay not found' joke
PATH=$tmp expect_error 127 'cowthink not found' dadjoke
PATH=$tmp/bin COWSAY_ZSH_JOKES_FILE=$tmp/missing expect_error 1 'cannot read jokes' joke
printf ' \n\t\r\n' > "$custom"
PATH=$tmp/bin COWSAY_ZSH_JOKES_FILE=$custom expect_error 1 'no jokes' dadjoke

# Loading both entry points must never print twice or run arbitrary commands.
export plugin
export PATH="$tmp/bin:$PATH"
load='source "$plugin/init.zsh"; source "$plugin/cowsay.plugin.zsh"'
expect "$(zsh -fic "$load" 2>&1)" ''
expect "$(COWSAY_ZSH_STARTUP=joke zsh -fc "$load" 2>&1)" ''
expect "$(COWSAY_ZSH_STARTUP=joke zsh -fic "$load")" "cowsay|-f moose-2|$sample"
expect "$(COWSAY_ZSH_STARTUP=dadjoke zsh -fic "$load")" "cowthink|-f tux|$sample"
expect "$(COWSAY_ZSH_STARTUP=pwd zsh -fic "$load" 2>&1)" ''

print 'Plugin tests passed.'
