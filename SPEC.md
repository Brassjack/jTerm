# jTerm — Terminal Bootstrap Spec & Proposal

> A loud, information-dense, good-looking zsh environment for someone who lives
> on the CLI (work + home projects) and leans hard on the Claude Code CLI.
> Built for macOS on Apple Silicon, driven by a single destructive-but-safe
> bootstrap script.

- **Author / target user:** jack (`jackuom11@gmail.com`)
- **Machine:** Jacks-MacBook-Air — macOS 26.3.1 (Tahoe), Apple Silicon (arm64)
- **Shell:** zsh 5.9
- **Terminal:** iTerm2
- **Date:** 2026-05-30
- **Status:** Proposal — awaiting sign-off before implementation

---

## 1. Goals

1. **One command to bootstrap.** `./install.sh` takes a fresh-ish Mac (or my
   current messy one) to the full setup, end to end.
2. **Verbose & information-rich.** Every new shell greets me with a full
   dashboard of laptop state. I want to *see* my machine.
3. **Always-visible essentials.** The prompt must always show, at minimum:
   - Current directory
   - Git information for the working directory
   - Timestamps
   - Current PC (hostname) and user
4. **Visually appealing.** Icons (Nerd Font), lots of colour, startup banner,
   personality. It should feel like *my* terminal.
5. **Clean slate.** Aggressively remove the old config (Oh My Zsh, Powerlevel10k)
   so no leftover settings fight the new setup — but back everything up first so
   "destructive" never means "unrecoverable".
6. **Claude Code first-class.** The setup is tuned for heavy `claude` CLI usage
   (aliases, prompt hints, context helpers).

### Non-goals
- Cross-platform support (this is macOS / Apple Silicon only).
- Supporting bash as a daily driver (zsh only; bash kept working but unstyled).
- Being minimal or fast-to-the-millisecond. Verbosity wins over a few ms of
  startup cost (explicit user choice: full dashboard on **every** new shell).

---

## 2. Design decisions (resolved)

| Decision | Choice | Rationale |
|---|---|---|
| Prompt engine | **Starship** | Single TOML config, fast, easy to theme, version-controllable. Replaces P10k entirely. |
| Terminal | **iTerm2** | Font + profile guidance targets iTerm2 specifically. |
| Dashboard cadence | **Full, every new shell** | User lives in the CLI and wants maximum visibility per tab. |
| Framework | **None (no Oh My Zsh)** | OMZ replaced by a small, explicit, hand-curated modular zsh config + a few standalone plugins. Faster and fully transparent. |
| System info tool | **fastfetch** | Actively maintained neofetch successor, fast, highly configurable, great on Apple Silicon. |
| Font | **Nerd Font (JetBrainsMono / FiraCode)** | Required for icons in prompt + fastfetch + eza. |

---

## 3. What gets removed (the destructive part)

Everything below is **backed up to a timestamped tarball first**, then removed:

- `~/.oh-my-zsh/` (entire Oh My Zsh install)
- `~/.p10k.zsh` (the 1,705-line Powerlevel10k config)
- Powerlevel10k Homebrew formula / theme source line
- `~/.zshrc`, `~/.zprofile`, `~/.zshenv` (old versions)
- P10k instant-prompt caches in `~/.cache/`

**Backup location:** `~/.jterm-backups/backup-YYYYMMDD-HHMMSS.tar.gz`
plus a `RESTORE.md` note generated alongside it explaining how to roll back.

Nothing is deleted until the backup tarball is confirmed written.

---

## 4. Architecture

