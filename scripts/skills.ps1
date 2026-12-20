<#
.SYNOPSIS
  Manage personal skills in this repo on Windows. External skills are bookmarked in README.md.
#>
param(
    [Parameter(Position = 0)]
    [ValidateSet('new', 'remove', 'link', 'unlink', 'index', 'list')]
    [string]$Command = 'list',

    [Parameter(Position = 1)]
    [string]$Arg
)

$ErrorActionPreference = 'Stop'

$Root      = Split-Path -Parent $PSScriptRoot
$MineDir   = Join-Path $Root 'skills'
$Template  = Join-Path $Root 'templates\SKILL.md'
$Readme    = Join-Path $Root 'README.md'
$ConfigDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$TargetDir = Join-Path $ConfigDir 'skills'
$Utf8      = New-Object System.Text.UTF8Encoding $false
$NameRule  = '^[a-z0-9]+(-[a-z0-9]+)*$'

# ---------------------------------------------------------------- helpers

function Read-Frontmatter([string]$Path) {
    $lines = [IO.File]::ReadAllLines($Path)
    $meta = @{}
    if ($lines.Count -eq 0 -or $lines[0].Trim() -ne '---') { return $meta }
    $i = 1
    while ($i -lt $lines.Count -and $lines[$i].Trim() -ne '---') {
        if ($lines[$i] -match '^([A-Za-z0-9_-]+):\s*(.*)$') {
            $key = $Matches[1]; $value = $Matches[2].Trim()
            if ($value -match '^[>|][-+]?$') {
                # Folded or literal block: gather the indented lines that follow.
                $parts = @()
                while ($i + 1 -lt $lines.Count -and $lines[$i + 1] -match '^\s+\S') {
                    $i++; $parts += $lines[$i].Trim()
                }
                $value = $parts -join ' '
            }
            $meta[$key] = $value.Trim('"', "'")
        }
        $i++
    }
    return $meta
}

function Get-Skills {
    Get-ChildItem $MineDir -Directory | Sort-Object Name | ForEach-Object {
        $file = Join-Path $_.FullName 'SKILL.md'
        if (Test-Path $file) {
            $meta = Read-Frontmatter $file
            [pscustomobject]@{
                Dir         = $_.Name
                Name        = if ($meta['name']) { $meta['name'] } else { $_.Name }
                Description = $meta['description']
                SlashOnly   = $meta['disable-model-invocation'] -eq 'true'
                Path        = $_.FullName
                RelPath     = "skills/$($_.Name)"
            }
        }
    }
}

function Find-Skill([string]$Name) {
    $s = @(Get-Skills | Where-Object { $_.Dir -eq $Name })
    if ($s.Count -eq 0) { throw "No skill called '$Name' in skills/." }
    return $s[0]
}

# "a,b c" -> a, b, c. Empty when no names were given.
function Split-Names([string]$Text) {
    if (-not $Text) { return @() }
    return @($Text -split '[,\s]+' | Where-Object { $_ })
}

function Get-LinkTarget($Item) {
    if ($Item.LinkType -ne 'Junction' -and $Item.LinkType -ne 'SymbolicLink') { return $null }
    return @($Item.Target)[0]
}

