# 00-env — environment, locale, editor, XDG, colours.

# Locale (avoid mojibake in icons / fastfetch).
export LANG="en_GB.UTF-8"
export LC_ALL="en_GB.UTF-8"

# XDG base dirs.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

# Editors.
export EDITOR="${EDITOR:-vim}"
export VISUAL="$EDITOR"
export PAGER="less"
export LESS="-FRX"            # quit-if-one-screen, raw colours, no init clear

# Colourful man pages (accents from the active theme).
export LESS_TERMCAP_md="$(jt_sgr "${JT_BLUE:-#268bd2}" bold)"   # bold -> blue
export LESS_TERMCAP_us="$(jt_sgr "${JT_CYAN:-#2aa198}")"        # underline -> cyan
export LESS_TERMCAP_so="$(jt_sgr "${JT_YELLOW:-#b58900}" bold)" # standout -> yellow
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'

# bat (used by `bcat` and as a colourising pager) — theme picks the closest.
export BAT_THEME="${JT_BAT_THEME:-Solarized (dark)}"

# fzf default colours — from the active theme.
export FZF_DEFAULT_OPTS="
  --height=40% --layout=reverse --border=rounded --info=inline
  --color=bg+:${JT_SELECTION:-#073642},bg:-1,spinner:${JT_CYAN:-#2aa198},hl:${JT_BLUE:-#268bd2}
  --color=fg:${JT_FG:-#839496},header:${JT_VIOLET:-#6c71c4},info:${JT_MUTED:-#586e75},pointer:${JT_MAGENTA:-#d33682}
  --color=marker:${JT_GREEN:-#859900},fg+:${JT_C15:-#fdf6e3},prompt:${JT_BLUE:-#268bd2},hl+:${JT_ORANGE:-#cb4b16}
  --color=border:${JT_MUTED:-#586e75}"
# Use fd for fzf when available (respects .gitignore, faster).
if command -v fd >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi

# Homebrew niceties.
export HOMEBREW_NO_ENV_HINTS=1

# jTerm helper scripts live on PATH (jterm-pubip, etc.).
[[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"