```
jTerm/
├── SPEC.md                  # this document
├── install.sh               # the one-command bootstrap (idempotent, destructive-with-backup)
├── Brewfile                 # all CLI tools + fonts, installed via `brew bundle`
├── uninstall.sh             # restore most-recent backup, remove jTerm config
├── README.md                # quickstart + screenshots
└── config/
    ├── zsh/
    │   ├── zshrc            # thin entrypoint that sources the modules below
    │   ├── 00-env.zsh       # PATH, exports, XDG, editor, locale
    │   ├── 10-history.zsh   # big shared history, sane options
    │   ├── 20-completion.zsh# compinit + fzf-tab styling
    │   ├── 30-plugins.zsh   # autosuggestions, syntax-highlighting, zoxide, fzf
    │   ├── 40-aliases.zsh   # eza/bat/git/claude aliases
    │   ├── 50-functions.zsh # helper functions (mkcd, extract, dashboard, etc.)
    │   ├── 60-keybinds.zsh  # history-substring search, edit-command-line
    │   └── 90-greeting.zsh  # the startup dashboard + banner
    ├── starship.toml        # the prompt definition
    ├── fastfetch.jsonc      # the system-info dashboard layout
    └── iterm/
        └── jterm-profile.md # iTerm2 font/profile setup instructions
```

Config is symlinked into place (`~/.zshrc` → `jTerm/config/zsh/zshrc`, etc.) so
the repo stays the single source of truth and edits are git-tracked.

---

## 5. The startup experience (every new shell)

When a new interactive shell opens, this is the sequence:

### 5.1 Banner
A coloured ASCII/figlet-style **`jTerm`** wordmark in a **Solarized Dark**
gradient (violet → blue → cyan → green; plain ANSI gradient as fallback). One
short rotating "message of the day" / tip line underneath — a Claude Code tip, a
zsh trick, or a "better tool" nudge (see §8). The Solarized Dark palette carries
through the prompt, dashboard accents, and the iTerm2 profile colours too.

### 5.2 System dashboard (fastfetch)
A custom `fastfetch.jsonc` rendering an Apple logo and a verbose machine readout:

```
                    ┌──────────────────────────────────────────────┐
     .:'            │   jack @ Jacks-MacBook-Air                    │
 __ :'__            │  󰀵 macOS 26.3.1 Tahoe (arm64)                │
.'`__`-'__``.       │  Kernel    Darwin 25.3.0                     │
:__________.-'      │  Uptime    3 days, 4 hours                    │
:_________:         │  Shell     zsh 5.9                            │
 :_________`-;      │  Terminal  iTerm2                             │
  `.__.-.__.'       │  CPU       Apple M-series (8 cores)           │
                    │  Memory    9.8 GiB / 16 GiB                   │
                    │  Disk      210 GiB / 460 GiB (48%)            │
                    │  Battery   87% 󰂀  (not charging)             │
                    │  Local IP  192.168.x.x (en0)                  │
                    │  Public IP 81.x.x.x  ·  Hyperoptic (AS…)      │
                    │  Date      Sat 30 May 2026, 10:42:31 BST      │
                    └──────────────────────────────────────────────┘
```

Fields shown (all verbose, by request):
- **User @ Host** (the "current PC and user" requirement, front and centre)
- OS name + version + codename + architecture
- Kernel
- Uptime
- Shell + version
- Terminal app
- CPU model + core count
- Memory used / total
- Disk used / total + %
- Battery % + charging state (icon changes with level)
- Local IP + active interface
- Public IP + network provider / ISP (and ASN where available) — included by
  request; looked up on every call so it's always current
- Full date + time + timezone

### 5.3 Context strip (jTerm custom)
A one-line strip *below* fastfetch with live, directory-aware context that
fastfetch doesn't cover — this is where the **current directory + git** get
their loud moment on startup:

```
  ~/Code/jTerm     main ↑1 !2 ?3     last commit 2h ago by jack     20 files
```

- Current working directory (abbreviated home as `~`)
- Git: branch, ahead/behind, staged/modified/untracked counts, last-commit age
  + author, stash count, dirty/clean icon — or "not a git repo" gracefully
- File/dir count in the directory

