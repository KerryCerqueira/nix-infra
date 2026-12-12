function fish_user_key_bindings
    bind -M default g,c,c __fish_toggle_comment_commandline
    bind -M visual g,c __fish_toggle_comment_commandline
    bind -M default g,y fish_clipboard_copy
    bind -M visual -m default g,y fish_clipboard_copy end-selection repaint-mode
    bind -M default g,p fish_clipboard_paste
    bind -M default space,g,d 'commandline -r "git diff"; commandline -f execute'
    bind -M default space,g,D 'commandline -r "git diff HEAD"; commandline -f execute'
    bind -M default space,s,h __fish_man_page # help
end
