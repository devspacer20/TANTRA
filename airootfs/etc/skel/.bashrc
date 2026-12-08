#
# ~/.bashrc — Tantra OS default (copied to new users from /etc/skel)
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

export EDITOR=nvim
export VISUAL=nvim

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ll='ls -lah'

PS1='\[\e[01;32m\]\u@\h\[\e[01;34m\] \w\[\e[0m\]\$ '

# Friendly greeting once per terminal (disable with TANTRA_GREETED=1)
if [[ -t 1 && -z "${TANTRA_GREETED:-}" && -z "${SSH_TTY:-}" ]]; then
    export TANTRA_GREETED=1
    command -v fastfetch >/dev/null 2>&1 && fastfetch || true
fi
