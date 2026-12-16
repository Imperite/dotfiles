# Shared PowerShell profile - managed by chezmoi.
#
# macOS/Linux: this file IS your $PROFILE.
# Windows:     your real $PROFILE (in your possibly OneDrive-redirected Documents folder)
#              contains a one-line loader for this file, added by chezmoi.
#
# Edit it anywhere, then capture the change with: chezmoi re-add

# Windows PowerShell 5.1 has no $IsWindows/$IsMacOS variables, so work them out once.
$script:OnWindows = ($PSVersionTable.PSEdition -eq 'Desktop') -or $IsWindows

# --- dotfiles shortcuts --------------------------------------------------------

function dotpull { chezmoi update }
function dotdiff { chezmoi diff }

function dotpush {
    param([string]$Message = "Update dotfiles from $([Environment]::MachineName)")
    chezmoi git -- add -A
    if ($LASTEXITCODE -eq 0) { chezmoi git -- commit -m $Message }
    if ($LASTEXITCODE -eq 0) { chezmoi git -- push }
}

# Copy this machine's live VS Code settings.json back into the repo.
function Save-VSCodeSettings {
    $live = if ($script:OnWindows) {
        Join-Path $env:APPDATA 'Code\User\settings.json'
    } elseif ($IsMacOS) {
        Join-Path $HOME 'Library/Application Support/Code/User/settings.json'
    } else {
        Join-Path $HOME '.config/Code/User/settings.json'
    }
    $dest = Join-Path (chezmoi source-path) '.chezmoitemplates/vscode-settings.json'
    Copy-Item -LiteralPath $live -Destination $dest -Force
    chezmoi git -- diff --stat
}

# --- prompt ----------------------------------------------------------------------
# If you install Starship (works in both zsh and PowerShell), this picks it up.
if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (& starship init powershell)
    
    function Invoke-Starship-TransientFunction {
        &starship module character
    }
    
    Enable-TransientPrompt
}

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# --- machine-local overrides (never committed) -------------------------------------
$localProfile = Join-Path $HOME '.config/powershell/profile.local.ps1'
if (Test-Path -LiteralPath $localProfile) { . $localProfile }
