# 40-aliases — opt-in aliases. NO overrides of `ls`/`cat`/`find` etc.
# The builtins stay exactly as they are; these add *new* names alongside.

# ── eza (icons + git), only if installed; new names only ───────────────
if command -v eza >/dev/null 2>&1; then
  _eza='eza --icons=auto --group-directories-first'
  alias ll="$_eza -lhg --git"
  alias la="$_eza -lahg --git"
  alias lt="$_eza --tree --level=2 --icons=auto"
  alias lg="$_eza -lahg --git --git-ignore"
  unset _eza
fi

# ── bat -> bcat (leaves real `cat` untouched) ──────────────────────────
if command -v bat >/dev/null 2>&1; then
  alias bcat='bat --paging=never'
  alias bless='bat --paging=always'
fi

# ── Other prettier tools (new names, never shadowing builtins) ─────────
command -v dust  >/dev/null 2>&1 && alias dsk='dust'
command -v duf   >/dev/null 2>&1 && alias dfree='duf'
command -v procs >/dev/null 2>&1 && alias pps='procs'
command -v btop  >/dev/null 2>&1 && alias mon='btop'

# ── Navigation ─────────────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'

# ── Git (curated; no OMZ git plugin) ───────────────────────────────────
alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add -A'
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gco='git checkout'
alias gb='git branch'
alias gp='git push'
alias gpl='git pull'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline -20'
alias glog="git log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) %C(dim white)%an%C(reset) %C(auto)%d%C(reset) %s %C(dim)(%ar)%C(reset)'"
alias gwip='git add -A && git commit -m "wip" --no-verify'
alias gunwip='git reset --soft HEAD~1'

# ── Claude Code (heavy use — kept simple per spec) ─────────────────────
if command -v claude >/dev/null 2>&1; then
  alias c='claude'
  alias cr='claude --resume'
fi

# ── jTerm self ─────────────────────────────────────────────────────────
alias dash='__jterm_dashboard'      # reprint the full startup dashboard
alias sysinfo='__jterm_dashboard'
alias ctx='jterm-context'           # current CLI contexts (gcloud/k8s/aws/…)
alias ctxa='jterm-context --all'    # …plus network identity + toolchains
alias cl='clear && __jterm_dashboard'
alias reload='exec zsh'
alias zshrc='${EDITOR:-vim} "$JTERM_HOME"'
