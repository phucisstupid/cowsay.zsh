# Managers may source this file through a symlink or from a temporary directory.
typeset -g _cowsay_zsh_dir="${${(%):-%x}:A:h}"

function _cowsay_zsh_render {
  emulate -L zsh
  setopt extendedglob
  local renderer=$1
  shift

  if (( ! $+commands[$renderer] )); then
    print -u2 -r -- "cowsay.zsh: $renderer not found. Install cowsay and check your PATH."
    return 127
  fi

  local file="${COWSAY_ZSH_JOKES_FILE:-$_cowsay_zsh_dir/cowsay/jokes.txt}"
  if [[ ! -f $file || ! -r $file ]]; then
    print -u2 -r -- "cowsay.zsh: cannot read jokes from $file"
    return 1
  fi

  local line
  local -a jokes
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line##[[:space:]]#}
    line=${line%%[[:space:]]#}
    [[ -n $line ]] && jokes+=("$line")
  done < "$file"
  if (( ! $#jokes )); then
    print -u2 -r -- "cowsay.zsh: no jokes in $file"
    return 1
  fi

  # Explicit flags override the configured cow and skip discovery.
  local cow=${COWSAY_ZSH_COW:-} listing
  if (( ! $# )) && [[ -z $cow ]] && listing=$(command "$renderer" -l </dev/null 2>/dev/null); then
    local name IFS=$' \t\n'
    local -a cows
    # Classic cowsay prints directory headers and wrapped lists. Newer
    # versions print one name per line when output is captured.
    for line in "${(@f)listing}"; do
      [[ $line == *:[[:space:]]# ]] && continue
      for name in ${=line}; do
        [[ $name == [[:alnum:]_][[:alnum:]_.+-]# ]] && cows+=("$name")
      done
    done
    (( $#cows )) && cow=${cows[RANDOM % $#cows + 1]}
  fi
  if (( ! $# )) && [[ -n $cow ]]; then
    set -- -f "$cow"
  fi

  command "$renderer" "$@" <<< "${jokes[RANDOM % $#jokes + 1]}"
}

function joke {
  _cowsay_zsh_render cowsay "$@"
}

function dadjoke {
  _cowsay_zsh_render cowthink "$@"
}

# Some managers source more than one entry point in the same shell.
if [[ -o interactive && -z ${_cowsay_zsh_started-} ]]; then
  case ${COWSAY_ZSH_STARTUP-} in
    joke|dadjoke)
      typeset -g _cowsay_zsh_started=1
      "$COWSAY_ZSH_STARTUP" || true
      ;;
  esac
fi
