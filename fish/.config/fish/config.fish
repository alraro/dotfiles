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
end
