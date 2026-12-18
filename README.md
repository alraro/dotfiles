<div align="center">

# dotfiles

**A keyboard-driven, terminal-first development setup for Ubuntu.**
Emacs as the universal editor, Ghostty as the terminal, one command to rebuild it all on any machine.

![Ubuntu](https://img.shields.io/badge/Ubuntu-26.04-E95420?logo=ubuntu&logoColor=white)
![Emacs](https://img.shields.io/badge/Emacs-30-7F5AB6?logo=gnuemacs&logoColor=white)
![Ghostty](https://img.shields.io/badge/terminal-Ghostty-3551F3)
![License](https://img.shields.io/badge/license-MIT-green)

</div>

---

## Install

On a fresh Ubuntu machine:

```bash
curl -fsSL https://raw.githubusercontent.com/alraro/dotfiles/main/install.sh | bash
```

Or, if you prefer to read before you run:

```bash
git clone https://github.com/alraro/dotfiles.git ~/projects/dotfiles
~/projects/dotfiles/install.sh
```

The script is **idempotent** — re-run it any time to pick up new packages or configs. It:

1. installs the system packages it needs (`apt`),
2. clones this repo to `~/projects/dotfiles` (override with `DOTFILES_DIR`),
3. installs the JetBrains Mono Nerd Font,
4. links every config package into `$HOME` with [GNU Stow](https://www.gnu.org/software/stow/),
5. makes Ghostty the default terminal (Ctrl+Alt+T).

## What's inside

| Component | Choice | Status |
| --- | --- | --- |
| Editor | [GNU Emacs](https://www.gnu.org/software/emacs/) 30 (pgtk, native Wayland) | installed, config in progress |
| Terminal | [Ghostty](https://ghostty.org/) | configured |
| Shell | [fish](https://fishshell.com/) + [Starship](https://starship.rs/) prompt | configured |
| CLI tools | [zoxide](https://github.com/ajeetdsouza/zoxide) (`cd`), [eza](https://eza.rocks/) (`ls`), [bat](https://github.com/sharkdp/bat) (`cat`), [fzf](https://github.com/junegunn/fzf), [btop](https://github.com/aristocratos/btop) (`top`), [dust](https://github.com/bootandy/dust) (`du`), [duf](https://github.com/muesli/duf) (`df`), [tldr](https://github.com/tealdeer-rs/tealdeer), [delta](https://github.com/dandavison/delta) (git diffs), ripgrep, fd | installed |
| Shell shortcuts | Leader key at the fish prompt: <kbd>Ctrl</kbd>+<kbd>Space</kbd>, then `c` Claude, `r`/`C` resume/continue Claude, `e` Emacs, `o` file manager, `g` git status, `z` jump to a folder, `?` list. Git abbreviations (`gs`, `gc`, `gcm`, `gp`, `gl`…). <kbd>Ctrl</kbd>+<kbd>L</kbd> clears the screen, <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>K</kbd> in Ghostty also wipes the scrollback | configured |
| Font | [JetBrains Mono Nerd Font](https://www.nerdfonts.com/) | installed |
| Secret scanning | [gitleaks](https://github.com/gitleaks/gitleaks) pre-commit hook | active |

## Layout

Each top-level folder is a **Stow package** that mirrors `$HOME`:

```
dotfiles/
├── emacs/
│   └── .config/emacs/init.el   →  ~/.config/emacs/init.el
├── ghostty/
│   └── .config/ghostty/config  →  ~/.config/ghostty/config
├── fish/
│   ├── .config/fish/config.fish →  ~/.config/fish/config.fish
│   └── .config/fish/conf.d/leader.fish  (Ctrl+Space shortcuts)
├── starship/
│   └── .config/starship.toml   →  ~/.config/starship.toml
├── git/
│   └── .config/git/config      →  ~/.config/git/config
├── install.sh
└── .githooks/pre-commit
```

`stow emacs` symlinks the files into place, so editing `~/.config/emacs/init.el`
edits the file in this repo.

## Machine-local settings

Anything private or machine-specific (API keys, private hosts…) goes in a file
named `local.*` or `*.local` next to the config that loads it. Those files are
git-ignored, and a [gitleaks](https://github.com/gitleaks/gitleaks) pre-commit hook
blocks any commit that looks like it contains a secret.

## License

[MIT](LICENSE)