### 5.4 Claude Code status
A small line noting Claude-relevant context, e.g.:
```
   Claude Code v… ready · 3 sessions in ~/.claude/projects · /resume to continue
```
(Best-effort; degrades silently if the CLI/paths aren't found.)

---

## 6. The prompt (Starship, per command)

Two-line prompt so the info never gets cramped. Always-on segments satisfy the
four hard requirements (**dir, git, timestamp, host/user**):

```
╭─ jack@Air  ~/Code/jTerm  on  main !2 ?1  v20.11  3.12.2  10:42:31
╰─❯
```

| Segment | Shows | Notes |
|---|---|---|
| user@host |  `jack@Air` | **Always shown** (not just over SSH) to meet the "current PC + user" requirement. Colour-coded; turns red for root. |
| directory |  `~/Code/jTerm` | Truncated intelligently, repo-root highlighted. |
| git branch + status |  `main !2 ?1` | Branch, modified/untracked/staged/ahead-behind/conflict/stash icons. |
| language versions | `v20.11`, `3.12.2` | node/python/etc. shown only when relevant files present. |
| kubectl context | `☸ prod (payments)` | Shown whenever a kube context is set (context + namespace). |
| gcloud project | `☁ my-proj` | Shown when an active gcloud project exists. |
| timestamp |  `10:42:31` | **Always shown** on the right or end of line one. |
| cmd duration | `took 4s` | Appears when a command runs longer than a threshold. |
| exit status | red `✘ 1` | Shown on failure. |
| second line | `❯` | Clean input line; turns red on last-command failure. |

Right-aligned extras (battery icon when low, background jobs, etc.) optional.

---

## 7. Tooling installed (Brewfile)

**Prompt / shell UX**
- `starship` — prompt
- `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-history-substring-search` — interactivity
- `fzf` — fuzzy finder (+ `fzf-tab` for completion menus)
- `zoxide` — smarter `cd`

**Pretty replacements for core tools**
- `eza` — `ls` (icons, git-aware) → aliased to `ls`/`ll`/`la`/`lt`
- `bat` — `cat` with syntax highlighting → aliased to `cat`
- `fd` — friendlier `find`
- `ripgrep` (already present) — fast grep
- `dust` / `duf` — disk usage, prettier `du`/`df`
- `procs`, `btop` — process viewer / system monitor

**Info / character**
- `fastfetch` — the dashboard
- `lolcat`, `figlet` — banner colour + ASCII wordmark
- `jq` (already present), `gh` — JSON + GitHub CLI

**Fonts (via `homebrew/cask-fonts`)**
- `font-jetbrains-mono-nerd-font` (primary)
- `font-fira-code-nerd-font` (fallback)

> The Brewfile is the single source for installs; `install.sh` runs
> `brew bundle` against it so the tool list is declarative and re-runnable.

---

## 8. Aliases & functions (highlights)

**Claude Code (heavy-use, so first-class):**
- `c` → `claude`
- `cr` → `claude --resume` (or `/resume` helper)
- `cc` → `claude` in current dir with a fresh session
- `claude-projects` → jump (via `zoxide`/`fzf`) into a project under `~/.claude/projects`
- prompt/dashboard surfaces recent Claude sessions

**Git (no OMZ git plugin, so curated):**
- `gs` `ga` `gc` `gp` `gl` `gd` `gco` `gb` — the everyday set
- `glog` → pretty graph log
- `gwip` / `gunwip` — quick WIP stash commits

**Navigation / files (no builtin overrides — opt-in names only):**
- `ll`, `la`, `lt`, `lg` → `eza` variants with icons/git/tree. **`ls` stays the
  real `ls`.**
- `bcat` → `bat`. **`cat` stays the real `cat`.**
- `mkcd`, `extract`, `..`/`...`/`....`, `cl` (clear + redraw dashboard)
- `dash` / `sysinfo` → reprint the full dashboard on demand

**Discoverability instead of overrides:** the startup greeting shows a random
**tip** each shell (nudging the better tools, prompt features, git shortcuts,
etc.) so upgrades are surfaced without shadowing the builtins. Tips live in
`config/tips.txt` — one per line, `#` comments allowed — so the list is easy to
grow without touching code.

---

## 9. `install.sh` flow

1. **Preflight** — confirm macOS + arm64; confirm Homebrew (offer to install).
2. **Announce & confirm** — print what will be removed; require explicit `y`
   unless `--yes` passed.
3. **Backup** — tar `~/.zshrc`, `~/.zprofile`, `~/.zshenv`, `~/.p10k.zsh`,
   `~/.oh-my-zsh`, relevant caches → `~/.jterm-backups/…`; write `RESTORE.md`.
4. **Purge** — remove Oh My Zsh, P10k config/source line, instant-prompt caches.
5. **Install tools** — `brew bundle` against the Brewfile (tools + Nerd Fonts).
6. **Link config** — symlink `config/zsh/zshrc` → `~/.zshrc`, plus
   `starship.toml`, `fastfetch.jsonc` into their XDG homes (`~/.config/…`).
7. **iTerm2 note** — print exact steps to set the Nerd Font (can't fully
   automate font selection inside iTerm2; we guide it and pre-write a plist hint
   where feasible).
8. **Verify** — sanity-check that `starship`, `fastfetch`, `eza` resolve; print a
   green success banner and `exec zsh` to drop into the new shell live.

**Flags:** `--yes` (no prompts), `--no-backup` (skip backup — discouraged),
`--dry-run` (print actions, change nothing).

Re-running is safe: backup + symlink steps are idempotent.

---

## 10. Safety / rollback

- Every run backs up before touching anything.
- `uninstall.sh` restores the most recent backup tarball and removes jTerm
  symlinks, returning the machine to its prior state.
- `--dry-run` lets me preview the full destructive sequence with zero changes.

---

## 11. Resolved decisions (signed off)

1. **Banner & palette** — `jTerm` figlet wordmark with a theme-coloured
   gradient. The colour scheme is **selectable at install time** from four
   themes (Solarized Dark, Tokyo Night, Gruvbox Dark, Catppuccin Mocha), all on
   a **true black** background, and switchable later with `jterm-theme <name>`.
   Each theme lives in `config/themes/*.theme`; `jterm-theme` regenerates the
   prompt, iTerm2 profile, and the palette the zsh config reads.
   *(Evolved from the original purple/pink/blue → Solarized → selectable-themes
   at the user's request.)*
2. **Public IP + network provider** — **included** in the dashboard. A small
   per-shell network call is accepted; show public IP **and** ISP/provider
   (and ASN where available). Looked up on every call so it's always current.
3. **Nerd Font** — **JetBrainsMono Nerd Font** (primary).
4. **Claude session helpers** — **kept simple**: a couple of aliases (`c`,
   `cr`) and a small status line. **No** fzf session-picker / deep integration.
5. **`ls`/`cat` aliasing** — **no global overrides.** Original `ls`/`cat` stay
   intact. Instead the startup greeting shows rotating **hints/tips** nudging the
   better tools (`eza`, `bat`, `fd`, `dust`, …) and we add *new* opt-in names
   (`ll`, `lt`, etc.) without shadowing the builtins.
6. **Bash** — **out of scope.** zsh only; bash left entirely stock.

---

## 12. Proposed build order

1. Brewfile + `install.sh` skeleton (backup + purge + brew bundle) — get a clean,
   tool-complete base.
2. `starship.toml` — nail the four required prompt segments first.
3. zsh modules (`00`–`60`) — env, history, completion, plugins, aliases.
4. `fastfetch.jsonc` + `90-greeting.zsh` — the dashboard + banner + context strip.
5. iTerm2 font guidance + screenshots → `README.md`.
6. `uninstall.sh` + dry-run polish.

> Sign off on §11 and I'll start at step 1.
