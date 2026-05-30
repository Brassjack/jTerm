# jTerm — declarative install list. Applied by install.sh via `brew bundle`.
# Re-runnable: brew skips anything already installed.

# ── Taps ──────────────────────────────────────────────────────────────
# (cask-fonts merged into homebrew/cask in 2024; no explicit tap needed)

# ── Prompt / shell UX ─────────────────────────────────────────────────
brew "starship"                      # the prompt
brew "zsh-autosuggestions"           # fish-style inline suggestions
brew "zsh-syntax-highlighting"       # command colouring as you type
brew "zsh-history-substring-search"  # up/down through matching history
brew "fzf"                           # fuzzy finder
brew "zoxide"                        # smarter cd (z)

# ── Prettier replacements (opt-in names; builtins untouched) ──────────
brew "eza"                           # ls with icons + git  -> ll/la/lt/lg
brew "bat"                           # cat with highlighting -> bcat
brew "fd"                            # friendlier find
brew "ripgrep"                       # fast grep (rg)
brew "dust"                          # du as a tree
brew "duf"                           # df, prettier
brew "procs"                         # ps, prettier
brew "btop"                          # system monitor

# ── Info / character ──────────────────────────────────────────────────
brew "fastfetch"                     # the startup dashboard
brew "figlet"                        # ASCII wordmark for the banner
brew "lolcat"                        # gradient colouring for the banner
brew "jq"                            # JSON (also used by the public-IP lookup)
brew "gh"                            # GitHub CLI
brew "git-delta"                     # nicer git diffs

# ── Cloud / Kubernetes CLIs ───────────────────────────────────────────
brew "kubernetes-cli"                # kubectl
brew "k9s"                           # terminal UI for Kubernetes clusters
brew "helm"                          # Kubernetes package manager
brew "awscli"                        # AWS CLI
cask "google-cloud-sdk"              # gcloud / gsutil / bq

# ── Fonts (Nerd Font required for icons) ──────────────────────────────
cask "font-jetbrains-mono-nerd-font" # primary
cask "font-fira-code-nerd-font"      # fallback
