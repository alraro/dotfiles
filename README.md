<div align="center">

# dotfiles

**A keyboard-driven, terminal-first development setup for Ubuntu.**
VS Code as the editor, Ghostty as the terminal, one command to rebuild it all on any machine.

![Ubuntu](https://img.shields.io/badge/Ubuntu-26.04-E95420?logo=ubuntu&logoColor=white)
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
3. installs Rust (`rustup`) with `rust-analyzer`,
4. installs the JetBrains Mono Nerd Font,
5. links every config package into `$HOME` with [GNU Stow](https://www.gnu.org/software/stow/),
   plus those of an optional private repo (`PRIVATE_REPO_URL`; skipped if it cannot be cloned),
6. makes Ghostty the default terminal (Ctrl+Alt+T),
7. adds the presets to the app grid and binds the picker to <kbd>Super</kbd>+<kbd>W</kbd>.

## What's inside

| Component | Choice | Status |
| --- | --- | --- |
| Editor | [VS Code](https://code.visualstudio.com/) | installed by hand, not by the script |
| Languages | C/C++: build-essential, [clangd](https://clangd.llvm.org/) 22 (set `"clangd.path": "/usr/bin/clangd-22"` in VS Code). Rust: [rustup](https://rustup.rs/), [rust-analyzer](https://rust-analyzer.github.io/) | installed |
| Terminal | [Ghostty](https://ghostty.org/) | configured |
| Shell | [fish](https://fishshell.com/) + [Starship](https://starship.rs/) prompt | configured |
| CLI tools | [zoxide](https://github.com/ajeetdsouza/zoxide) (`cd`), [eza](https://eza.rocks/) (`ls`), [bat](https://github.com/sharkdp/bat) (`cat`), [fzf](https://github.com/junegunn/fzf), [btop](https://github.com/aristocratos/btop) (`top`), [dust](https://github.com/bootandy/dust) (`du`), [duf](https://github.com/muesli/duf) (`df`), [tldr](https://github.com/tealdeer-rs/tealdeer), [delta](https://github.com/dandavison/delta) (git diffs), ripgrep, fd | installed |
| Shell shortcuts | Leader key at the fish prompt: <kbd>Ctrl</kbd>+<kbd>Space</kbd>, then `c` Claude, `r`/`C` resume/continue Claude, `e` VS Code, `o` file manager, `g` git status, `z` jump to a folder, `?` list. Git abbreviations (`gs`, `gc`, `gcm`, `gp`, `gl`…). <kbd>Ctrl</kbd>+<kbd>L</kbd> clears the screen | configured |
| Presets | `preset NAME` (or <kbd>Super</kbd>+<kbd>W</kbd>, or "Preset: …" in Activities) opens a context's apps on the current workspace: a Firefox window with its tabs, apps like Teams or VS Code, and a Ghostty window with named tmux tabs (repo, claude, ssh…). Running it again reattaches the tabs instead of duplicating them. Presets are fish scripts in `~/.config/presets`; `preset new NAME` starts one in the private repo, so work details never land here | configured |
| Multiplexer | [tmux](https://github.com/tmux/tmux), tab bar on top in Catppuccin Mocha. In preset terminals Ghostty's tab keys (<kbd>Ctrl</kbd>+<kbd>Tab</kbd>, <kbd>Alt</kbd>+<kbd>1</kbd>…) switch tmux windows | configured |
| Font | [JetBrains Mono Nerd Font](https://www.nerdfonts.com/) | installed |
| Secret scanning | [gitleaks](https://github.com/gitleaks/gitleaks) pre-commit hook | active |

## Layout

Each top-level folder is a **Stow package** that mirrors `$HOME`:

```
dotfiles/
├── ghostty/
│   ├── .config/ghostty/config  →  ~/.config/ghostty/config
│   └── .config/ghostty/tmux    (tab keys for preset terminals)
├── fish/
│   ├── .config/fish/config.fish →  ~/.config/fish/config.fish
│   └── .config/fish/conf.d/leader.fish  (Ctrl+Space shortcuts)
├── tmux/
│   └── .config/tmux/tmux.conf  →  ~/.config/tmux/tmux.conf
├── presets/
│   ├── .config/fish/functions/preset.fish  (the `preset` command)
│   └── .config/presets/_template.fish      (copied by `preset new`)
├── starship/
│   └── .config/starship.toml   →  ~/.config/starship.toml
├── git/
│   └── .config/git/config      →  ~/.config/git/config
├── install.sh
└── .githooks/pre-commit
```

`stow tmux` symlinks the files into place, so editing `~/.config/tmux/tmux.conf`
edits the file in this repo.

## Machine-local settings

Anything private or machine-specific (API keys, private hosts…) goes in a file
named `local.*` or `*.local` next to the config that loads it. Those files are
git-ignored, and a [gitleaks](https://github.com/gitleaks/gitleaks) pre-commit hook
blocks any commit that looks like it contains a secret.

## Private repo

Things that must not be public (work presets, private hosts…) live in a
separate **private** repo with the same layout, cloned to
`~/projects/dotfiles-private`. `install.sh` clones it over SSH and links each of
its folders like the ones here; without access it just skips it. Set
`PRIVATE_REPO_URL` to your own repo, or to nothing, when reusing this script.

## License

[MIT](LICENSE)
