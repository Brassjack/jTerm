# 10-history — big, shared, de-duplicated history.

export HISTFILE="$HOME/.zsh_history"
export HISTSIZE=200000
export SAVEHIST=200000

setopt EXTENDED_HISTORY        # record timestamp of each command
setopt INC_APPEND_HISTORY      # write as you go, not just on exit
setopt SHARE_HISTORY           # share across running shells
setopt HIST_IGNORE_ALL_DUPS    # drop older duplicate of a command
setopt HIST_IGNORE_SPACE       # leading space hides a command from history
setopt HIST_REDUCE_BLANKS      # tidy whitespace
setopt HIST_VERIFY             # expand !! etc. before running
setopt HIST_FIND_NO_DUPS

# Quality-of-life dir/glob behaviour.
setopt AUTO_CD                 # `foo` -> `cd foo` if foo is a dir
setopt AUTO_PUSHD              # cd maintains a dir stack
setopt PUSHD_IGNORE_DUPS
setopt EXTENDED_GLOB
setopt INTERACTIVE_COMMENTS    # allow # comments at the prompt
unsetopt BEEP
