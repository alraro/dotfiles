# preset: open the apps of one context (work, uni, 42...) on the current workspace.
#
#   preset             pick one from a list (Super+W runs this)
#   preset NAME        run ~/.config/presets/NAME.fish
#   preset list        list the presets
#   preset new NAME    start a preset from the template
#   preset sync        refresh the "Preset: ..." entries in the app grid
#
# A preset is a fish script that calls the preset_* helpers below. Each helper
# skips what is already open, so running a preset twice duplicates nothing.
# GNOME puts new windows on the active workspace: switch to an empty one first,
# and stay there until the "ready" notification.

set -g __preset_dir ~/.config/presets
# Private repo where `preset new` puts presets (see install.sh).
set -q DOTFILES_PRIVATE_DIR; and set -g __preset_private $DOTFILES_PRIVATE_DIR
or set -g __preset_private ~/projects/dotfiles-private

function preset --description 'Open the apps of a preset on the current workspace'
    switch "$argv[1]"
        case ''
            __preset_pick
        case list
            __preset_names
        case sync
            __preset_sync
        case new
            __preset_new $argv[2]
        case '*'
            __preset_launch $argv[1]
    end
end

# --- Helpers for preset files ------------------------------------------------

function preset_firefox --description 'preset_firefox URL...: a new window of your usual Firefox with these tabs'
    # Your own profile, so bookmarks, extensions and accounts are all there.
    # It opens a window on every run: Wayland gives no way to find the old one.
    if not pgrep -x firefox >/dev/null
        # Starting up: every URL becomes a tab of the first window.
        __preset_spawn firefox $argv
        return
    end
    # Already running: --new-window takes a single URL and drops the rest, so
    # add those as tabs once the new window is up (they go to the newest one).
    __preset_spawn firefox --new-window $argv[1]
    set -q argv[2]; or return 0
    sleep 1.5
    for url in $argv[2..]
        firefox --new-tab $url >/dev/null 2>&1
    end
end

function preset_app --description 'preset_app COMMAND [ARGS...]: start an app unless it is already running'
    pgrep -x (string sub -l 15 -- (path basename -- $argv[1])) >/dev/null; and return 0
    __preset_spawn $argv
end

function preset_run --description 'preset_run COMMAND [ARGS...]: always run (for apps that dedupe themselves, like code DIR)'
    __preset_spawn $argv
end

function preset_remmina --description 'preset_remmina [FILE.remmina]: Remmina, connecting to FILE if given'
    set -l cmd remmina
    command -q remmina; or set cmd flatpak run org.remmina.Remmina
    set -q argv[1]; and set -a cmd -c $argv[1]
    __preset_spawn $cmd
end

function preset_tab --description 'preset_tab NAME DIR [COMMAND...]: a tab in the preset terminal (tmux)'
    # Tabs are only built with a new session; an existing one is reattached as is.
    test "$__preset_tmux_fresh" = 1; or return 0
    set -l name $argv[1]
    set -l dir $argv[2]
    set -l cmd $argv[3..]
    set -l win
    if tmux has-session -t "=$PRESET" 2>/dev/null
        set win (tmux new-window -d -P -F '#{window_id}' -t "=$PRESET:" -n $name -c $dir)
    else
        set win (tmux new-session -d -P -F '#{window_id}' -s $PRESET -n $name -c $dir)
    end
    or return 1
    if set -q cmd[1]
        # Typed into the tab's shell, so you get the shell back when it exits.
        tmux send-keys -t $win -l -- (string join ' ' -- (string escape -- $cmd))
        tmux send-keys -t $win Enter
    end
end

function preset_terminal --description 'preset_terminal: Ghostty attached to the preset tabs'
    tmux has-session -t "=$PRESET" 2>/dev/null; or return 0
    # Already on screen somewhere: do not open a second view.
    test -n "$(tmux list-clients -t "=$PRESET" 2>/dev/null)"; and return 0
    # The extra config makes Ghostty's tab keys (ctrl+tab, alt+1...) drive tmux.
    __preset_spawn ghostty --gtk-single-instance=false \
        --config-file=$HOME/.config/ghostty/tmux \
        -e tmux attach-session -t "=$PRESET"
end

# --- Internals ---------------------------------------------------------------

