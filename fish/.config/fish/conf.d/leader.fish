# Leader-key shortcuts at the fish prompt: press ctrl-space, release, then a key.
# They only exist in fish's line editor, so programs running in the terminal
# (claude, emacs -nw, btop...) keep ctrl-space for themselves.
status is-interactive; or return

# Key, command, description. Edit this list to add shortcuts.
set -g __leader_keys c r C e o g z
set -g __leader_cmds \
    claude \
    'claude --resume' \
    'claude --continue' \
    'emacsclient -c -n -a "" .' \
    'xdg-open .' \
    'git status' \
    cdi
set -g __leader_descs \
    'Claude' \
    'Claude: pick a previous session' \
    'Claude: continue the last session' \
    'Emacs (GUI) in this folder' \
    'Open this folder in the file manager' \
    'git status' \
    'Jump to a folder (zoxide)'

# Run a command as if typed, keeping whatever was on the line for afterwards.
function __leader_run --argument-names cmd
    set -g __leader_saved (commandline)
    commandline --replace -- $cmd
    commandline -f execute
end

# Give back the line that was there before the shortcut ran.
function __leader_restore --on-event fish_prompt
    set -q __leader_saved; or return
    set -l saved $__leader_saved
    set -e __leader_saved
    commandline --replace -- (string join \n -- $saved)
end

function __leader_help
    echo
    for i in (seq (count $__leader_keys))
        printf '  ctrl-space %s   %-28s %s\n' $__leader_keys[$i] $__leader_cmds[$i] $__leader_descs[$i]
    end
    printf '  ctrl-space %s   %s\n' '?' 'this list'
    commandline -f repaint
end

bind ctrl-space -m leader repaint
for i in (seq (count $__leader_keys))
    bind -M leader $__leader_keys[$i] -m default "__leader_run $(string escape -- $__leader_cmds[$i])"
end
bind -M leader '?' -m default __leader_help
# Any other key leaves leader mode and does nothing. The generic '' binding
# still lets a printable key through to the line, so each one is bound here.
bind -M leader '' -m default repaint
for ch in (string split '' -- 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!"#$%&\'()*+-./:;<=>@[]^_`{|}~')
    contains -- $ch $__leader_keys '?'; or bind -M leader -m default -- $ch repaint
end
bind -M leader space -m default repaint
bind -M leader comma -m default repaint
bind -M leader escape -m default repaint
