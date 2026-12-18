# dotfiles

Public repo: anyone can read it. The README covers layout and install.

## Public vs private

Work, university and personal details (hosts, URLs, emails, paths of work
repos, presets) go in the private repo `~/projects/dotfiles-private`, same
Stow layout, linked by `install.sh`. This repo keeps only what is generic.
`local.*` / `*.local` files are a machine-only fallback (git-ignored).

## Changes

- Every change must survive a fresh machine: new packages, links and settings
  go through `install.sh`, which stays idempotent. Apply it by running
  `./install.sh` (it skips what is already in place).
- New config: a top-level Stow package mirroring `$HOME`, added to
  `STOW_PACKAGES`. Stow runs with `--no-folding`, so runtime state lands in
  real directories, never in the repo.
- Target is Ubuntu 26.04, GNOME on Wayland: scripts cannot move windows or
  switch workspaces there. A move to Fedora KDE is planned, so keep
  GNOME-specific bits (`gsettings`) in their own `install.sh` functions.
- Code, comments and commit messages in English. Commit subjects:
  `Area: what changed` (e.g. `Fish: alias du to dust`).
- A gitleaks pre-commit hook blocks secrets; fix the leak, never bypass it.
- Keep the README's tables and layout tree in step with what you add.