function Test-SamePath([string]$A, [string]$B) {
    if (-not $A -or -not $B) { return $false }
    return [IO.Path]::GetFullPath($A).TrimEnd('\') -ieq [IO.Path]::GetFullPath($B).TrimEnd('\')
}

function Test-InRepo([string]$Path) {
    $full = [IO.Path]::GetFullPath($Path)
    return $full.StartsWith($MineDir.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)
}

function Remove-Junction([string]$Path) {
    # Deletes only the link, never the folder it points at.
    [IO.Directory]::Delete($Path, $false)
}

function Get-RepoLinks {
    if (-not (Test-Path $TargetDir)) { return @() }
    Get-ChildItem $TargetDir -Force -Directory | Where-Object {
        $t = Get-LinkTarget $_
        $t -and (Test-InRepo $t)
    }
}

function Assert-NameFree([string]$Name) {
    if ($Name -notmatch $NameRule -or $Name.Length -gt 64) {
        throw "Skill names are lowercase letters, digits and single hyphens, up to 64 characters: '$Name' is not. Use -As <name> to pick another."
    }
    if (Test-Path (Join-Path $MineDir $Name)) { throw "'$Name' already exists in skills/." }
    if (Test-Path (Join-Path $TargetDir $Name)) {
        throw "A skill called '$Name' is already installed in $TargetDir by something else. Use -As <name> to pick another."
    }
}

# ---------------------------------------------------------------- commands

function Invoke-Link {
    if (-not (Test-Path $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }

    # Drop junctions left behind by skills that were renamed or deleted here.
    foreach ($link in Get-RepoLinks) {
        if (-not (Test-Path (Get-LinkTarget $link))) {
            Remove-Junction $link.FullName
            Write-Host "removed stale link  $($link.Name)"
        }
    }

    $names = Split-Names $Arg
    $skills = if ($names.Count) { @($names | ForEach-Object { Find-Skill $_ }) } else { @(Get-Skills) }
    foreach ($skill in $skills) {
        $dest = Join-Path $TargetDir $skill.Dir
        if (Test-Path $dest) {
            $existing = Get-Item $dest -Force
            if (Test-SamePath (Get-LinkTarget $existing) $skill.Path) {
                Write-Host "linked              $($skill.RelPath)"
            } else {
                Write-Warning "$dest already exists and is not this repo's skill; skipped $($skill.RelPath). Rename one of them."
            }
            continue
        }
        New-Item -ItemType Junction -Path $dest -Target $skill.Path | Out-Null
        Write-Host "linked (new)        $($skill.RelPath)"
    }
}

function Invoke-Unlink {
    $names = Split-Names $Arg
    foreach ($link in Get-RepoLinks) {
        if ($names.Count -and $names -notcontains $link.Name) { continue }
        Remove-Junction $link.FullName
        Write-Host "unlinked  $($link.Name)"
    }
}

function Format-Desc($s) {
    $d = if ($s.Description) { $s.Description } else { '_no description_' }
    $d = $d -replace '\|', '\|'
    if ($s.SlashOnly) { $d = "**Slash only.** $d" }
    return $d
}

function Invoke-Index {
    $mine = @(Get-Skills)
    $out = New-Object System.Collections.Generic.List[string]

    $out.Add('### Mine'); $out.Add('')
    if ($mine.Count -eq 0) {
        $out.Add('_None yet. Run `./scripts/skills.ps1 new <name>` to add one._')
    } else {
        $out.Add('| Skill | What it does |'); $out.Add('|---|---|')
        foreach ($s in $mine) { $out.Add("| [``$($s.Name)``]($($s.RelPath)/SKILL.md) | $(Format-Desc $s) |") }
    }

    $table = $out -join "`n"

    $text  = [IO.File]::ReadAllText($Readme) -replace "`r`n", "`n"
    $start = '<!-- skills:start -->'
    $end   = '<!-- skills:end -->'
    $a = $text.IndexOf($start); $b = $text.IndexOf($end)
    if ($a -lt 0 -or $b -lt $a) { throw "README.md is missing the $start / $end markers." }
    $text = $text.Substring(0, $a + $start.Length) + "`n" + $table + "`n" + $text.Substring($b)
    [IO.File]::WriteAllText($Readme, $text, $Utf8)
    Write-Host "README.md updated: $($mine.Count) personal skill(s)."
}

function Invoke-New {
    if (-not $Arg) { throw 'Usage: ./scripts/skills.ps1 new <name>' }
    Assert-NameFree $Arg
    $dir = Join-Path $MineDir $Arg
    New-Item -ItemType Directory -Path $dir | Out-Null
    $title = (Get-Culture).TextInfo.ToTitleCase(($Arg -replace '-', ' '))
    $body  = [IO.File]::ReadAllText($Template).Replace('{{name}}', $Arg).Replace('{{title}}', $title)
    [IO.File]::WriteAllText((Join-Path $dir 'SKILL.md'), $body, $Utf8)
    Write-Host "created skills/$Arg/SKILL.md"
    Invoke-Link
    Invoke-Index
}

function Invoke-Remove {
    if (-not $Arg) { throw 'Usage: ./scripts/skills.ps1 remove <name>' }
    $s = Find-Skill $Arg
    Remove-Item $s.Path -Recurse -Force
    Write-Host "deleted $($s.RelPath)"
    Invoke-Link
    Invoke-Index
}

function Invoke-List {
    $skills = @(Get-Skills)
    if ($skills.Count -eq 0) { Write-Host 'No skills yet.'; return }
    foreach ($s in $skills) {
        $dest = Join-Path $TargetDir $s.Dir
        $state = if ((Test-Path $dest) -and (Test-SamePath (Get-LinkTarget (Get-Item $dest -Force)) $s.Path)) { 'linked' } else { 'NOT LINKED' }
        '{0,-34} {1}' -f $s.Name, $state
    }
}

switch ($Command) {
    'new'    { Invoke-New }
    'remove' { Invoke-Remove }
    'link'   { Invoke-Link }
    'unlink' { Invoke-Unlink }
    'index'  { Invoke-Index }
    'list'   { Invoke-List }
}
