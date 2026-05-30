# jTerm

A loud, information-dense, good-looking **zsh** environment for people who live
on the CLI. One command bootstraps the whole thing: a verbose machine dashboard
on every new shell, a Nerd-Font Starship prompt that always shows **directory,
git, timestamp, and host/user** (plus kubectl context and gcloud project when
present), and a curated set of modern CLI tools — in your choice of **four
colour themes** (all on a true black background).

> macOS · Apple Silicon · zsh · tuned for heavy Claude Code CLI use.

```
 ┌─ banner ──────────────────────────────────────────────┐
 │  jTerm  (figlet, Solarized gradient)                   │
 ├─ fastfetch ───────────────────────────────────────────┤
 │   jack @ Jacks-MacBook-Air                            │
 │   macOS · Kernel · Uptime · Shell · Term · CPU · RAM  │
 │   Disk · Battery · Local IP · Public IP+ISP · Date    │
 ├─ context ─────────────────────────────────────────────┤
 │  ~/Code/jTerm   main !2 ?1   last commit 2h ago   12 files │
 │  Claude 2.x · N projects · cr to resume               │
 │   tip: bcat <file> for syntax-highlighted output      │
 └───────────────────────────────────────────────────────┘
 ╭─ jack@Air   ~/Code/jTerm  on  main !2 ?1   v20.11  ☸ prod (payments)  ☁ my-proj   10:42:31
 ╰─❯
```

## Install

```sh
git clone <this-repo> ~/Code/jTerm     # or copy the folder there
cd ~/Code/jTerm
./install.sh                           # add --dry-run to preview first
```

Then enable the Nerd Font in iTerm2 (icons need it). `install.sh` auto-installs a
**jTerm** dynamic profile with the font preset — just pick it:
**iTerm2 menu ▸ Profiles ▸ jTerm** (or set it as Default).

> Configuring your own profile instead? Choose the font **`JetBrainsMono NFM`** —
> **not** plain "JetBrains Mono" (that one has no icons). Full guide:
> [`config/iterm/jterm-profile.md`](config/iterm/jterm-profile.md).

Open a new tab or `exec zsh`.

### Flags

| Flag | Effect |
|---|---|
| `--dry-run` | Print every action, change nothing. Recommended first run. |
| `--yes` / `-y` | Don't prompt for confirmation (uses the default theme, `solarized`). |
| `--theme=NAME` | Pick a theme up front: `solarized`, `tokyonight`, `gruvbox`, `catppuccin`. |
| `--no-backup` | Skip the backup step (discouraged). |

### Colour themes

The installer asks which theme you want; all four use a **true black** (`#000000`)
background. Switch any time afterwards:

```sh
jterm-theme tokyonight     # solarized | tokyonight | gruvbox | catppuccin
jterm-theme --list         # show available
jterm-theme                # show current
```

