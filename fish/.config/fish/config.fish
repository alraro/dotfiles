if status is-interactive
    set -g fish_greeting

    starship init fish | source
    zoxide init fish | source   # z <dir>, zi for interactive pick
    fzf --fish | source         # Ctrl+R history, Ctrl+T files, Alt+C cd

    alias ls 'eza --icons --group-directories-first'
    alias ll 'eza -l --icons --git --group-directories-first'
    alias la 'eza -la --icons --git --group-directories-first'
    alias tree 'eza --tree --icons'
    alias cat 'batcat --paging=never'
    alias fd fdfind
end
