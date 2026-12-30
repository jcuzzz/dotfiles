# dotfiles

Personal Bash, tmux, Neovim, Vim, Git, Starship, psql, herdr, Claude Code
and Tridactyl (Firefox) settings for one person working across:

- a **workstation**: WSL Ubuntu or a Linux desktop (Ubuntu or Fedora), with a
  full Neovim IDE
- **servers**: Ubuntu/Debian VMs reached over SSH (PostgreSQL/dbt warehouse
  VMs, cloud instances, homelab)
- **minimal** environments: containers, recovery shells, unfamiliar boxes

Same keys everywhere: `Ctrl-s` tmux prefix, `Ctrl-h/j/k/l` across tmux panes
and editor splits, vi copy mode, the same aliases.

## What this repo is (and isn't)

| Concern | Handled by |
|---|---|
| Personal shell, editor, tmux, git settings | **this repo**, linked with GNU Stow |
| Installing programs (tmux, neovim, fzf, ...) | `bootstrap.sh` (apt or dnf + a few release builds), or by hand |
| Servers: packages, users, SSH hardening, PostgreSQL, dbt | Ansible, kept separately |

`install.sh` only links config: it installs no software, needs no sudo
once stow is present, and never changes your login shell. `bootstrap.sh` is
the optional step before it that installs the programs.

## Install

```sh
git clone https://github.com/jcuzzz/dotfiles ~/dotfiles   # any path works
~/dotfiles/bootstrap.sh --profile server   # workstation (default) | server | minimal
exec bash
```

That installs the profile's programs (see [Programs](#programs)) and then
runs `install.sh`. On a box where the programs are already there, or where
Ansible handles them, link only:

```sh
sudo apt install stow                    # once per machine (Fedora: sudo dnf install stow)
~/dotfiles/install.sh --profile server
```

| Command | Does |
|---|---|
| `./bootstrap.sh --profile NAME` | install that profile's programs, then `install.sh --profile NAME` |
| `./bootstrap.sh --profile NAME --dry-run` | list what it would install and link; change nothing |
| `./install.sh --profile NAME` | link that profile's packages; unlink the rest |
| `./install.sh --profile NAME --dry-run` | show what would happen; change nothing |
| `./install.sh --uninstall` | remove every link stow made |

`install.sh` is a thin wrapper around GNU Stow:

- **Stow** creates the symlinks, skips ones that are already right (so
  re-running is safe), and refuses to overwrite anything it doesn't own.
- **The wrapper** picks the packages for the profile. It moves files that
  would block stow, such as the stock `~/.bashrc` on a fresh Ubuntu, to
  `~/.dotfiles-backup/<timestamp>/`, and replaces absolute links left by
  this repo's old installer.

Every run happens in three steps:
1. **Plan:** list the files to move and the old links to replace.
2. **Preflight:** simulate the whole stow run (`stow --simulate`). If
   anything *else* is in the way, such as a symlink pointing somewhere
   unrelated, the run stops here with HOME untouched: nothing moved,
   nothing linked. Move the listed path aside and re-run.
3. **Execute:** move, then link. If stow still fails at this point (only
   possible if HOME changed during the run), the moved files are put back.

So a failed install never leaves you without a `~/.bashrc`.

### Profiles

A profile is just a list of packages (top-level folders here, laid out
like `$HOME`):

