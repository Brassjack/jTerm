#!/usr/bin/env bash
#
# jTerm uninstall — remove jTerm symlinks and restore the most recent backup
# taken by install.sh.
#
# Usage:
#   ./uninstall.sh [--yes] [--dry-run] [--backup <path>]
#
#   --yes            Don't prompt.
#   --dry-run        Print actions without changing anything.
#   --backup <path>  Restore a specific archive instead of the newest one.
#
set -euo pipefail

JTERM_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.jterm-backups"

ASSUME_YES=0; DRY_RUN=0; ARCHIVE=""
while (( $# )); do
  case "$1" in
    --yes|-y)  ASSUME_YES=1 ;;
    --dry-run) DRY_RUN=1 ;;
    --backup)  ARCHIVE="${2:-}"; shift ;;
    -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//' | head -n 11; exit 0 ;;
    *) echo "Unknown flag: $1" >&2; exit 2 ;;
  esac
  shift
done

if [[ -t 1 ]]; then
  C_RESET=$'\e[0m'; C_BOLD=$'\e[1m'; C_DIM=$'\e[2m'
  C_PURPLE=$'\e[38;5;141m'; C_BLUE=$'\e[38;5;111m'
  C_GREEN=$'\e[38;5;114m'; C_YELLOW=$'\e[38;5;221m'; C_RED=$'\e[38;5;203m'
else
  C_RESET=; C_BOLD=; C_DIM=; C_PURPLE=; C_BLUE=; C_GREEN=; C_YELLOW=; C_RED=
fi
step() { printf '\n%s%s  %s%s\n' "$C_BOLD" "$C_PURPLE" "$1" "$C_RESET"; }
info() { printf '   %s%s%s\n' "$C_BLUE" "$1" "$C_RESET"; }
ok()   { printf '   %s %s%s\n' "$C_GREEN" "$1" "$C_RESET"; }
warn() { printf '   %s %s%s\n' "$C_YELLOW" "$1" "$C_RESET"; }
die()  { printf '   %s %s%s\n' "$C_RED" "$1" "$C_RESET" >&2; exit 1; }
run()  { if (( DRY_RUN )); then printf '   %s[dry-run]%s %s\n' "$C_DIM" "$C_RESET" "$*"; else "$@"; fi; }

printf '%s%s  jTerm uninstall%s\n' "$C_BOLD" "$C_PURPLE" "$C_RESET"
(( DRY_RUN )) && warn "DRY RUN — no changes will be made."

# ── Pick the backup archive ────────────────────────────────────────────
step "1/3  Locate backup"
if [[ -z "$ARCHIVE" ]]; then
  ARCHIVE="$(ls -t "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null | head -1 || true)"
fi
if [[ -z "$ARCHIVE" || ! -f "$ARCHIVE" ]]; then
  warn "No backup archive found in $BACKUP_DIR."
  warn "Will only remove jTerm symlinks (no config to restore)."
else
  ok "Using $ARCHIVE"
  info "Contents:"
  tar -tzf "$ARCHIVE" | sed 's/^/     /'
fi

if (( ! ASSUME_YES )) && (( ! DRY_RUN )); then
  read -rp "$(printf '\n   %sRemove jTerm and restore this backup?%s [y/N] ' "$C_BOLD" "$C_RESET")" r
  [[ "$r" == [yY] ]] || die "Aborted."
fi

# ── Remove jTerm symlinks ──────────────────────────────────────────────
step "2/3  Removing jTerm symlinks"
for l in "$HOME/.zshrc" "$HOME/.zshenv" \
         "$HOME/.config/fastfetch/config.jsonc" \
         "$HOME/.local/bin/jterm-pubip" "$HOME/.local/bin/jterm-theme" \
         "$HOME/.local/bin/jterm-context"; do
  if [[ -L "$l" ]]; then
    run rm -f "$l"; ok "unlinked $l"
  elif [[ -e "$l" ]]; then
    warn "skipping $l (not a jTerm symlink)"
  fi
done
# Generated (not symlinked) artifacts — remove by name.
GEN_STARSHIP="$HOME/.config/starship.toml"
[[ -f "$GEN_STARSHIP" ]] && { run rm -f "$GEN_STARSHIP"; ok "removed generated starship.toml"; }
THEME_DIR="$HOME/.config/jterm"
[[ -d "$THEME_DIR" ]] && { run rm -rf "$THEME_DIR"; ok "removed ~/.config/jterm (active theme)"; }
ITERM_DP="$HOME/Library/Application Support/iTerm2/DynamicProfiles/jTerm.json"
[[ -f "$ITERM_DP" ]] && { run rm -f "$ITERM_DP"; ok "removed iTerm2 jTerm profile"; }

# ── Restore backup ─────────────────────────────────────────────────────
step "3/3  Restore previous config"
if [[ -n "$ARCHIVE" && -f "$ARCHIVE" ]]; then
  run tar -xzf "$ARCHIVE" -C "$HOME"
  ok "Restored from $ARCHIVE"
else
  info "Nothing to restore."
fi

printf '\n%s%s  Done.%s ' "$C_BOLD" "$C_GREEN" "$C_RESET"
(( DRY_RUN )) && printf '%s(dry run — nothing changed)%s' "$C_YELLOW" "$C_RESET"
printf '\n   %sOpen a new shell to load your restored config.%s\n' "$C_DIM" "$C_RESET"
