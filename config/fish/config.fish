source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

if status is-interactive
  stty -ixon
end

# opencode
fish_add_path /home/arnav/.opencode/bin
alias greg="LIBVA_DRIVER_NAME=i965 /usr/local/bin/greg"
set -gx FZF_DEFAULT_OPTS "--height=100% --layout=reverse --border=rounded --padding=1 --info=inline-right --prompt='❯ ' --pointer='▶' --marker='✓' --gutter=' ' --scrollbar='│' --separator='─' --color=16,bg:-1,bg+:-1,gutter:-1,fg:-1,fg+:15,hl:15,hl+:15,info:8,prompt:15,pointer:15,marker:15,spinner:15,header:8,border:8,separator:8,scrollbar:8"


# Added by Antigravity CLI installer
set -gx PATH "/home/arnav/.local/bin" $PATH
