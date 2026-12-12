status is-interactive; or return
fzf_configure_bindings --directory= --git_log= --git_status= --processes= --variables=
bind -M default space,space _fzf_search_directory
bind -M default space,:     _fzf_search_history
bind -M default space,g,g   _fzf_search_git_status
bind -M default space,g,s   _fzf_search_git_status
bind -M default space,g,c   _fzf_search_git_log
bind -M default space,s,p   _fzf_search_processes
bind -M default space,s,v   $_fzf_search_vars_command
bind -M default space,s,k   'commandline -r "bind | fzf"; commandline -f execute'
bind -M default space,s,n 'commandline -r ns; commandline -f execute'