function __preset_names
    for f in $__preset_dir/*.fish
        set -l n (path basename -E -- $f)
        # _name.fish files are templates, not presets.
        string match -qr '^[A-Za-z0-9][A-Za-z0-9_-]*$' -- $n; and echo $n
    end
end

# The first line of the file, if it is a comment.
function __preset_description --argument-names name
    head -n1 $__preset_dir/$name.fish | string replace -rf '^#\s*' ''
end

function __preset_pick
    set -l rows
    for n in (__preset_names)
        set -a rows $n "$(__preset_description $n)"
    end
    if not set -q rows[1]
        __preset_notify 'No presets yet' "Create one with: preset new NAME"
        return 1
    end
    set -l choice (zenity --list --title=Presets --text='Open a preset on this workspace' \
        --column=Preset --column=Description --width=520 --height=340 $rows 2>/dev/null)
    or return 0
    test -n "$choice"; and __preset_launch $choice
end

function __preset_launch --argument-names name
    set -l file $__preset_dir/$name.fish
    if not test -f $file
        __preset_notify "No preset called $name" "Presets live in $__preset_dir"
        echo "preset: no $file" >&2
        return 1
    end
    set -g PRESET $name
    set -g __preset_launched 0
    set -g __preset_tmux_fresh 1
    tmux has-session -t "=$name" 2>/dev/null; and set -g __preset_tmux_fresh 0
    source $file
    __preset_ready
end

function __preset_spawn
    if not command -q $argv[1]
        __preset_notify "$PRESET: $argv[1] not found" 'Skipped it, the rest goes on.'
        return 1
    end
    setsid -f $argv >/dev/null 2>&1 </dev/null
    set -g __preset_launched (math $__preset_launched + 1)
end

function __preset_notify --argument-names title body
    notify-send -a Presets -i user-desktop -- $title $body 2>/dev/null
end

# Windows land on whatever workspace is active when they appear, not when they
# were launched, so say when it is safe to move away. GNOME on Wayland gives no
# way to watch for the windows, hence a fixed delay ($preset_ready_after).
function __preset_ready
    if test $__preset_launched -eq 0
        __preset_notify "Preset $PRESET was already open"
        return
    end
    set -q preset_ready_after; or set -l preset_ready_after 8
    setsid -f sh -c 'sleep "$1"; notify-send -a Presets -i user-desktop -- "$2" "$3"' \
        sh $preset_ready_after "Preset $PRESET ready" 'You can switch workspace now.' \
        >/dev/null 2>&1 </dev/null
end

function __preset_sync
    set -l apps ~/.local/share/applications
    mkdir -p $apps
    set -l old $apps/preset-*.desktop # `set`, unlike rm, accepts a glob with no matches
    rm -f $old
    for n in (__preset_names)
        set -l title (string upper -- (string sub -l 1 -- $n))(string sub -s 2 -- $n)
        printf '%s\n' '[Desktop Entry]' Type=Application "Name=Preset: $title" \
            "Comment=$(__preset_description $n)" "Exec=fish -c \"preset $n\"" \
            Icon=user-desktop Terminal=false Categories=Utility\; "Keywords=preset;workspace;$n;" \
            >$apps/preset-$n.desktop
    end
end

function __preset_new --argument-names name
    if not string match -qr '^[A-Za-z0-9][A-Za-z0-9_-]*$' -- "$name"
        echo 'usage: preset new NAME   (letters, digits, - and _)' >&2
        return 1
    end
    if test -e $__preset_dir/$name.fish
        echo "preset: $__preset_dir/$name.fish already exists" >&2
        return 1
    end
    # Into the private repo when there is one (linked from ~/.config/presets
    # by Stow), else straight into ~/.config/presets, outside any repo.
    set -l private $__preset_private
    set -l file $__preset_dir/$name.fish
    if test -d $private/.git
        set file $private/presets/.config/presets/$name.fish
        mkdir -p (path dirname -- $file)
    end
    # The template with its description line replaced.
    begin
        echo "# $name"
        tail -n +2 $__preset_dir/_template.fish
    end >$file
    if test -d $private/.git
        stow --dir=$private --target=$HOME --no-folding --restow presets
    end
    __preset_sync
    echo "Created $file. Edit it, then run: preset $name"
end
