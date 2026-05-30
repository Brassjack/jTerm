# 50-functions — small helpers.

# mkcd — make a dir and enter it.
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# extract — unpack most archive types.
extract() {
  local f="$1"
  [[ -f "$f" ]] || { echo "extract: '$f' is not a file" >&2; return 1; }
  case "$f" in
    *.tar.bz2|*.tbz2) tar xjf "$f" ;;
    *.tar.gz|*.tgz)   tar xzf "$f" ;;
    *.tar.xz)         tar xJf "$f" ;;
    *.tar)            tar xf  "$f" ;;
    *.bz2)            bunzip2 "$f" ;;
    *.gz)             gunzip  "$f" ;;
    *.zip)            unzip   "$f" ;;
    *.rar)            unrar x "$f" ;;
    *.7z)             7z x    "$f" ;;
    *) echo "extract: don't know how to handle '$f'" >&2; return 1 ;;
  esac
}

# up N — go up N directories (default 1).
up() {
  local n="${1:-1}" p=""
  for _ in $(seq "$n"); do p="../$p"; done
  cd "$p" || return
}

# ports — what's listening (handy on a dev machine).
ports() { sudo lsof -nP -iTCP -sTCP:LISTEN; }
