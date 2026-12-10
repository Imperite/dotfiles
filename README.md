# dotfiles

Config files for macOS, Linux (Arch/Debian), WSL and native Windows, managed with
[chezmoi](https://www.chezmoi.io). chezmoi **copies** files into place (no symlinks, so no
admin rights needed on Windows) and fills in per-machine differences from templates.

No secrets live in this repo. Anything machine-specific or sensitive goes in a local,
uncommitted override file (see [Secrets and local overrides](#secrets-and-local-overrides)).

---

## What's in here

| Source file (this repo) | Lands at | Notes |
|---|---|---|
| `.chezmoi.toml.tmpl` | `~/.config/chezmoi/chezmoi.toml` | Asks once per machine: work/personal, name, git email. Detects WSL. |
| `.chezmoiignore` | – | Skips files that don't apply to the current OS. |
| `.chezmoiexternal.toml` | `~/.oh-my-zsh` | chezmoi downloads Oh My Zsh and refreshes it weekly. |
| `dot_gitconfig.local.tmpl` | `~/.gitconfig.local` | Name, email and credential helper for this machine. |
| `dot_config/git/ignore` | `~/.config/git/ignore` | Global gitignore (OS/editor clutter). |
| `dot_config/zsh/omz-custom/dotfiles.zsh` | `~/.config/zsh/omz-custom/dotfiles.zsh` | Auto-loaded by Oh My Zsh: `dotpull`, `dotpush`, `dotdiff`, `vscode-save`. |
| `dot_config/powershell/Microsoft.PowerShell_profile.ps1` | `~/.config/powershell/…` | Shared PowerShell profile (same commands as zsh). |
| `run_onchange_after_powershell-profile-loader.ps1.tmpl` | – | Windows only: adds a loader line to your real `$PROFILE`, wherever OneDrive put it. |
| `…/Code/User/settings.json.tmpl` (×3) | VS Code's settings path on each OS | All three render one shared file: `.chezmoitemplates/vscode-settings.json`. |

Files starting with `.` (like `.gitattributes`) and `README.md` are never copied to your home folder.

---

## Before you start

1. **Back up** your current `~/.zshrc`, `~/.gitconfig` and VS Code `settings.json`.
2. **Oh My Zsh custom folder.** chezmoi will fully own `~/.oh-my-zsh`, so anything you've put in
   `~/.oh-my-zsh/custom/` (aliases, themes, plugins) would be removed. Move it now:
   ```sh
   mkdir -p ~/.config/zsh/omz-custom
   cp -R ~/.oh-my-zsh/custom/. ~/.config/zsh/omz-custom/
   ```
   Third-party plugins you cloned there are better re-declared in `.chezmoiexternal.toml`
   (examples are in that file) than committed.
3. **Work laptop check.** Make sure your employer is fine with a personal GitHub repo on the
   device, and that chezmoi runs (some managed machines block unsigned programs in user folders).
   Never commit internal hostnames, proxy URLs or work tokens - use the local override files.

---

## First machine: create the repo

Do this on whichever machine has your "best" current config. A personal macOS or Linux
machine is easiest.

1. **Create an empty private repo** on GitHub named `dotfiles`.

2. **Install chezmoi** (see [Installing chezmoi](#installing-chezmoi)) and set up this starter:
   ```sh
   mkdir -p ~/.local/share/chezmoi
   cp -R /path/to/unzipped/dotfiles/. ~/.local/share/chezmoi/
   chezmoi init      # turns it into a git repo and asks the work/personal, name and email prompts
   ```

3. **Add your existing zsh and git config:**
   ```sh
   chezmoi add ~/.zshrc ~/.gitconfig
   ```

4. **Update `.zshrc`** so Oh My Zsh uses the managed custom folder and doesn't self-update
   (chezmoi does that). Open it with `chezmoi edit ~/.zshrc` and make sure these lines come
   **before** `source $ZSH/oh-my-zsh.sh`:
   ```sh
   export ZSH="$HOME/.oh-my-zsh"
   ZSH_CUSTOM="$HOME/.config/zsh/omz-custom"
   zstyle ':omz:update' mode disabled
   ```
   For anything that differs by OS, prefer runtime checks inside the file
   (`[[ "$OSTYPE" == darwin* ]]`, `[[ -n "$WSL_DISTRO_NAME" ]]`) over making it a template -
   plain files are easier to keep in sync (see [Daily workflow](#daily-workflow)).

5. **Update `.gitconfig`** with `chezmoi edit ~/.gitconfig`:
   - Remove the `[user]` section and any `[credential]` section (they now come from `~/.gitconfig.local`).
   - Add this at the **end**, so per-machine values win:
     ```ini
     [include]
         path = ~/.gitconfig.local
     ```

6. **Seed VS Code settings.** Until this file exists, chezmoi leaves `settings.json` alone
   on every machine:
   ```sh
   # macOS
   cp "$HOME/Library/Application Support/Code/User/settings.json" "$(chezmoi source-path)/.chezmoitemplates/vscode-settings.json"
   # Linux desktop
   cp "$HOME/.config/Code/User/settings.json" "$(chezmoi source-path)/.chezmoitemplates/vscode-settings.json"
   ```
   Then in VS Code, open **Settings Sync** and turn off syncing for **Settings** (keep
   Extensions etc. if you like), so the two tools don't fight over the same file.
   VS Code already understands OS-specific keys such as `terminal.integrated.defaultProfile.windows`,
   so one shared file normally works everywhere.

7. **Preview, apply, push:**
   ```sh
   chezmoi diff          # read this carefully the first time
   chezmoi apply
   chezmoi cd            # opens a shell in the repo
   git remote add origin git@github.com:<you>/dotfiles.git
   git add -A && git commit -m "Initial dotfiles" && git push -u origin main
   exit
   ```

---

## Every other machine

```sh
chezmoi init https://github.com/<you>/dotfiles.git   # or git@github.com:... on personal machines
chezmoi diff                                           # check before overwriting anything
chezmoi apply
```

You'll be asked work/personal, name and email once. Answers are saved locally in
`~/.config/chezmoi/chezmoi.toml`; change them later with `chezmoi init --prompt`.

**Native Windows and WSL on the same laptop are two separate setups.** Run the steps above once
in PowerShell and once inside WSL. Each gets its own copy of the repo and applies what fits.

### Installing chezmoi

| Where | Command |
|---|---|
| macOS | `brew install chezmoi` |
| Arch | `sudo pacman -S chezmoi` |
| Debian / WSL / any Linux (no sudo) | `sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin` |
| Windows, no admin | `iex "&{$(irm 'https://get.chezmoi.io/ps1')} -b '$HOME\.local\bin'"`, then add `%USERPROFILE%\.local\bin` to your **user** PATH. Scoop (`scoop install chezmoi`) also works without admin. |

### GitHub access

- **Personal machines:** SSH key (`git@github.com:<you>/dotfiles.git`).
- **Work machines:** a **fine-grained personal access token**:
  - GitHub → Settings → Developer settings → Fine-grained tokens → *Generate new token*.
  - Repository access: **Only select repositories** → `dotfiles`.
  - Permissions: **Contents: Read and write** (nothing else).
  - Set an expiry and a calendar reminder to rotate it.
  - Clone with the `https://` URL. Git Credential Manager (bundled with Git for Windows) asks for
    it once and stores it in Windows Credential Manager. WSL reuses the same stored token via
    `~/.gitconfig.local`.
  - Alternative: a repo **deploy key** with write access is also scoped to this one repo and
    doesn't expire. It's an SSH key, so it needs port 22 or `ssh.github.com:443` to be reachable.
- Commits from work machines use your work email. To keep this repo's history personal, run
  `chezmoi git -- config user.email you@personal.example` once on each work machine. That
  setting lives only in the local repo.

### Windows notes

- **PowerShell profile + OneDrive:** you don't need to do anything. On apply, chezmoi adds a loader
  line to the real `$PROFILE` for both PowerShell 7 and Windows PowerShell 5.1, using whatever
  Documents path Windows reports (including `OneDrive - <Company>\Documents`).
- If your profile doesn't load, check `Get-ExecutionPolicy -List`. If nothing is set by group policy,
  `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` fixes it without admin.
- If the corporate proxy blocks downloading Oh My Zsh inside WSL, set `HTTPS_PROXY` in
  `~/.zshrc.local` or ask IT to allow `github.com` archive downloads.

---

## Daily workflow

| You want to… | Do this |
|---|---|
| Get the latest from GitHub | `dotpull` (`chezmoi update`) |
| See what would change | `dotdiff` (`chezmoi diff`) |
| Edit a **plain** file (`.zshrc`, profile, `.gitconfig`) | Edit it where it lives, then `chezmoi re-add` |
| Edit a **template** (`.gitconfig.local`, anything ending `.tmpl`) | `chezmoi edit <target>`, e.g. `chezmoi edit ~/.gitconfig.local` - `re-add` skips templates |
| Changed a setting in VS Code's UI | `vscode-save` (zsh) or `Save-VSCodeSettings` (PowerShell) |
| Publish your changes | `dotpush "what changed"` |

If you edit a file in both places, `chezmoi apply` asks before overwriting. `chezmoi merge <file>`
opens a three-way merge.

---

## Adding more files

**The basic move:**
```sh
chezmoi add ~/.npmrc             # plain file
chezmoi add --template ~/.npmrc  # if it needs per-OS or work/personal values
dotpush "Add npmrc"
```

**When a file lives in different places per OS,** add it from each OS once. chezmoi stores each path
separately, and `.chezmoiignore` already skips `AppData/` off Windows and `Library/` off macOS.
If the content should be identical everywhere, copy the VS Code pattern: put the content in
`.chezmoitemplates/<name>` and make each per-OS target a one-line template:
`{{ template "<name>" . }}`.

**To use a file on only some machines,** add a conditional block to `.chezmoiignore`:
```
{{- if ne .machine "work" }}
.config/some-work-tool
{{- end }}
```

### Paths for the tools you mentioned

| Tool | macOS / Linux / WSL | Native Windows | Watch out for |
|---|---|---|---|
| npm | `~/.npmrc` | `~/.npmrc` | Never commit `_authToken`. Write `//registry.npmjs.org/:_authToken=${NPM_TOKEN}` and set `NPM_TOKEN` in your local override file. |
| pip | `~/.config/pip/pip.conf` | `%APPDATA%\pip\pip.ini` | Index URLs with embedded passwords stay local. |
| NuGet | `~/.nuget/NuGet/NuGet.Config` | `%APPDATA%\NuGet\NuGet.Config` | Keep `<packageSourceCredentials>` out. Use the Azure Artifacts credential provider or `dotnet nuget add source` locally. |
| AWS CLI | `~/.aws/config` | `~/.aws/config` | Commit **`config` only** (profiles, regions, SSO settings). **Never** `~/.aws/credentials`. |
| Azure CLI | `~/.azure/config` | `~/.azure/config` | Only `config`. The rest of `~/.azure` is tokens and caches. |
| Terraform CLI | `~/.terraformrc` | `%APPDATA%\terraform.rc` | `credentials` blocks hold API tokens. Run `terraform login`, which stores them separately. |
| SSH | `~/.ssh/config` | `~/.ssh/config` | Config only, never keys. Add with `chezmoi add ~/.ssh/config`, which keeps it `private_`. Work-only hosts go in an `Include`d local file. |
| Windows Terminal | – | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json` | It rewrites the file when you change settings in its UI. Run `chezmoi re-add` afterwards. |
| VS Code keybindings | `…/Code/User/keybindings.json` | `%APPDATA%\Code\User\keybindings.json` | Often differs (Cmd vs Ctrl), so add per OS rather than sharing. |
| tmux | `~/.tmux.conf` or `~/.config/tmux/tmux.conf` | – | – |
| Neovim | `~/.config/nvim/` | `%LOCALAPPDATA%\nvim\` | Add the folder: `chezmoi add ~/.config/nvim`. |

`%APPDATA%` is `AppData\Roaming` and `%LOCALAPPDATA%` is `AppData\Local` under your home
folder. Running `chezmoi add` on the real path handles the naming for you.

### Visual Studio

Visual Studio keeps settings in a private store that it rewrites, so chezmoi can't manage it like
a normal file. Two options:

- Use its built-in sync (sign in with the same Microsoft account). This is the simplest option.
- Use **Tools → Import and Export Settings** to export a `.vssettings` file into a
  `.visualstudio/` folder in this repo. Because the folder starts with `.`, it's tracked but never
  copied anywhere. On another machine, import it the same way.

An `~/.editorconfig` is the cross-editor way to share formatting rules between VS Code and
Visual Studio. Add `root = true` only in the project files where you mean it.

---

## Secrets and local overrides

This repo is designed to hold **no secrets**. `chezmoi add` refuses files that look like they
contain keys or tokens (the `add.secrets = "error"` setting).

Each tool has an uncommitted, per-machine override file. Create these by hand where needed:

| File | Loaded by |
|---|---|
| `~/.zshrc.local` | `dotfiles.zsh` |
| `~/.config/powershell/profile.local.ps1` | the shared PowerShell profile |
| `~/.gitconfig.work` | `~/.gitconfig.local` on work machines |

Tokens should come from environment variables or tool logins (`az login`, `aws sso login`,
`terraform login`, `gh auth login`), not files in this repo. If you later want chezmoi to pull
values from Bitwarden at apply time, it supports that (`bitwarden` template functions) without
ever writing the secret to git.

If something sensitive does get committed, rotate the secret first. Rewriting git history
doesn't help once it has been pushed.
