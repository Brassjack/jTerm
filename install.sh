#!/usr/bin/env bash
#
# jTerm — terminal bootstrap.
# Destructive-but-safe: backs up your current zsh/OMZ/P10k setup before
# replacing it. macOS / Apple Silicon / zsh only.
#
# Usage:
#   ./install.sh [--yes] [--no-backup] [--dry-run]
#
#   --yes         Don't prompt for confirmation.
#   --no-backup   Skip the backup step (discouraged).
#   --dry-run     Print every action without changing anything.
#
set -euo pipefail

# ── Resolve repo location (so symlinks point back here) ────────────────
JTERM_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Flags ──────────────────────────────────────────────────────────────
ASSUME_YES=0
DO_BACKUP=1
DRY_RUN=0
THEME=""              # empty => prompt (or default 'solarized' under --yes)
for arg in "$@"; do
  case "$arg" in
    --yes|-y)        ASSUME_YES=1 ;;
    --no-backup)     DO_BACKUP=0 ;;
    --dry-run)       DRY_RUN=1 ;;
    --theme=*)       THEME="${arg#*=}" ;;
    -h|--help)       grep '^#' "$0" | sed 's/^# \{0,1\}//' | head -n 12; exit 0 ;;
    *) echo "Unknown flag: $arg" >&2; exit 2 ;;
  esac
done

# ── Pretty logging (purple/pink/blue, per the spec palette) ────────────
if [[ -t 1 ]]; then
  C_RESET=$'\e[0m'; C_BOLD=$'\e[1m'; C_DIM=$'\e[2m'
  C_PURPLE=$'\e[38;5;141m'; C_PINK=$'\e[38;5;212m'; C_BLUE=$'\e[38;5;111m'
  C_GREEN=$'\e[38;5;114m'; C_YELLOW=$'\e[38;5;221m'; C_RED=$'\e[38;5;203m'
else
  C_RESET=; C_BOLD=; C_DIM=; C_PURPLE=; C_PINK=; C_BLUE=; C_GREEN=; C_YELLOW=; C_RED=
fi

step()  { printf '\n%s%s  %s%s\n' "$C_BOLD" "$C_PURPLE" "$1" "$C_RESET"; }
info()  { printf '   %s%s%s\n' "$C_BLUE" "$1" "$C_RESET"; }
ok()    { printf '   %s %s%s\n' "$C_GREEN" "$1" "$C_RESET"; }
warn()  { printf '   %s %s%s\n' "$C_YELLOW" "$1" "$C_RESET"; }
die()   { printf '   %s %s%s\n' "$C_RED" "$1" "$C_RESET" >&2; exit 1; }

# run CMD...  — execute, or just print in dry-run mode.
run() {
  if (( DRY_RUN )); then
    printf '   %s[dry-run]%s %s\n' "$C_DIM" "$C_RESET" "$*"
  else
    "$@"
  fi
}

