if status is-interactive
    set -g fish_greeting

    starship init fish | source
    zoxide init fish --cmd cd | source   # cd jumps by frecency, cdi to pick
    fzf --fish | source         # Ctrl+R history, Ctrl+T files, Alt+C cd

    alias ls 'eza --icons --group-directories-first'
    alias ll 'eza -l --icons --git --group-directories-first'
    alias la 'eza -la --icons --git --group-directories-first'
    alias tree 'eza --tree --icons'
    alias cat 'batcat --paging=never'
    alias fd fdfind
    alias top btop
    alias du dust
    alias df duf

    # Enter on an empty line does nothing, like ctrl-c, instead of drawing a new prompt.
    function __enter_unless_empty
        set -l line (commandline | string collect)
        if commandline --paging-mode; or string trim -- "$line" | string length -q
            commandline -f execute
        end
    end
    bind enter __enter_unless_empty
end
