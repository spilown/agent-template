# Windows counterpart of install.sh. Installs the rule set:
#   1. copies AGENTS.md (and the tool's entry file) into each agent's global config folder
#   2. with a profile: installs the hc templates that profile may use and removes the others
#
#   ./install.ps1 [work|personal|generic] [-Force] [-WhatIf]
#
#   (no profile)   rules only; hc templates are left as they are
#   -Force         overwrite differing files after backing them up (*.bak-<timestamp>)
#   -WhatIf        show what would happen without writing anything
#
# A tool whose config folder does not exist is treated as not installed and skipped.
# Only hc templates that came from this set (marked in their description) are ever
# refreshed without -Force or removed; other files are never touched without -Force.

[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('work', 'personal', 'generic')]
    [Parameter(Position = 0)]
    [string]$ProfileName,
    [switch]$Force
)

# Which tools each profile may use. A template's tool is the first word of its command.
$toolsFor = @{
    work     = @('claude', 'codex')
    generic  = @('claude', 'codex')
    personal = @('agy')
}

$src = $PSScriptRoot
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$marker = '(agent-template)'
$script:written = 0; $script:same = 0; $script:removed = 0; $script:skipped = @()

function Test-OwnTemplate([string]$Path) {
    [bool](Select-String -Path $Path -Pattern '^description:.*\(agent-template\)' -Quiet)
}

function Get-TemplateTool([string]$Path) {
    $line = Select-String -Path $Path -Pattern '^command:\s*(\S+)' | Select-Object -First 1
    if ($line) { $line.Matches[0].Groups[1].Value }
}

# Copy one file, honoring -Force / -WhatIf. Updates the counters.
function Copy-SetFile([string]$From, [string]$To, [string]$Label) {
    if (Test-Path $To) {
        if ((Get-FileHash $From).Hash -eq (Get-FileHash $To).Hash) { $script:same++; return }
        if (-not (Test-OwnTemplate $To)) {
            if (-not $Force) { $script:skipped += $Label; return }
            if ($PSCmdlet.ShouldProcess($To, 'Back up before overwrite')) { Copy-Item $To "$To.bak-$stamp" }
        }
    }
    if ($PSCmdlet.ShouldProcess($To, 'Write')) {
        New-Item -ItemType Directory -Force (Split-Path $To) | Out-Null
        Copy-Item $From $To -Force
    }
    $script:written++
}

function Write-Report([string]$Name, [string]$Dir) {
    Write-Host "[$Name] written $script:written, unchanged $script:same, removed $script:removed, skipped $($script:skipped.Count)"
    foreach ($label in $script:skipped) { Write-Host "    exists with different content: $(Join-Path $Dir $label)" }
    $script:written = 0; $script:same = 0; $script:removed = 0; $script:skipped = @()
}

function Install-Rules([string]$Name, [string]$Dir, [string[]]$Entry = @()) {
    if (-not (Test-Path $Dir)) { Write-Host "[$Name] $Dir not found - skipped"; return }
    foreach ($rel in @('AGENTS.md') + $Entry) {
        Copy-SetFile (Join-Path $src $rel) (Join-Path $Dir $rel) $rel
    }
    Write-Report $Name $Dir
}

function Install-HcTemplates {
    $hcDir = Join-Path $env:APPDATA 'herdr-core'
    if (-not (Test-Path $hcDir)) { Write-Host "[hc templates] $hcDir not found - skipped"; return }
    if (-not $ProfileName) { Write-Host '[hc templates] no profile given - left as they are'; return }
    $allowed = $toolsFor[$ProfileName]
    $tplDir = Join-Path $hcDir 'templates'
    # Remove this set's templates whose tool the profile may not use.
    foreach ($old in @(Get-ChildItem $tplDir -Filter *.md -File -ErrorAction SilentlyContinue)) {
        if (-not (Test-OwnTemplate $old.FullName)) { continue }
        $inSet = Test-Path (Join-Path $src "hc-templates\$($old.Name)")
        if (($allowed -notcontains (Get-TemplateTool $old.FullName)) -or -not $inSet) {
            if ($PSCmdlet.ShouldProcess($old.FullName, 'Remove')) { Remove-Item $old.FullName }
            $script:removed++
        }
    }
    foreach ($from in Get-ChildItem (Join-Path $src 'hc-templates') -Filter *.md -File) {
        if ($allowed -notcontains (Get-TemplateTool $from.FullName)) { continue }
        Copy-SetFile $from.FullName (Join-Path $tplDir $from.Name) "templates\$($from.Name)"
    }
    $profileFile = Join-Path $hcDir 'agent-profile'
    if ($PSCmdlet.ShouldProcess($profileFile, "Record profile '$ProfileName'")) {
        Set-Content -Path $profileFile -Value $ProfileName -Encoding ascii
    }
    Write-Report "hc templates: $ProfileName" $hcDir
}

Install-Rules 'Claude Code' (Join-Path $HOME '.claude') @('CLAUDE.md')
Install-Rules 'Codex' (Join-Path $HOME '.codex')
Install-Rules 'opencode' (Join-Path $HOME '.config\opencode')
Install-Rules 'Gemini' (Join-Path $HOME '.gemini') @('GEMINI.md')
Install-HcTemplates
