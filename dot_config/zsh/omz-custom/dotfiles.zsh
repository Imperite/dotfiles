# Loaded automatically by Oh My Zsh (every *.zsh file in $ZSH_CUSTOM is sourced).
# Managed by chezmoi - edit it anywhere, then capture the change with: chezmoi re-add

# --- dotfiles shortcuts --------------------------------------------------------

# Pull the latest dotfiles from GitHub and apply them.
alias dotpull='chezmoi update'

# Show what `chezmoi apply` would change on this machine.
alias dotdiff='chezmoi diff'

# Commit and push everything in the dotfiles repo: dotpush "message"
dotpush() {
  chezmoi git -- add -A &&
    chezmoi git -- commit -m "${1:-Update dotfiles from $(hostname)}" &&
    chezmoi git -- push
}

# Copy this machine's live VS Code settings.json back into the repo.
# (VS Code rewrites settings.json whenever you change a setting in its UI.)
vscode-save() {
  if [[ -n "$WSL_DISTRO_NAME" ]]; then
    echo "In WSL, VS Code settings live on the Windows side - run Save-VSCodeSettings in PowerShell." >&2
    return 1
  fi
  local live
  case "$OSTYPE" in
    darwin*) live="$HOME/Library/Application Support/Code/User/settings.json" ;;
    *)       live="$HOME/.config/Code/User/settings.json" ;;
  esac
  cp "$live" "$(chezmoi source-path)/.chezmoitemplates/vscode-settings.json" &&
    chezmoi git -- diff --stat
}

# --- machine-local overrides (never committed) --------------------------------
# Anything specific to one machine - work proxies, internal aliases, tokens loaded
# from a password manager - goes in ~/.zshrc.local.
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