`jterm-theme` regenerates `~/.config/starship.toml`, the iTerm2 profile colours,
and the active palette the zsh config reads. Re-open shells / restart iTerm2 to
see it. Add your own theme by dropping a `config/themes/<name>.theme` file
(copy an existing one — it's just a list of hex values).

## What it does (and what it removes)

`install.sh` is **destructive but safe**. It first tars your existing config to
`~/.jterm-backups/backup-<timestamp>.tar.gz` (with a `RESTORE-*.md` note), then
removes and replaces:

- `~/.oh-my-zsh/` · `~/.p10k.zsh` · the Powerlevel10k Homebrew theme
- `~/.zshrc` · `~/.zprofile` · `~/.zshenv`
- Powerlevel10k instant-prompt caches

Nothing is deleted until the backup archive is confirmed written.

It then installs tools via [`Brewfile`](Brewfile) and symlinks jTerm's config
into place (the repo stays the single source of truth):

| Symlink | → target in repo |
|---|---|
| `~/.zshrc` | `config/zsh/zshrc` |
| `~/.zshenv` | `config/zsh/zshenv` |
| `~/.config/fastfetch/config.jsonc` | `config/fastfetch.jsonc` |
| `~/.local/bin/jterm-pubip` | `config/bin/jterm-pubip` |
| `~/.local/bin/jterm-theme` | `config/bin/jterm-theme` |
| `~/.local/bin/jterm-context` | `config/bin/jterm-context` |

Plus two **generated** files (built from the theme you pick, not symlinks):
`~/.config/starship.toml` and the iTerm2 profile, both produced by `jterm-theme`.
The active theme is symlinked at `~/.config/jterm/theme.env`.

## What you get

**Prompt (Starship)** — two lines; always-on `user@host`, directory, git
status, and timestamp. Context-aware segments appear only when relevant:
language toolchains (node, python, rust, go, java, ruby, php, deno, bun, zig,
lua), **kubectl context**, **gcloud project**, **AWS** profile/region,
**docker context**, **terraform/helm**, **direnv** state, git change-metrics,
command duration, background **jobs**, last **exit code**, and a low-**battery**
warning.

**Dashboard (fastfetch + greeting)** — on every shell: banner, full machine
readout (OS, kernel, uptime, CPU, RAM, disk, battery, local + public IP & ISP,
date), a directory/git context strip, a simple Claude status line, and a
rotating tip.

**Tools** — `starship`, `eza`, `bat`, `fd`, `ripgrep`, `fzf`, `zoxide`, `dust`,
`duf`, `procs`, `btop`, `fastfetch`, `gh`, `git-delta`, plus zsh
autosuggestions / syntax-highlighting / history-substring-search.

**No builtin overrides** — `ls` and `cat` stay exactly as they are. The better
tools get *new* opt-in names instead:

| Type this | …to get |
|---|---|
| `ll` `la` `lt` `lg` | `eza` listings with icons + git |
| `bcat` `bless` | `bat` (highlighted cat / pager) |
| `dsk` `dfree` `pps` `mon` | `dust` `duf` `procs` `btop` |
| `z <dir>` | `zoxide` jump |
| `c` `cr` | `claude` / `claude --resume` |
| `dash` `sysinfo` | reprint the full dashboard |
| `ctx` `ctxa` | current CLI contexts (`jterm-context`; `ctxa` = `--all`) |
| `glog` | pretty git graph |

## CLI context (`jterm-context`)

`ctx` (alias for `jterm-context`) answers *"what am I pointed at right now?"* in
one themed, at-a-glance readout. Each block is shown **only if** the relevant
tool/config is present, so it's safe to run anywhere:

- **host** — user@host, shell + version, `$TERM`, `$EDITOR`, active jTerm theme
- **git** — repo, branch, origin, and `user.name <email>` (flags a local override)
- **gcloud** — active configuration, account, **project**, region/zone
- **aws** — profile + region
- **kubernetes** — **current context**, namespace, cluster server, user
- **docker** — current context + endpoint
- **terraform** — workspace + version (only when `*.tf` is in the directory)

Default output is **all-local and fast** (it reads config only). Add `-a` /
`--all` (or the `ctxa` alias) to also include the slower network identity
lookups (`gh`/`aws sts`/cluster reachability) and language toolchain versions
(node, python+venv, ruby, go, rust, java). Pass a single section name to filter,
e.g. `jterm-context k8s` or `jterm-context gcloud`.

## Layout

```
jTerm/
├── SPEC.md            # design + decisions
├── install.sh         # bootstrap (backup → purge → install → link)
├── uninstall.sh       # restore latest backup, remove jTerm symlinks
├── Brewfile           # all tools + Nerd Fonts
└── config/
    ├── zsh/                 # zshrc, zshenv, 00–90 modules
    ├── starship.toml.tmpl   # prompt template (palette injected per theme)
    ├── fastfetch.jsonc      # the dashboard
    ├── tips.txt             # startup tips (one per line — add your own)
    ├── themes/              # *.theme palettes (solarized, tokyonight, …)
    ├── bin/jterm-theme      # apply/switch a colour theme
    ├── bin/jterm-gen-iterm.py  # theme -> iTerm2 profile generator
    ├── bin/jterm-context    # show current CLI contexts/configs
    ├── bin/jterm-pubip      # public IP + ISP lookup
    └── iterm/               # iTerm2 font/profile guide
```

> `~/.config/starship.toml` and the iTerm2 profile are **generated** by
> `jterm-theme` from the chosen `themes/*.theme` file; everything else under
> `config/` is symlinked live.

## Theme internals

A theme is a single `config/themes/<name>.theme` file — quoted `KEY="#hex"`
values (ANSI 0–15, background, foreground, semantic accents, and the closest
`bat` theme name). `jterm-theme <name>`:

1. symlinks `~/.config/jterm/theme.env` → that file (the zsh config sources it
   for fzf, bat, `less`, syntax-highlighting, and the greeting colours);
2. regenerates `~/.config/starship.toml` from `starship.toml.tmpl` + a palette
   block built from the theme;
3. regenerates the iTerm2 dynamic profile colours (via `jterm-gen-iterm.py`).

## Uninstall / rollback

```sh
./uninstall.sh            # restores the most recent backup, removes symlinks
```

Or restore a specific backup manually:

```sh
tar -xzf ~/.jterm-backups/backup-<timestamp>.tar.gz -C "$HOME"
```

## Notes

- The public-IP/ISP lookup hits `ipinfo.io` on every call (no cache) so the
  value is always current. With no connection it prints `offline`.
- zsh only — bash is left entirely stock.
- Tune anything by editing files in `config/`; changes are live (symlinked) and
  git-tracked.
