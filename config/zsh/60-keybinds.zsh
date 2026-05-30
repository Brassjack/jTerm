# 60-keybinds — emacs-style line editing + history-substring-search.

bindkey -e   # emacs keymap (Ctrl-A/E/R etc.)

# History-substring-search: type a fragment, then ↑/↓ to walk matches.
if (( $+widgets[history-substring-search-up] )); then
  bindkey '^[[A' history-substring-search-up      # Up
  bindkey '^[[B' history-substring-search-down    # Down
  bindkey '^P'   history-substring-search-up
  bindkey '^N'   history-substring-search-down
fi

# Edit the current command line in $EDITOR with Ctrl-X Ctrl-E.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Word-wise navigation with Option+←/→ (iTerm2 sends these).
bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word

# Home/End.
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
