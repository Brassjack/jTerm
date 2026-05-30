# 30-plugins — standalone zsh plugins (no framework) + tool init.
# All installed via Brewfile; each block degrades silently if absent.

_brew_share="$(brew --prefix 2>/dev/null)/share"

# Autosuggestions (fish-style; accept with → or End).
if [[ -r "$_brew_share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$_brew_share/zsh-autosuggestions/zsh-autosuggestions.zsh"
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=${JT_MUTED:-#586e75}"   # muted
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
fi

# History-substring-search (bind keys in 60-keybinds).
if [[ -r "$_brew_share/zsh-history-substring-search/zsh-history-substring-search.zsh" ]]; then
  source "$_brew_share/zsh-history-substring-search/zsh-history-substring-search.zsh"
  HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND="bg=${JT_BLUE:-#268bd2},fg=${JT_BG:-#000000},bold"
fi

# fzf key-bindings + completion.
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh) 2>/dev/null || true
fi

# zoxide — smarter cd. Provides `z` and `zi`.
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# Syntax highlighting MUST be sourced last to wrap the ZLE widgets.
if [[ -r "$_brew_share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$_brew_share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  typeset -A ZSH_HIGHLIGHT_STYLES
  ZSH_HIGHLIGHT_STYLES[command]="fg=${JT_GREEN:-#859900}"
  ZSH_HIGHLIGHT_STYLES[builtin]="fg=${JT_BLUE:-#268bd2}"
  ZSH_HIGHLIGHT_STYLES[alias]="fg=${JT_CYAN:-#2aa198}"
  ZSH_HIGHLIGHT_STYLES[path]="fg=${JT_FG:-#839496},underline"
  ZSH_HIGHLIGHT_STYLES[unknown-token]="fg=${JT_RED:-#dc322f},bold"
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]="fg=${JT_YELLOW:-#b58900}"
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]="fg=${JT_YELLOW:-#b58900}"
fi

unset _brew_share
