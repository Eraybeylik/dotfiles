# Dedupe PATH entries
typeset -U path PATH

# Cache `<tool> init zsh` output; regenerated when the binary is newer.
# Usage: _cache_eval <tool> <args...>
_cache_eval() {
    local bin=$1 f="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/${(j:-:)@}.zsh"
    (( $+commands[$bin] )) || return
    if [[ ! -s $f || $commands[$bin] -nt $f ]]; then
        mkdir -p "${f:h}" && "$@" >| "$f"
    fi
    source "$f"
}

# Zinit plugin manager
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# Vi mode (jeffreytse/zsh-vi-mode) — loads immediately, not in turbo.
# ZVM_INIT_MODE=sourcing: init at source time instead of first prompt,
# so later plugins (fzf-tab) keep their Tab/^I bindings.
ZVM_INIT_MODE=sourcing
zinit ice depth=1
zinit light jeffreytse/zsh-vi-mode

# zvm is fully initialized here (sourcing mode), so bindings below win.
# fzf: Ctrl+R fuzzy history, Ctrl+T files, Alt+C cd
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"
_cache_eval fzf --zsh

# atuin: Ctrl+R history search (up-arrow stays default). Sourced after fzf so it wins.
_cache_eval atuin init zsh --disable-up-arrow

# direnv: per-directory env (.envrc)
export DIRENV_LOG_FORMAT=""
_cache_eval direnv hook zsh

bindkey '^[[3~' delete-char                       # delete
bindkey '^[[1;5C' forward-word                    # ctrl + ->
bindkey '^[[1;5D' backward-word                   # ctrl + <-
bindkey '^[[5~' beginning-of-buffer-or-history    # page up
bindkey '^[[6~' end-of-buffer-or-history          # page down
bindkey '^[[H' beginning-of-line                  # home
bindkey '^[[F' end-of-line                        # end
bindkey '^[[Z' undo                               # shift + tab undo

# Ctrl+D: zsh-vi-mode binds it to list-choices (no exit) in vi modes. Exit on an empty line,
# otherwise keep the usual delete-char-or-list. Lets Ctrl+D close a terminal pane/window.
_ctrl_d() { if [[ -z $BUFFER ]]; then exit; else zle delete-char-or-list; fi }
zle -N _ctrl_d
bindkey -M viins '^D' _ctrl_d
bindkey -M vicmd '^D' _ctrl_d

# Plugins — turbo mode (lazy load after prompt, big startup win).
# Order matters: fzf-tab first (after compinit via atinit),
# syntax highlighting after it, autosuggestions last.
zinit wait lucid light-mode for \
    atinit"zicompinit; zicdreplay" \
        Aloxaf/fzf-tab \
    zdharma-continuum/fast-syntax-highlighting \
    atload"_zsh_autosuggest_start" \
        zsh-users/zsh-autosuggestions \
    blockf atpull'zinit creinstall -q .' \
        zsh-users/zsh-completions \
    MichaelAquilina/zsh-you-should-use

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'      # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"        # colored entries
zstyle ':completion:*' menu no                                 # fzf-tab handles the menu
zstyle ':completion:*:descriptions' format '[%d]'              # group headers
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath 2>/dev/null || ls -1 $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --color=always $realpath 2>/dev/null || ls -1 $realpath'

# PATH
export PATH=$PATH:$HOME/.local/bin/
export PATH=$PATH:/var/lib/snapd/snap/bin
export PATH="$HOME/.opencode/bin:$PATH"
export PATH="$HOME/.local/share/npm-global/bin:$PATH"
export PATH="$PATH:$HOME/go/bin"
export XDG_DATA_DIRS="/var/lib/snapd/desktop:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE        # leading space = keep out of history
setopt HIST_REDUCE_BLANKS
setopt EXTENDED_HISTORY         # timestamps
setopt SHARE_HISTORY

# Navigation / misc
setopt AUTO_CD                  # type a dir name to cd into it
setopt AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT   # `cd -N` stack
setopt INTERACTIVE_COMMENTS

# Aliases import
if [ -f ~/.zsh_aliases.zsh ]; then
    source ~/.zsh_aliases.zsh
fi

# Starship prompt
_cache_eval starship init zsh

# uv / local env
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# Auto-start Hyprland on tty1
if [ -z "$DISPLAY" ] && [ "$XDG_VTNR" = 1 ] && command -v Hyprland >/dev/null; then
    exec Hyprland
fi

alias clear='clear && printf "\e[3J"'
export CLAUDE_OBSIDIAN_VAULT="$HOME/Documents/obsidian-vaults/claude-vault"

# Added by LM Studio CLI (lms)
export PATH="$PATH:$HOME/.lmstudio/bin"
# End of LM Studio CLI section

# nmtui / whiptail (newt) color scheme
[ -f ~/.config/nmtui-colors.sh ] && source ~/.config/nmtui-colors.sh

