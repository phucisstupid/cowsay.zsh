# cowsay.zsh

A cow tells a dad joke in your terminal. Run `joke` for a speech bubble or
`dadjoke` for a thought bubble. The jokes are bundled with the plugin, so both
commands work offline.

```text
$ joke -f default
 _________________________________________
< What did the 0 say to the 8? Nice belt. >
 -----------------------------------------
        \   ^__^
         \  (oo)\_______
            (__)\       )\/\
                ||----w |
                ||     ||
```

Loading the plugin is silent by default. To get a joke whenever you open an
interactive shell, set [one option](#a-joke-at-startup) before loading it.

## Install

You need Zsh and [cowsay](https://github.com/cowsay-org/cowsay). The
`dadjoke` command uses `cowthink`, which comes with classic cowsay.

| Platform | Install cowsay |
| --- | --- |
| macOS with Homebrew | `brew install cowsay` |
| Debian or Ubuntu | `sudo apt install cowsay` |
| Arch Linux | `sudo pacman -S cowsay` |

Choose **one** installation method below. Open a new shell and run `joke` to
check the installation.

### Plugin managers

If you already use a manager, add the matching entry to its configuration.

| Manager | Entry | Where it goes |
| --- | --- | --- |
| [Zinit](https://github.com/zdharma-continuum/zinit) | `zinit light phucisstupid/cowsay.zsh` | In `.zshrc` after loading Zinit |
| [Antidote](https://antidote.sh/) | `phucisstupid/cowsay.zsh` | In `.zsh_plugins.txt` |
| [Antigen](https://github.com/zsh-users/antigen) | `antigen bundle phucisstupid/cowsay.zsh@main cowsay.plugin.zsh` | In `.zshrc` before `antigen apply` |
| [Zimfw](https://github.com/zimfw/zimfw) | `zmodule phucisstupid/cowsay.zsh` | In `.zimrc`, then run `zimfw install` |
| [zplug](https://github.com/zplug/zplug) | `zplug "phucisstupid/cowsay.zsh", use:"cowsay.plugin.zsh"` | Before `zplug load`, then run `zplug install` |
| [Zgenom](https://github.com/jandamm/zgenom) | `zgenom load phucisstupid/cowsay.zsh` | Before `zgenom save`, then run `zgenom reset` to rebuild the cache on next launch |
| [Zap](https://github.com/zap-zsh/zap) | `plug "phucisstupid/cowsay.zsh"` | In `.zshrc` after loading Zap |
| [Znap](https://github.com/marlonrichert/zsh-snap) | `znap source phucisstupid/cowsay.zsh` | In `.zshrc` after loading Znap |
| [zcomet](https://github.com/agkozak/zcomet) | `zcomet load phucisstupid/cowsay.zsh` | In `.zshrc` before `zcomet compinit` |

For [Sheldon](https://sheldon.cli.rs/), add this block to `plugins.toml`
(usually `~/.config/sheldon/plugins.toml`).

```toml
[plugins.cowsay]
github = "phucisstupid/cowsay.zsh"
use = ["cowsay.plugin.zsh"]
```

### Oh My Zsh

Clone the plugin into a directory named `cowsay` so Oh My Zsh can find
`cowsay.plugin.zsh`.

```zsh
git clone https://github.com/phucisstupid/cowsay.zsh.git \
  "${ZSH_CUSTOM:-${ZSH:-$HOME/.oh-my-zsh}/custom}/plugins/cowsay"
```

In `.zshrc`, add this after your existing `plugins=(...)` line and before
`source "$ZSH/oh-my-zsh.sh"`.

```zsh
plugins+=(cowsay)
```

### Prezto

```zsh
git clone https://github.com/phucisstupid/cowsay.zsh.git \
  "${ZDOTDIR:-$HOME}/.zprezto/contrib/cowsay"
```

Add `'cowsay'` to the existing `zstyle ':prezto:load' pmodule` list in
`.zpreztorc`.

### Manual

Clone the repository once.

```zsh
git clone https://github.com/phucisstupid/cowsay.zsh.git "$HOME/cowsay.zsh"
```

Add this line to `.zshrc`.

```zsh
source "$HOME/cowsay.zsh/cowsay.plugin.zsh"
```

## Usage

```zsh
joke                 # A random character says a joke
dadjoke              # A random character thinks a joke
cowsay -l            # List the characters installed on your system
joke -f dragon       # Pick a character for this joke
dadjoke -f tux -W 30 # Wrap the thought bubble at 30 columns
```

With no arguments, both commands pick a random installed character. If the
list is unavailable, you get the default cow. Any flags go directly to
`cowsay` or `cowthink` and override automatic character selection.

### A joke at startup

Put this **before** your plugin manager loads plugins or before the manual
`source` line in `.zshrc`.

```zsh
COWSAY_ZSH_STARTUP=joke
```

Use `dadjoke` instead for a thought bubble. Remove the setting to turn it off.
The plugin prints at most once per interactive shell, even if you reload
`.zshrc`. If you used the old Zinit `atload"joke"` hook, remove it when enabling
this setting so the hook doesn't print a second joke.

### Pick a character or supply your own jokes

Both settings are optional. Put them before the plugin loads if you want them
to apply to the startup joke.

```zsh
COWSAY_ZSH_COW=dragon
COWSAY_ZSH_JOKES_FILE="$HOME/.config/zsh/my-jokes.txt"
```

Use one joke per line. Blank lines and surrounding whitespace are ignored.
Unset `COWSAY_ZSH_COW` to restore random characters and
`COWSAY_ZSH_JOKES_FILE` to return to the [bundled jokes](cowsay/jokes.txt).

## Updates and troubleshooting

The [daily workflow](.github/workflows/update_jokes.yml) refreshes the
collection from [icanhazdadjoke](https://icanhazdadjoke.com/). To get fresh
jokes, update the plugin with your manager or run
`git -C "$HOME/cowsay.zsh" pull --ff-only` for a manual install.

- **Command missing?** Run `command -v cowsay cowthink`. On Debian and Ubuntu,
  add `path+=(/usr/games)` before loading the plugin if the commands are there
  but the directory is missing from `PATH`.
- **Cannot read jokes?** Keep the whole repository together. If you set
  `COWSAY_ZSH_JOKES_FILE`, check that it points to a readable, nonempty file.

Run `zsh -f tests/plugin.zsh` from the repository to test the plugin without
installing cowsay.

[MIT License](LICENSE) · [phucisstupid](https://github.com/phucisstupid)
