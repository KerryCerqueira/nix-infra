status is-interactive; or return
zoxide init fish | source
bind -M default space,comma 'commandline -r zi; commandline -f execute'