| Package | Links | workstation | server | minimal |
|---|---|:-:|:-:|:-:|
| `bash` | `~/.bashrc`, `~/.bashrc.d/` | ✓ | ✓ | ✓ |
| `git` | `~/.gitconfig` | ✓ | ✓ | ✓ |
| `vim` | `~/.vimrc` (plain Vim; also the base of nvim-lite) | ✓ | ✓ | ✓ |
| `tmux` | `~/.config/tmux/` | ✓ | ✓ | |
| `nvim` | `~/.config/nvim/`: full IDE, lazy.nvim, LSP, DAP ([README](nvim/.config/nvim/README.md)) | ✓ | | |
| `nvim-lite` | `~/.config/nvim/`: no plugins, no network, OSC 52 copy | | ✓ | |
| `starship` | `~/.config/starship.toml` | ✓ | ✓ | |
| `psql` | `~/.psqlrc` | ✓ | ✓ | |
| `herdr` | `~/.config/herdr/config.toml` ([herdr](#herdr)) | ✓ | | |
| `claude` | `~/.claude/settings.json` ([Claude Code](#claude-code)) | ✓ | | |
| `tridactyl` | `~/.config/tridactyl/` ([Firefox](#firefox-tridactyl)) | ✓ | | |

Packages are the only difference between profiles. The config files
themselves are the same on every machine. Anything optional (fzf, zoxide,
starship, direnv, git prompt, `docker`/`kubectl` aliases) switches itself on
only when that program is installed. A bare container therefore gets plain
Bash, and nothing errors.

Want stow directly? `stow -d ~/dotfiles -t ~ bash git vim tmux nvim-lite`
does the same as `--profile server` minus the backup step. For `herdr`, run
`mkdir -p ~/.config/herdr` first: herdr keeps its sessions and plugins in
that directory, so `install.sh` keeps it a real directory and links only
`config.toml` into it. Left to itself, stow would make the whole directory
a link into the repo. The same goes for `claude`: `mkdir -p ~/.claude` first.

### Without stow

On a box where you can't install anything:

```sh
bash --rcfile ~/dotfiles/bash/.bashrc     # try it, nothing written to HOME
ln -s ~/dotfiles/bash/.bashrc ~/.bashrc   # or link by hand (move the old one first)
ln -s ~/dotfiles/vim/.vimrc ~/.vimrc
```

Or copy just `.bashrc`, `.bashrc.d/` and `.vimrc` over.

## Programs

`bootstrap.sh --profile NAME` installs these. Anything already on PATH is
skipped, however it got there, so re-running is safe:

| Profile | apt or dnf (with sudo, or as root) | Release builds into `~/.local` (no sudo) |
|---|---|---|
| minimal | stow git vim | |
| server | + tmux neovim fzf ripgrep jq curl ca-certificates | starship |
| workstation | + zoxide fd-find direnv shellcheck build-essential unzip nodejs npm golang-go python3-venv (Neovim from the release instead) | Neovim 0.12+ (`~/.local/opt/nvim`), tree-sitter CLI, starship, herdr |

The names are Debian's. On Fedora (or anywhere with dnf and no apt-get)
bootstrap uses dnf and translates the few that differ: `build-essential` is
`gcc make`, `vim` is `vim-enhanced`, `shellcheck` is `ShellCheck`,
`golang-go` is `golang`, `npm` is `nodejs-npm`, and `python3-venv` is just
`python3`. Packages a release doesn't have (e.g. zoxide before Ubuntu 22.04) are
skipped with a warning. Without apt, dnf or sudo it lists what to install and
carries on. Release builds come from each project's latest GitHub release
(x86_64 and arm64). Not included: a Nerd Font for the terminal, and
anything per-project.

`install.sh` notes any of tmux, nvim, starship and herdr that are missing for the
profile it linked, and a Neovim too old for the IDE config.

Every program is optional. Without one, the configs still load:

| Program | Used for |
|---|---|
| Neovim 0.12+ | workstation IDE (nvim-treesitter's `main` branch needs 0.12). Ubuntu's apt build is older, so bootstrap uses the [official tarball](https://github.com/neovim/neovim/releases). `.bashrc` puts `/opt/nvim/bin` ahead of `~/.local/bin`, so an old Neovim in `/opt/nvim` hides the new one; bootstrap warns about that. nvim-lite works with apt's build |
| tree-sitter CLI 0.26.1+, C compiler | building treesitter parsers for the IDE |
| tmux 3.2+ | sessions, OSC 52 copy |
| fzf, zoxide | `Ctrl-R`, `Ctrl-T`, `Alt-C`; `z`/`zi`; the `tm` picker |
| starship | prompt (not in older Ubuntu repos, hence the release build) |
| direnv | per-project env from `.envrc` (keep secrets in gitignored `.envrc` files) |
| ripgrep, fd, jq | search and JSON; Telescope uses rg/fd |
| herdr | multiplexer for AI coding agents; see [herdr](#herdr) |

## Updating

Everything is a symlink, so editing `~/.bashrc` edits the repo. Commit and
push, then on the other machines:

```sh
cd ~/dotfiles && git pull && ./install.sh --profile <same profile>
exec bash        # tmux: prefix r; nvim: restart
```

If you delete or rename a file in a package, run `stow -R -d ~/dotfiles -t ~
<package>` once to drop the old link. On the workstation, after a pull run
`nvim -c "Lazy restore" -c qa` to match `lazy-lock.json`.

A pull that adds a *program* (as herdr did) needs `./bootstrap.sh --profile
<same profile>` instead of `install.sh`. It installs only what is missing,
then links. Programs themselves aren't updated by a pull: bootstrap skips
anything already on PATH. Update herdr with `herdr update`.

## Per-machine settings (never committed)

| File | For |
|---|---|
| `~/.bashrc.local` | PATHs, proxies, work aliases. Sourced last |
| `~/.gitconfig.local` | e.g. a work email: `[user] email = ...` |
| `~/.vimrc.local` | Vim and nvim-lite tweaks |
| `~/.config/tmux/local.conf` | tmux tweaks (gitignored) |
| `nvim/.../lua/config/local.lua`, `lua/plugins/local.lua` | IDE settings / plugins (gitignored) |

### Git on servers

`~/.gitconfig` sets your name and email everywhere it is linked, every
profile included. On a shared or service account (e.g. a `deploy` or
`postgres` user), override it so commits aren't attributed to you:

```sh
git config -f ~/.gitconfig.local user.name  "deploy@db1"
git config -f ~/.gitconfig.local user.email "ops@example.internal"
```

Authentication: GitHub HTTPS goes through `gh` only where it is installed.
Elsewhere git falls back to its normal prompt; nothing stores tokens on
disk. On servers, prefer SSH:
- agent forwarding (`ssh -A server`, or `ForwardAgent yes` for trusted
  hosts in `~/.ssh/config`) to push with your own key
- a read-only deploy key on servers that only pull

Secrets never go in the repo: database passwords in `~/.pgpass` (mode 600)
or `~/.pg_service.conf`, cloud keys in `~/.aws/`, SSH keys in `~/.ssh/`.

## Shell

`~/.bashrc` keeps Ubuntu's defaults plus a few additions:
- on Fedora/RHEL, `/etc/bashrc` loaded first, as Fedora's stock `~/.bashrc`
  does (completion, umask, the terminal's directory tracking). Debian and
  Ubuntu's bash reads `/etc/bash.bashrc` by itself, and has no `/etc/bashrc`
- larger history, timestamped, written after every command
- `EDITOR` set to nvim, falling back to vim, then vi
- `~/.local/bin` and `/opt/nvim/bin` added to PATH once
- `~/.bashrc.d/aliases.sh` and `~/.bashrc.d/tools.sh` loaded

It does nothing in non-interactive shells, so `scp`, `sftp`, `rsync`,
`ssh host cmd` and Ansible behave exactly as on a stock system. Sourcing it
twice doesn't duplicate PATH entries or prompt hooks. `vi`/`vim` open
Neovim only when it is installed and you aren't root.

Aliases. Each exists only if its program does, and none change how `rm`,
`cp`, `mv` etc. behave:

| | |
|---|---|
| Navigation | `..` `...` `....`, `mkcd dir`, `z foo` / `zi` |
| Files | `ll` `la` `l`, `lt` (newest last), `dus` (sizes here), `dfh` (real disks) |
| Git | `g`, `gs`, `gd`, `gds`, `gl` |
| Admin | `ports`, `psg name`, `sc` / `scs` (systemctl), `failed` |
| Logs | `jf` (follow journal), `ju unit`, `jboot`, `lessf file` |
| Other | `py`, `dps`, `k`, `tf`, `tm`, `reload` (`exec bash`), `alert` |

The prompt is Ubuntu's `user@host:dir$`, with ` (branch)` when git is
installed. When Starship is installed it replaces that with `user:dir (branch)$`:
`@host` appears only over SSH, the path starts at the repo root inside a git
repo (otherwise the last 3 folders), and git status symbols follow the branch
(e.g. `?` untracked, `!` modified, `+` staged). Settings are in
`starship/.config/starship.toml`.

## tmux and SSH

Prefix `Ctrl-s`; sessions, windows and panes are numbered from 1. Everything else is listed in `tmux/.config/tmux/tmux.conf`.

| Key | Does |
|---|---|
| `Ctrl-h/j/k/l` | move between panes *and* Vim/Neovim splits (IDE, nvim-lite and plain Vim) |
| `prefix \|` / `prefix -`, `prefix c` | split right / below / new window, in the current directory |
| `Alt-1..9`, `prefix Tab` | jump to window, last window |
| `prefix Enter` | copy mode (`v` select, `y` copy) |
| `prefix b` / `prefix B` | hide the pane in a background `hidden` window / bring it back |
| `prefix s` / `prefix S` | pick session / window |
| `prefix d` | detach |
| `F12` | nested tmux: send all keys to the inner (remote) one; `F12` again to return |

tmux never starts automatically. To keep work alive on a server across
disconnects:

```sh
ssh db1
tm          # attach to session "main", creating it if needed (tm etl: named)
...         # prefix d, or just lose the connection
ssh db1
tm          # back where you were; tmux ls lists sessions
```

Sessions survive disconnects, not reboots. Over SSH the status bar shows an
amber `host:session` badge, so a remote tmux inside your local one is easy
to tell apart. Press `Ctrl-a` twice to reach the inner one, or use `F12`.

## Clipboard

- **tmux:** `set-clipboard on` sends copies to your terminal as OSC 52.
  They land on the clipboard of the machine you are sitting at, even from a
  server, even through nested tmux. Supported by Windows Terminal, WezTerm,
  kitty, Alacritty, iTerm2, foot and recent xterm. tmux only sends it when
  the terminal advertises support, so others just get no clipboard, never
  stray characters. With a local display (WSLg, desktop) tmux also pipes to
  `xclip` if installed.
- **nvim-lite** (Neovim 0.10+, no display): yanks go out via OSC 52 the same
  way. `p` pastes your last yank. For text from your own machine use the
  terminal's paste key, because reading the clipboard over OSC 52 is blocked
  or prompts in most terminals.
- **The workstation IDE** uses xclip (WSLg), unchanged.
- **Plain Vim and Neovim older than 0.10** have no OSC 52. Copy with tmux
  copy mode instead.

What has been verified automatically, with a real tmux client attached
under `script(1)` and every byte it receives recorded:
- tmux copy mode sends `ESC ] 52 ; ; <base64>`.
- A yank in nvim-lite inside tmux reaches the terminal as
  `ESC ] 52 ; c ; <base64>`.
- With `TERM=vt100` (no OSC 52 support) the copy still lands in the tmux
  buffer, and no escape bytes are sent.

tmux sends an empty selection parameter (`52;;`). Windows Terminal, WezTerm,
kitty and iTerm2 treat that as the clipboard. Plain xterm needs
`XTerm*selectToClipboard: true`.

What needs checking by hand, because it depends on your terminal:
1. From your workstation terminal: `ssh server`, run `tmux`, run
   `echo hello`. Press `prefix Enter`, select with `v`, press `y`, then
   paste into a local app.
2. On the server, inside tmux: `nvim file`, `yy`, paste locally.
3. The same through nested tmux (local tmux -> ssh -> remote tmux).
4. Windows Terminal: OSC 52 writes are on by default. Large copies (above
   ~100 KB) may be dropped by some terminals.

## herdr

[herdr](https://herdr.dev) is a terminal multiplexer for AI coding agents
(Claude Code, Codex, ...). It shows each agent's state (working, blocked,
done) in a sidebar, and keeps panes running in a background server across
detaches and lost SSH connections. Workstation only; on another profile,
add `herdr` to that profile in both scripts.

```sh
herdr                              # start, or reattach
herdr integration install claude   # once per machine, if onboarding was skipped
herdr update                       # self-update (bootstrap put it in ~/.local/bin)
```

Prefix `Ctrl-b`, herdr's default. `Ctrl-s` stays tmux's, so a tmux inside a
herdr pane (`ssh db1`, `tm`) still gets its own prefix. `prefix ?` lists
every binding. Mouse works for panes, tabs and splits.

The first run shows onboarding, which installs agent hooks into that
machine's `~/.claude` and writes `onboarding = false` to `config.toml`.
`config.toml` is a link into the repo, so that line, and anything changed
in herdr's settings screen, shows up in `git diff`. Commit it like any
other edit. The hooks aren't in the repo, so on other machines run
`herdr integration install claude`. Sessions and plugins stay in
`~/.config/herdr/`, which is a real directory and never in git.

## Claude Code

`~/.claude/settings.json` is a link into the repo, so it applies on every
workstation. It turns off Claude's co-author line in commits and PRs
(`attribution`), and carries the herdr hook that `herdr integration install
claude` added. Credentials, history and the hook script stay in `~/.claude/`,
which is a real directory and never in git. A setting changed from inside
Claude Code shows up in `git diff`; commit it like any other edit.

## Firefox (Tridactyl)

[Tridactyl](https://github.com/tridactyl/tridactyl) gives Firefox vim keys.
Two steps are by hand, once per machine:

1. Install the extension from
   [addons.mozilla.org](https://addons.mozilla.org/firefox/addon/tridactyl-vim/).
2. In Firefox run `:nativeinstall` and paste the command it copies into a
   shell. This native messenger lets the extension read files and run
   commands as you; `tridactylrc` and the nvim key need it. Then run
   `:source`. Later Firefox starts load `tridactylrc` by themselves.

| Keys | Do |
|---|---|
| `H` / `L` | previous / next tab (like nvim buffers) |
| `J` / `K` | history back / forward |
| `Space fb`, `Space bd`, `Space bo` | pick a tab, close it, close the others |
| `/`, `n`, `N` | search |
| `Ctrl-i` in a text box | edit it in nvim |

The rest is Tridactyl's defaults (`:help`). `editorcmd` expects Ptyxis and
`~/.local/bin/nvim`; change it on a machine with another terminal.

## psql

`~/.psqlrc` changes only interactive behaviour:
- a `user@host:port/db` prompt that marks open transactions
- per-database history
- `ON_ERROR_ROLLBACK interactive`
- upper-case keyword completion

Query output is untouched, so scripts calling `psql` without `-X` see no
difference. Opt-in helpers: `:timing`, `:x`, `:nulls`, `:activity`.

## Recovery

| Situation | Do |
|---|---|
| Install stopped with "would conflict on the paths marked *" | nothing was changed (preflight). Move the listed path aside, re-run |
| Want an original back | `rm ~/.bashrc && mv ~/.dotfiles-backup/<timestamp>/.bashrc ~/` |
| Remove everything | `./install.sh --uninstall` (links only; backups and other files untouched) |
| Shell broken after an edit | `bash --norc`, fix the file, `exec bash` |
| SSH login doesn't load `.bashrc` | make `~/.bash_profile` (or `~/.profile`) contain `. ~/.bashrc` |
| Old `~/.tmux.conf` interferes | tmux loads it as well as `~/.config/tmux/tmux.conf`; move it aside |
| `~/.config is a symlink` error | it was folded into a repo by some stow run. Replace it with a real dir: `mv ~/.config ~/.config.link && mkdir ~/.config`, then re-run |

## Testing

```sh
tests/run.sh      # needs stow; tmux/vim/nvim checks run if installed
shellcheck install.sh bootstrap.sh tests/run.sh bash/.bashrc bash/.bashrc.d/*.sh
```

What the tests cover. Each runs in a throwaway HOME against a copy of the
repo cloned at a path with spaces:
- every profile, re-runs, and profile switches
- `~/.config/herdr` stays a real directory, and existing herdr state is left alone
- `~/.claude` stays a real directory
- dry-run and uninstall changing nothing
- backups of a stock `~/.bashrc`, and stow's refusal on a foreign link
- migration from the old installer's absolute links
- that `~/.config` is never folded into the repo
- bash startup: silent when non-interactive, no duplicated hooks, works on
  a bare system
- the tmux config loading, `.vimrc` in Vim, nvim-lite starting cleanly
- the missing-program notes, and `bootstrap.sh --dry-run` for every
  profile (the real run needs sudo and network, so CI does that)

CI (`.github/workflows/ci.yml`) runs ShellCheck and the suite on Ubuntu
24.04 with apt's stow, tmux, vim and neovim. It runs it again in a bare
`ubuntu:24.04` container with only stow added. A third job runs
`bootstrap.sh` for real, twice, for the server and workstation profiles:
on an Ubuntu runner with sudo, and as root in a bare container. A Fedora
job does the same with dnf, as root in a bare `fedora:latest` container,
and runs the suite there as an unprivileged user with only stow added.
