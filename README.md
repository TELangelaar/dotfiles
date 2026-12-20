# dotfiles

Configs for PowerShell + Windows Terminal + oh-my-posh (Windows), fish, sway, waybar, rofi and foot (Linux), Neovim, git and Claude Code.

## Install

```powershell
# Windows: needs Developer Mode (Settings > System > For developers) or an elevated shell
.\install.ps1             # link dotfiles
.\install.ps1 -Packages   # also install the tools via winget
```

```sh
# Linux
./install.sh              # link dotfiles
./install.sh --packages   # also install the tools (apt, plus Neovim, tree-sitter and rofi from GitHub)
```

The install scripts are safe to re-run. Anything already at a target path is moved to `<name>.dotfiles-bak`.

## Dev tools

```powershell
.\devtools.ps1   # Windows, via winget
```

```sh
./devtools.sh    # Linux (Debian/Ubuntu), via apt and official installers
```

Installs Azure CLI, azd, Bicep, kubectl, kubelogin, Helm, k9s, kubectx/kubens, GitHub CLI, Docker (CLI on Windows, Engine on Linux), Atlassian CLI, .NET SDK 10 and 9 (with dotnet-ef, dotnet-coverage and hidi), Aspire CLI, Node.js LTS, uv, Rust, mkcert, SQLite, jq, yq, fzf, fd and bat. Safe to re-run: on Windows, winget upgrades what's already installed; on Linux, tools already on PATH are skipped.

## Remove

```powershell
.\remove.ps1                 # remove links, restore backups
.\remove.ps1 -IncludeLocal   # also delete the machine-specific files
```

```sh
./remove.sh
./remove.sh --include-local
```

Only symlinks that point into this repo are removed.

## What goes where

| Repo                                   | Windows                                                          | Linux                                    |
| -------------------------------------- | ---------------------------------------------------------------- | ---------------------------------------- |
| `powershell/Microsoft.PowerShell_profile.ps1` | `Documents\WindowsPowerShell\…` and `Documents\PowerShell\…` | –                                        |
| `windows-terminal/settings.json`       | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_…\LocalState` | –                                        |
| `fish/`                                | –                                                                | `~/.config/fish`                         |
| `oh-my-posh/theme.omp.json`            | `~/.config/oh-my-posh/theme.omp.json`                            | –                                        |
| `nvim/`                                | `%LOCALAPPDATA%\nvim`                                            | `~/.config/nvim`                         |
| `git/.gitconfig`, `git/ignore`         | `~/.gitconfig`, `~/.config/git/ignore`                           | same                                     |
| `git/windows.gitconfig` / `linux.gitconfig` | `~/.config/git/os.gitconfig`                                | same                                     |
| `sway/`, `waybar/`, `rofi/`, `foot/`, `fontconfig/` | –                                                                | `~/.config/…`                            |
| `theme/theme`                          | –                                                                | `~/.local/bin/theme`                     |
| `claude/CLAUDE.md`                     | `~/.claude/CLAUDE.md`                                            | same                                     |
| `claude/statusline-command.ps1` / `.sh` | `~/.claude/`                                                    | `~/.claude/`                             |
| `claude/skills/*`                      | `~/.claude/skills/*`                                             | same                                     |

## Machine-specific settings

This repo is public, so work- and machine-specific settings stay out of it. The install script creates these from the `*.example` templates if they don't exist, and never overwrites them:

| File                                      | Loaded by                     |
| ----------------------------------------- | ----------------------------- |
| `~/.config/powershell/profile.local.ps1`  | end of the PowerShell profile |
| `~/.gitconfig.local`                      | `[include]` in `.gitconfig`   |
| `~/.config/sway.local.conf`               | end of the sway config        |
| `~/.config/claude/settings.local.json`    | merged into Claude settings   |

For fish, create `~/.config/fish.local.fish` yourself if you need it; `config.fish` sources it last.

## Waybar (Linux)

`waybar/config.jsonc` and `waybar/style.css` are the default look: floating pills. `waybar/quiet/` is a sparser alternative. Both build on `modules.jsonc` and `common.css`. To use quiet, change the `bar` block in `sway/config` to:

```
bar {
    swaybar_command waybar -c ~/.config/waybar/quiet/config.jsonc -s ~/.config/waybar/quiet/style.css
}
```

The CPU temperature path in `modules.jsonc` is for an AMD Zen desktop; on other hardware, point `hwmon-path-abs` at the right sensor under `/sys/class/hwmon`.

## Rofi (Linux)

Debian 13 only packages an X11 version of rofi, so `install.sh --packages` builds a Wayland-only one from `~/repos/rofi` into `~/.local`. To update it, change `ROFI_VERSION` in `install.sh` and run that again. `rofi/style.rasi` holds the layout; the colors come from the theme.

## Theme (Linux)

`theme/palettes/*.env` holds the colors. `theme <palette>` fills in `theme/templates/*`, writes the result to `~/.config/theme` and reloads sway.

```sh
theme                    # reapply the current palette
theme oasis              # switch palette
theme oasis --greeter    # also update the login screen in /etc/greetd/theme (asks for sudo)
```

To add a palette, copy `oasis.env` and change the values; every name below the first block must stay. Open foot windows keep their old colors. The config files in `/etc/greetd` are not part of this repo.

## Neovim

Needs Neovim 0.12 or later and the `tree-sitter` CLI. The first start installs the plugins, parsers, language servers and formatters; the tools for Go, JavaScript/TypeScript and C# are only installed when `go`, `npm` or `dotnet` is on PATH.

Update plugins with `:lua vim.pack.update()` (review, then `:w` to apply) and commit `nvim/nvim-pack-lock.json`. Manage language tools with `:Mason`.

## Claude Code settings

Claude Code rewrites `~/.claude/settings.json` itself, which replaces a symlink with a regular file. Its `autoMode` block is also only read from that file. So instead of a link, the install script generates `~/.claude/settings.json` by deep-merging:

1. `claude/settings.json` (shared)
2. `claude/settings.windows.json` or `claude/settings.linux.json` (status line)
3. `~/.config/claude/settings.local.json` (hooks, env, autoMode; machine-specific)

Re-run the install script after editing any of these. If the generated file was changed in the meantime (for example by `/model`), the old one is kept as `settings.json.dotfiles-bak`; copy anything you want to keep into one of the layers.
