function fish_user_key_bindings
    # fzf.fish: keep ctrl-r; its other widgets live under the leader below
    fzf_configure_bindings --directory= --git_log= --git_status= --processes= --variables=

    # undo oh-my-posh's tooltip bindings where they collide
    bind -e -M default space
    bind -M default backspace backward-char

    bind -M default g,c,c __fish_toggle_comment_commandline
    bind -M visual  g,c   __fish_toggle_comment_commandline
    bind -M default g,y   fish_clipboard_copy
    bind -M visual -m default g,y fish_clipboard_copy end-selection repaint-mode
    bind -M default g,p   fish_clipboard_paste
    bind -M default space,space _fzf_search_directory              # find files
    bind -M default space,-     'commandline -r y; commandline -f execute'    # explorer (yazi)
    bind -M default space,comma 'commandline -r zi; commandline -f execute'   # recent dirs
    bind -M default space,:     _fzf_search_history                # command history
    bind -M default space,g,g   _fzf_search_git_status             # git status
    bind -M default space,g,s   _fzf_search_git_status
    bind -M default space,g,c   _fzf_search_git_log                # commits
    bind -M default space,g,d   'commandline -r "git diff"; commandline -f execute'
    bind -M default space,g,D   'commandline -r "git diff HEAD"; commandline -f execute'
    bind -M default space,s,n   'commandline -r ns; commandline -f execute'   # nix search
    bind -M default space,s,k   'commandline -r "bind | fzf"; commandline -f execute'  # keymaps
    bind -M default space,s,h   __fish_man_page                    # help
    bind -M default space,s,p   _fzf_search_processes
    bind -M default space,s,v   $_fzf_search_vars_command
end
