# What this preset is for (shown in the Super+W list and the app grid)
#
# A preset opens a set of apps on the current workspace. Copy it with
# `preset new NAME`, edit the lines below, and run `preset NAME` or Super+W.
# New presets go to the private repo (~/projects/dotfiles-private) if you
# have it, else to ~/.config/presets only. Never to this public repo.
#
# Each line skips what is already open (except Firefox, which opens a new
# window each time), so running it twice is mostly harmless.

set -l repo ~/projects/some-repo

# A new window of your usual Firefox with these tabs. For Google, pick the
# account with ?authuser=you@example.com in the URL.
preset_firefox https://example.com 'https://calendar.google.com/calendar/r?authuser=you@example.com'

# Apps that only make sense once (Teams, Slack...): left alone if running.
# preset_app teams-for-linux

# Apps that handle repeats themselves: VS Code focuses a folder already open.
preset_run code $repo

# Remmina's main window, or straight into a saved connection.
# preset_remmina
# preset_remmina ~/.local/share/remmina/server.remmina

# Terminal tabs: NAME, folder, and optionally a command to type in it.
# Reopening the preset reattaches to them, with ssh, claude... still running.
# To rebuild them after editing: tmux kill-session -t NAME
preset_tab shell $repo
preset_tab claude $repo claude
# preset_tab server ~ ssh my-server
preset_terminal
