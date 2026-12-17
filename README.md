# Imperite's Dotfiles

My personal dotfiles repo. Because of `<reasons>`, I work across a variety of OS distributions: Windows/WSL, MacOS, Arch, and Debian (for now, trying to avoid Fedora too...). I use [chezmoi](https://www.chezmoi.io) to manage configuring the various environments, and to ensure work-specific customization can synced while also secure and independent of my personal customization. Where possible, I'm aiming to pin configuration-related libraries to minimize risk

I may expand this to also have a lightweight, headless version for use on certain machines as well.

No secrets should live in this repo for... obvious reasons.
---

## Configuration List
This repository provides configuration for the following:
- Git
   - [Delta pager] (https://github.com/dandavison/delta)
  - Github

- VSCode
- Alacritty

- Powershell
-  tmux
    - tpack
- ZSH
  - antidote

- pip/Python
  - Ruff
- Starship
  - Using a Nerd Font (currently 'Firacode Nerd Font Mono') 
- Node + NPM
- GnuPG Agent

(I may also expand this to add linux desktop env config as well soon)

A major goal of this for me is that the configuration files should not cause errors if any pieces are not installed beforehand. 


## Setup
### 1. Prerequisites
Before installing on a new computer, configure a Personal Access token scoped to this repository with the `Contents: Read/Write` permission group. This ensures access can be easliy revoked in the future as necessary.

### 2. Installation
To install on a new computer, run:

```console
chezmoi init https://Imperite@github.com/Imperite/dotfiles.git
```

(or drop `Imperite@`) if you are not me ;) You'll need to provide the PAT if you want to be able to push changes back up from that computer from a work laptop. 

This will ask for information about the computer, which will be used to define chezmoi's initial configuration defaults. This can be changed in the future as necessary.

### 3. Per-Machine Configuration

#### Git
Git configuration is split into 3 files:

- [config][#git-config]: The global configuration across all machines
- [config.local][#git-config-local]: Automatic per-machine configuration
- [config.vault][#git-config-vault]: Private configuration that should not be managed by chezmoi (i.e. signing key, auth secrets). Created but not tracked.

[#git-config]: ./dot_config/git/config.tmpl
[#git-config-local]: ./dot_config/git/config.local.tmpl
[#git-config-vault]: ./dot_config/git/create_config.vault

After applying the configuration, you'll need to add the GPG signing key (if in use) in config.vault to make it accessible.

#### ZSH

TODO: generalize as much as possible for bash?

ZSH global configuration lives in [.zshrc][#zsh-rc]. Private secrets and per-machine configuration should be placed in [.zshrc.local][#zsh-rc-local] to avoid being tracked by Chezmoi.

ZSH plugins are managed using Antidote. Plugins are auto-loaded on startup and defined in [zsh_plugins.txt][#zsh_plugins]. These should ALWAYS be frozen for security reasons.

[#zsh-rc]: ./dot_zshrc
[#zsh-rc-local]: ./create_dot_zshrc.local.tmpl
[#zsh_plugins]: ./dot_zsh_plugins.txt

## Windows Install
I recently learned the magic of winget for setting up windows environments. Here's the packages I use currently:

```ps
winget install twpayne.chezmoi zoxide fzf psmux Starship.Starship Microsoft.VisualStudioCode Git.Git dandavison.delta Alacritty.Alacritty
```

## Mac Install

Silicon Mac's won't install alacritty because apply requires a 100$ license to approve software. Not impressed.

```console
brew install chezmoi fzf git gh git-delta tmux zoxide starship font-fira-code-nerd-font
```

## TODO

- add linux desktop config
- cleanup install instructions and add them for arch/debian
