# dotfiles
Dotfiles that are my own. Managed by [yadm](https://yadm.io/), a fancy git bare repo wrapper.

These are mainly so I can keep my dotfiles synced across my machines.

Right now I am on [Pop!_Os](https://pop.system76.com/) on most machines so my config will reflect that.

## Getting started

### Install yadm
`yadm` is available in package managers.

Can also be grabbed with `curl`:
```
curl -fsSLo ~/.local/bin/yadm https://github.com/TheLocehiliosan/yadm/raw/master/yadm && chmod a+x ~/.local/bin/yadm
```

### Clone this repo

Once `yadm` is installed clone the repo.

SSH:
```
yadm clone --recursive git@github.com:dylf/dotfiles.git
```

HTTPS:
```
yadm clone --recursive https://github.com/dylf/dotfiles.git
```

### Initialize the submodules

This repo is using submodules to include plugins and programs I use. After an
inital clone run the following:
```
yadm submodule update --init --recursive
```

### Per-machine setup

After cloning, every machine needs these. Only the first two are always required.

1. **Enable the git hooks** (they make lazygit behave like `yadm`):
   ```
   yadm gitconfig core.hooksPath '~/.config/yadm/git-hooks'
   ```
2. **Pick the right alternates.** Set the class if the machine has one (see below),
   then link the files:
   ```
   yadm config local.class personal      # or: work. Skip on machines picked by hostname.
   yadm alt
   ```
3. **Secrets.** Create `~/.config/zsh/includes/secrets.zsh` (not tracked) with the
   environment variables that machine's configs use (listed under OpenCode below).
4. **Private files** (only if this machine needs them, see "Private work config"):
   `yadm decrypt` with the secret key imported.

| Machine | Class / selector | Hooks | Needs the secret key / `yadm decrypt` |
|---|---|---|---|
| WSL workstation | picked by hostname `workstation-win` | yes | no |
| Personal Mac | `local.class personal` | yes | no |
| Work Mac | `local.class work` | yes | yes (work OpenCode config) |
| Omarchy (planned) | add a hostname or class file | yes | no |

`yadm bootstrap` installs tooling and also sets the hooks path, but it is heavy;
step 1 on its own is enough for a quick setup. `jq` is needed by the herdr plugin restore.

### Homebrew

`~/.Brewfile` is a yadm alternate, so each machine kind has its own package list
(`.Brewfile##c.work,os.Darwin`, `.Brewfile##c.personal,os.Darwin`,
`.Brewfile##h.workstation-win`). `yadm bootstrap` runs `brew bundle --global` against it.
They are allowed to drift.

After installing or removing things, run `brewdump` to rewrite this machine's file from what
is actually installed (formulae, casks and taps only), then review with `yadm diff`.

## Machines and classes

Where machines differ, each kind gets its own file, picked by yadm's `##` alternates.

Tell yadm what kind of machine this is (once per machine):
```
yadm config local.class personal   # or: work
```

### OpenCode

There is no shared OpenCode config. Each kind of machine has its own complete
`~/.config/opencode/opencode.json`, chosen by yadm alternate. They are allowed to
drift; copy changes between them by hand when you want them to match.

| File | Machine |
|---|---|
| `opencode.json##h.workstation-win` | WSL workstation |
| `opencode.json##c.personal,os.Darwin` | personal Mac |
| `opencode.json##c.work` (encrypted, see below) | work Mac |

Yadm also treats files listed in `~/.config/yadm/encrypt` as alternates once they are
decrypted, which is how the work config gets linked. (Do not link by hand: yadm removes
symlinks at alternate paths that it did not create.)

A new machine kind gets its own file: copy the closest one to
`opencode.json##<selector>`. Selector precedence is hostname (`h.`), then class
(`c.`), then OS (`os.`). Check which was linked with
`ls -l ~/.config/opencode/opencode.json`.

Secrets never go in these files. Reference environment variables (`{env:NAME}`)
and define them in `~/.config/zsh/includes/secrets.zsh`, which is not tracked.
Variables currently used: `GITHUB_MCP_TOKEN`, `HA_MCP_URL` (personal),
`FIGMA_MCP_CLIENT_SECRET`, `HASBRO_PULSE_BASIC_AUTH` and `DDB_MARKETPLACE_BASIC_AUTH`
(work). Restart the service after changing them: `opencode service restart`.

## Git hooks (yadm and lazygit)

Hooks live in `~/.config/yadm/git-hooks/` and are enabled with
`core.hooksPath` (set by `yadm bootstrap`, or run
`yadm gitconfig core.hooksPath '~/.config/yadm/git-hooks'`). Unlike yadm's own
`hooks/` directory these also run when committing or pulling from lazygit (`ly`).

- `pre-commit` blocks plaintext private files and re-encrypts the archive when they change.
- `post-merge` / `post-rewrite` / `post-checkout` run `yadm alt`, link the work
  config on work machines, run the herdr plugin restore, and remind you if the
  encrypted archive changed.

## Private work config

**Optional.** Only the machines that use this config need to decrypt it. Everything else
in this repo works without gpg, and on other machines the encrypted archive is just a
file that is never unpacked.

Employer-specific config is committed **encrypted** because this repo is public.
`~/.config/yadm/encrypt` lists the files (currently `opencode/opencode.json##c.work`,
the work Mac's whole OpenCode config, and `opencode/AGENTS.work.md`, which it loads via
`instructions`); they are packed
into `.local/share/yadm/archive` with gpg using a key, not a passphrase, so
committing from lazygit never needs a prompt.

### One-time: create the key
Run the helper on one machine. It generates a passphrase-protected key, writes the
public half to `~/.config/yadm/dotfiles-public.asc`, backs the secret key,
revocation certificate and passphrase up to Bitwarden (needs the `bw` CLI and
`jq`), and sets `yadm.gpg-recipient`:
```
~/scripts/yadm-key-setup          # or --skip-bw to back it up yourself
yadm add .config/yadm/dotfiles-public.asc
yadm encrypt && yadm add .local/share/yadm/archive
```
Public keys are safe to publish; committing it lets any machine encrypt.

### Which machines need what

- **Machines that never touch the private files** (WSL, personal Mac): nothing.
  No gpg, no key, no `yadm.gpg-recipient`. The `pre-commit` hook finds none of the
  listed files and does nothing, and pulls just carry the archive along.
- **A machine that edits and commits private files** (the work Mac): needs `gpg`,
  the public key (imported by `yadm bootstrap`, or `gpg --import ~/.config/yadm/dotfiles-public.asc`),
  and `yadm config yadm.gpg-recipient <fingerprint>` so the hook encrypts on commit.
  The fingerprint is printed by `scripts/yadm-key-setup` and stored in Bitwarden.
- **A machine that must read them** (a new or reinstalled work Mac): also needs the
  secret key from Bitwarden:
  ```
  bw login && export BW_SESSION="$(bw unlock --raw)"
  bw get notes "dotfiles yadm gpg key" \
    | sed -n '/BEGIN PGP PRIVATE KEY BLOCK/,/END PGP PRIVATE KEY BLOCK/p' | gpg --import
  # the key passphrase is the password of the same Bitwarden item
  yadm decrypt          # unpack private files; yadm alt then links opencode.json automatically
  ```

On macOS, `brew install gnupg pinentry-mac` and set
`pinentry-program $(brew --prefix)/bin/pinentry-mac` in `~/.gnupg/gpg-agent.conf`
so the passphrase prompt is a GUI dialog and gets cached.

Do not run `yadm decrypt` if you have unencrypted local edits to those files;
it overwrites them. Edit, commit (which re-encrypts), then decrypt elsewhere.

## Tiling window manager on Windows (workstation-win)

GlazeWM plus the Zebar bar, configured to match AeroSpace on the Macs
(`~/.config/glazewm/config.yaml`). It does not start on boot; from WSL:

```
tile on       # copy the config to Windows, start GlazeWM and Zebar
tile off      # exit cleanly; windows go back to stock Windows
tile reload   # re-copy the config and reload it
tile pause    # toggle all WM keybindings (also alt+shift+p)
```

Edit the file in this repo, not the copy under `%USERPROFILE%\.glzr`. The first
`tile on` keeps the previous Windows config as `config.yaml.orig` next to it.
Always leave with `tile off` or alt+shift+e: killing GlazeWM can leave windows
on other workspaces hidden.

## Useful things I may do

Sometimes you just need your `.vimrc` on the machine you're on.
```
curl -fsSLo ~/.vimrc https://raw.githubusercontent.com/dylf/dotfiles/master/.vimrc
```

or your `.bashrc`
```
curl -fsSLo ~/.bashrc https://raw.githubusercontent.com/dylf/dotfiles/master/.bashrc
```

# tmux

I am currently using [tmux-sessionizer (tms)](https://github.com/jrmoulton/tmux-sessionizer)
to manage my tmux sesssions.

Install via `cargo`: `cargo install tmux-sessionizer`