# ── Banner ─────────────────────────────────────────────────────────────
printf '%s\n' "$C_PINK$C_BOLD"
cat <<'BANNER'
       _ _____
      (_)_   _|__ _ __ _ __ ___
      | | | |/ _ \ '__| '_ ` _ \
      | | | |  __/ |  | | | | | |
     _/ | |_|\___|_|  |_| |_| |_|
    |__/        terminal bootstrap
BANNER
printf '%s' "$C_RESET"
(( DRY_RUN )) && warn "DRY RUN — no changes will be made."

# ── 1. Preflight ───────────────────────────────────────────────────────
step "1/8  Preflight checks"
[[ "$(uname -s)" == "Darwin" ]] || die "jTerm is macOS-only (found $(uname -s))."
[[ "$(uname -m)" == "arm64" ]]  || warn "Not arm64 — built for Apple Silicon, continuing anyway."
ok "macOS $(sw_vers -productVersion) on $(uname -m)"

if ! command -v brew >/dev/null 2>&1; then
  warn "Homebrew not found."
  if (( ASSUME_YES )) || { read -rp "   Install Homebrew now? [y/N] " r && [[ "$r" == [yY] ]]; }; then
    run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  else
    die "Homebrew is required."
  fi
fi
BREW_PREFIX="$(brew --prefix 2>/dev/null || echo /opt/homebrew)"
ok "Homebrew at $BREW_PREFIX"

# ── 2. Announce & confirm ──────────────────────────────────────────────
step "2/8  What will be replaced"
REMOVE_TARGETS=(
  "$HOME/.oh-my-zsh"
  "$HOME/.p10k.zsh"
  "$HOME/.zshrc"
  "$HOME/.zprofile"
  "$HOME/.zshenv"
)
info "These will be backed up, then removed/replaced:"
for t in "${REMOVE_TARGETS[@]}"; do
  [[ -e "$t" || -L "$t" ]] && printf '     %s• %s%s\n' "$C_DIM" "$t" "$C_RESET"
done
printf '     %s• Powerlevel10k instant-prompt caches in ~/.cache%s\n' "$C_DIM" "$C_RESET"

if (( ! ASSUME_YES )) && (( ! DRY_RUN )); then
  read -rp "$(printf '\n   %sProceed?%s [y/N] ' "$C_BOLD" "$C_RESET")" reply
  [[ "$reply" == [yY] ]] || die "Aborted by user."
fi

# ── 3. Backup ──────────────────────────────────────────────────────────
step "3/8  Backup"
if (( DO_BACKUP )); then
  BACKUP_DIR="$HOME/.jterm-backups"
  STAMP="$(date +%Y%m%d-%H%M%S)"
  ARCHIVE="$BACKUP_DIR/backup-$STAMP.tar.gz"
  run mkdir -p "$BACKUP_DIR"

  # Collect existing targets (relative to $HOME) for the tarball.
  # Skip anything that's already a jTerm symlink — re-running must not back up
  # our own links (that would shadow the genuine original on restore).
  existing=()
  for t in "${REMOVE_TARGETS[@]}"; do
    if [[ -L "$t" && "$(readlink "$t")" == "$JTERM_HOME"* ]]; then
      continue
    fi
    [[ -e "$t" || -L "$t" ]] && existing+=("${t#"$HOME"/}")
  done

  if (( ${#existing[@]} )); then
    run tar -czf "$ARCHIVE" -C "$HOME" "${existing[@]}"
    if (( ! DRY_RUN )); then
      [[ -s "$ARCHIVE" ]] || die "Backup archive empty/missing — refusing to continue."
      # Rollback note alongside the archive.
      cat > "$BACKUP_DIR/RESTORE-$STAMP.md" <<EOF
# Restore from jTerm backup $STAMP

This archive holds your shell config as it was before jTerm ran on $(date).

\`\`\`sh
# Inspect
tar -tzf "$ARCHIVE"

# Restore everything in place
tar -xzf "$ARCHIVE" -C "\$HOME"

# Or just run:
"$JTERM_HOME/uninstall.sh"
\`\`\`
EOF
    fi
    ok "Backed up to $ARCHIVE"
  else
    info "Nothing to back up (clean machine)."
  fi
else
  warn "Skipping backup (--no-backup)."
fi

# ── 4. Purge old setup ─────────────────────────────────────────────────
step "4/8  Removing old config"
run rm -rf "$HOME/.oh-my-zsh"
run rm -f  "$HOME/.p10k.zsh"
run rm -f  "$HOME/.zshrc" "$HOME/.zprofile" "$HOME/.zshenv"
run rm -f "$HOME"/.cache/p10k-instant-prompt-*.zsh 2>/dev/null || true
# Drop the Homebrew P10k theme if present (config now uses Starship).
if brew list powerlevel10k >/dev/null 2>&1; then
  run brew uninstall powerlevel10k
fi
ok "Old Oh My Zsh / Powerlevel10k config removed"

# ── 5. Install tools ───────────────────────────────────────────────────
step "5/8  Installing tools (brew bundle)"
run brew bundle --file="$JTERM_HOME/Brewfile"
ok "Brewfile applied"

# ── 6. Link config into place ──────────────────────────────────────────
step "6/8  Linking jTerm config"
link() {  # link SRC DEST  — symlink, creating parent dirs.
  local src="$1" dest="$2"
  run mkdir -p "$(dirname "$dest")"
  run ln -sfn "$src" "$dest"
  ok "$dest -> $src"
}
link "$JTERM_HOME/config/zsh/zshrc"          "$HOME/.zshrc"
link "$JTERM_HOME/config/zsh/zshenv"         "$HOME/.zshenv"
link "$JTERM_HOME/config/fastfetch.jsonc"    "$HOME/.config/fastfetch/config.jsonc"
link "$JTERM_HOME/config/bin/jterm-pubip"    "$HOME/.local/bin/jterm-pubip"
link "$JTERM_HOME/config/bin/jterm-theme"    "$HOME/.local/bin/jterm-theme"
link "$JTERM_HOME/config/bin/jterm-context"  "$HOME/.local/bin/jterm-context"
# Note: ~/.config/starship.toml is *generated* by jterm-theme (step 7), not
# symlinked, because the active palette is injected per chosen theme.

# ── 7. Colour theme + iTerm2 profile ──────────────────────────────────
# jterm-theme generates ~/.config/starship.toml, the iTerm2 Dynamic Profile
# (Nerd Font + theme colours), and the active theme.env the zsh config reads.
# All themes use a true black background.
step "7/8  Theme & iTerm2 profile"
THEMES_AVAIL="$(cd "$JTERM_HOME/config/themes" && ls *.theme 2>/dev/null | sed 's/\.theme$//' | tr '\n' ' ')"

# Resolve which theme to apply.
if [[ -z "$THEME" ]]; then
  if (( ASSUME_YES )) || (( DRY_RUN )); then
    THEME="solarized"
  else
    printf '   %sChoose a colour theme (all on black):%s\n' "$C_BOLD" "$C_RESET"
    printf '     1) solarized   2) tokyonight   3) gruvbox   4) catppuccin\n'
    read -rp "   [1-4, default 1] " tnum
    case "$tnum" in
      2) THEME="tokyonight" ;; 3) THEME="gruvbox" ;; 4) THEME="catppuccin" ;;
      *) THEME="solarized" ;;
    esac
  fi
fi
# Validate.
if [[ ! -r "$JTERM_HOME/config/themes/$THEME.theme" ]]; then
  warn "Unknown theme '$THEME' — falling back to solarized. (available: $THEMES_AVAIL)"
  THEME="solarized"
fi

run "$JTERM_HOME/config/bin/jterm-theme" "$THEME"
ok "Applied theme: $THEME"
if pgrep -xq iTerm2 2>/dev/null && (( ! DRY_RUN )); then
  warn "iTerm2 is running — fully quit it (⌘Q) and reopen so the profile/default applies."
fi
info "Switch themes any time with:  jterm-theme <name>   (or --list)"
info "If icons look off, the font is listed as ‘JetBrainsMono NFM’ (not plain"
info "  ‘JetBrains Mono’). Full guide: $JTERM_HOME/config/iterm/jterm-profile.md"

# ── 8. Verify ──────────────────────────────────────────────────────────
step "8/8  Verifying"
missing=0
for bin in starship fastfetch eza bat zoxide fzf; do
  if command -v "$bin" >/dev/null 2>&1; then ok "$bin"; else warn "$bin not found"; missing=1; fi
done

printf '\n%s%s  jTerm installed.%s ' "$C_BOLD" "$C_GREEN" "$C_RESET"
(( missing )) && printf '%s(some tools missing — re-run brew bundle)%s' "$C_YELLOW" "$C_RESET"
printf '\n'
if (( DRY_RUN )); then
  warn "Dry run complete — nothing was changed."
else
  info "Open a new tab, or run:  exec zsh"
fi
