# 90-greeting — the startup dashboard. Runs on every interactive shell.
# Pieces: jTerm banner -> fastfetch readout -> dir/git context -> Claude
# status -> rotating tip. Reprintable any time via `dash` / `sysinfo`.

# ── Colours (truecolor, from the active theme) ─────────────────────────
typeset -gA JT
JT=(
  purple "$(jt_sgr "${JT_VIOLET:-#6c71c4}")"  pink "$(jt_sgr "${JT_MAGENTA:-#d33682}")"
  blue   "$(jt_sgr "${JT_BLUE:-#268bd2}")"    cyan "$(jt_sgr "${JT_CYAN:-#2aa198}")"
  green  "$(jt_sgr "${JT_GREEN:-#859900}")"   yellow "$(jt_sgr "${JT_YELLOW:-#b58900}")"
  red    "$(jt_sgr "${JT_RED:-#dc322f}")"     orange "$(jt_sgr "${JT_ORANGE:-#cb4b16}")"
  dim    "$(jt_sgr "${JT_MUTED:-#586e75}")"   b $'\e[1m'  r $'\e[0m'
)

# ── Banner: figlet wordmark (or fallback art) in a Solarized gradient ──
__jterm_banner() {
  local logo
  if command -v figlet >/dev/null 2>&1; then
    logo="$(figlet -f slant "jTerm" 2>/dev/null)"
  fi
  [[ -z "$logo" ]] && logo='       _ _____
      (_)_   _|__ _ __ _ __ ___
      | | | |/ _ \ '\''__| '\''_ ` _ \
      | | | |  __/ |  | | | | | |
     _/ | |_|\___|_|  |_| |_| |_|
    |__/'
  # Per-line Solarized gradient (violet -> blue -> cyan -> green).
  local -a grad=("${JT[purple]}" "${JT[blue]}" "${JT[cyan]}" "${JT[green]}" "${JT[cyan]}" "${JT[blue]}")
  local i=1 line
  while IFS= read -r line; do
    printf '%s%s%s\n' "${grad[i]:-${JT[blue]}}" "$line" "${JT[r]}"
    (( i++ ))
  done <<< "$logo"
  printf '%s            terminal bootstrap%s\n' "${JT[dim]}" "${JT[r]}"
}

# ── Machine readout via fastfetch (graceful fallback) ──────────────────
__jterm_sysinfo() {
  if command -v fastfetch >/dev/null 2>&1; then
    fastfetch
  else
    printf '%s  %s@%s%s  ·  %s  ·  %s\n' "${JT[b]}${JT[purple]}" \
      "$USER" "${HOST%%.*}" "${JT[r]}" \
      "$(uname -sm)" "$(date '+%a %d %b %Y, %H:%M:%S')"
    printf '   %s(install fastfetch for the full dashboard)%s\n' "${JT[dim]}" "${JT[r]}"
  fi
}

# ── Directory + git context strip (loud dir + git on startup) ──────────
__jterm_context() {
  local sep="${JT[dim]}    ${JT[r]}"
  local cwd="${PWD/#$HOME/~}"
  local files
  files="$(ls -A1 2>/dev/null | wc -l | tr -d ' ')"

  printf '%s %s%s%s' "${JT[blue]}" "${JT[b]}" "$cwd" "${JT[r]}"

  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    local branch ahead behind staged modified untracked stashes dirty
    branch="$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)"
    staged="$(git diff --cached --name-only 2>/dev/null | wc -l | tr -d ' ')"
    modified="$(git diff --name-only 2>/dev/null | wc -l | tr -d ' ')"
    untracked="$(git ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')"
    stashes="$(git stash list 2>/dev/null | wc -l | tr -d ' ')"
    local counts="$(git rev-list --left-right --count @{u}...HEAD 2>/dev/null)"
    behind="${counts%%	*}"; ahead="${counts##*	}"

    printf '%s%s %s%s' "$sep" "${JT[pink]}" "$branch" "${JT[r]}"
    [[ "$ahead"  == <1-> ]] && printf ' %s⇡%s%s' "${JT[green]}" "$ahead" "${JT[r]}"
    [[ "$behind" == <1-> ]] && printf ' %s⇣%s%s' "${JT[red]}" "$behind" "${JT[r]}"
    (( staged ))    && printf ' %s+%s%s'  "${JT[green]}"  "$staged" "${JT[r]}"
    (( modified ))  && printf ' %s!%s%s'  "${JT[yellow]}" "$modified" "${JT[r]}"
    (( untracked )) && printf ' %s?%s%s'  "${JT[blue]}"   "$untracked" "${JT[r]}"
    (( stashes ))   && printf ' %s*%s%s'  "${JT[purple]}" "$stashes" "${JT[r]}"
    if (( staged + modified + untracked == 0 )); then
      printf ' %s%s' "${JT[green]}" "${JT[r]}"
    fi

    local last="$(git log -1 --format='%cr by %an' 2>/dev/null)"
    [[ -n "$last" ]] && printf '%s%slast commit %s%s' "$sep" "${JT[dim]}" "$last" "${JT[r]}"
  else
    printf '%s%snot a git repo%s' "$sep" "${JT[dim]}" "${JT[r]}"
  fi

  printf '%s%s%s files%s\n' "$sep" "${JT[dim]}" "$files" "${JT[r]}"
}

# ── Claude Code status (kept simple) ───────────────────────────────────
__jterm_claude() {
  command -v claude >/dev/null 2>&1 || return 0
  local ver projects=0
  ver="$(claude --version 2>/dev/null | head -1)"
  [[ -d "$HOME/.claude/projects" ]] && \
    projects="$(find "$HOME/.claude/projects" -maxdepth 1 -mindepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')"
  printf '%s %sClaude%s %s  ·  %s%s project(s) in ~/.claude  ·  %scr%s to resume\n' \
    "${JT[purple]}" "${JT[b]}" "${JT[r]}" "${ver:-ready}" \
    "${JT[blue]}" "$projects" "${JT[cyan]}" "${JT[r]}"
}

# ── Rotating tip (read from config/tips.txt; one random line per shell) ─
__jterm_tip() {
  local tipfile="$JTERM_HOME/config/tips.txt"
  local -a tips
  # Read non-blank, non-comment lines (zsh: (@f) splits on newlines).
  [[ -r "$tipfile" ]] && tips=("${(@f)$(grep -vE '^[[:space:]]*(#|$)' "$tipfile")}")
  (( ${#tips} )) || tips=("dash reprints this whole dashboard any time")
  local tip="${tips[$(( (RANDOM % ${#tips}) + 1 ))]}"
  printf '%s %s tip%s %s%s%s\n' "${JT[yellow]}" "${JT[b]}" "${JT[r]}" "${JT[dim]}" "$tip" "${JT[r]}"
}

# ── Assemble ───────────────────────────────────────────────────────────
__jterm_dashboard() {
  print ""
  __jterm_banner
  print ""
  __jterm_sysinfo
  print ""
  __jterm_context
  __jterm_claude
  __jterm_tip
  print ""
}

# Show it on interactive startup.
[[ -o interactive ]] && __jterm_dashboard
