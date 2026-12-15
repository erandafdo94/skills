<#
.SYNOPSIS
  Manage the skills kept in this repo.

.DESCRIPTION
  skills/<name>/  skills you wrote
  saved/<name>/   skills copied from other people's repos, each with a SOURCE.yml

  Claude Code loads personal skills from ~/.claude/skills, so `link` puts a
  directory junction there for every skill in both folders. Edits made here are
  live straight away, and git tracks them.

.EXAMPLE
  ./scripts/skills.ps1 new pr-summary
      Scaffold a skill of your own, link it and update the README table.

.EXAMPLE
  ./scripts/skills.ps1 add https://github.com/owner/repo/tree/main/skills/some-skill
  ./scripts/skills.ps1 add https://github.com/owner/repo skills/some-skill
      Copy someone else's skill into saved/ and record where it came from.
      Leave the path out to list the skills that repo has. It is not linked
      until you have read it and run `link`.

.EXAMPLE
  ./scripts/skills.ps1 add https://github.com/owner/repo -All
      Save every skill in the repo (or under the given path) with one download.

.EXAMPLE
  ./scripts/skills.ps1 update some-skill    # re-fetch one saved skill (or all, with no name)
  ./scripts/skills.ps1 remove some-skill    # delete a skill and its link
  ./scripts/skills.ps1 link                 # (re)link everything into ~/.claude/skills
  ./scripts/skills.ps1 link tdd,grill-me    # link just these
  ./scripts/skills.ps1 unlink               # remove the junctions this repo made (or: unlink <names>)
  ./scripts/skills.ps1 index                # regenerate the tables in README.md
  ./scripts/skills.ps1 list                 # show skills and whether each is linked
#>
param(
    [Parameter(Position = 0)]
    [ValidateSet('new', 'add', 'update', 'remove', 'link', 'unlink', 'index', 'list')]
    [string]$Command = 'list',

    [Parameter(Position = 1)]
    [string]$Arg,

    [Parameter(Position = 2)]
    [string]$SubPath,

    # Save under a different name than the skill's own (for `add`).
    [string]$As,

    # Save every skill found under the URL/path (for `add`).
    [switch]$All
)

$ErrorActionPreference = 'Stop'

$Root      = Split-Path -Parent $PSScriptRoot
$MineDir   = Join-Path $Root 'skills'
$SavedDir  = Join-Path $Root 'saved'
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

function Read-Source([string]$Dir) {
    $file = Join-Path $Dir 'SOURCE.yml'
    $src = @{}
    if (Test-Path $file) {
        foreach ($line in [IO.File]::ReadAllLines($file)) {
            if ($line -match '^([a-z]+):\s*(.*)$') { $src[$Matches[1]] = $Matches[2].Trim() }
        }
    }
    return $src
}

function Get-Skills {
    foreach ($pair in @(@('mine', $MineDir), @('saved', $SavedDir))) {
        $kind = $pair[0]; $base = $pair[1]
        if (-not (Test-Path $base)) { continue }
        Get-ChildItem $base -Directory | Sort-Object Name | ForEach-Object {
            $file = Join-Path $_.FullName 'SKILL.md'
            if (Test-Path $file) {
                $meta = Read-Frontmatter $file
                [pscustomobject]@{
                    Kind        = $kind
                    Dir         = $_.Name
                    Name        = if ($meta['name']) { $meta['name'] } else { $_.Name }
                    Description = $meta['description']
                    SlashOnly   = $meta['disable-model-invocation'] -eq 'true'
                    Path        = $_.FullName
                    RelPath     = "$(Split-Path $base -Leaf)/$($_.Name)"
                    Source      = if ($kind -eq 'saved') { Read-Source $_.FullName } else { @{} }
                }
            }
        }
    }
}

function Find-Skill([string]$Name) {
    $s = @(Get-Skills | Where-Object { $_.Dir -eq $Name })
    if ($s.Count -eq 0) { throw "No skill called '$Name' in skills/ or saved/." }
    return $s[0]
}

# "a,b c" -> a, b, c. Empty when no names were given.
function Split-Names([string]$Text) {
    if (-not $Text) { return @() }
    return @($Text -split '[,\s]+' | Where-Object { $_ })
}

# Fingerprint of a skill folder's files, ignoring SOURCE.yml, for spotting real changes.
function Get-FolderHash([string]$Dir) {
    $base = (Get-Item -LiteralPath $Dir).FullName
    $sha = [Security.Cryptography.SHA256]::Create()
    $parts = Get-ChildItem -LiteralPath $base -Recurse -File -Force |
        Where-Object { $_.Name -ne 'SOURCE.yml' -and $_.FullName -notmatch '\\\.git\\' } |
        ForEach-Object {
            $rel = $_.FullName.Substring($base.Length).TrimStart('\')
            "$rel=" + [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($_.FullName)))
        } | Sort-Object
    return ($parts -join "`n")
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
    foreach ($base in @($MineDir, $SavedDir)) {
        if ($full.StartsWith($base.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    return $false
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
    foreach ($base in @($MineDir, $SavedDir)) {
        if (Test-Path (Join-Path $base $Name)) { throw "'$Name' already exists in $(Split-Path $base -Leaf)/. Use -As <name> to save it under another name." }
    }
    if (Test-Path (Join-Path $TargetDir $Name)) {
        throw "A skill called '$Name' is already installed in $TargetDir by something else. Use -As <name> to pick another."
    }
}

# Accepts https://github.com/o/r, .../o/r.git, or .../o/r/tree/<ref>/<path>.
function Resolve-SourceUrl([string]$Url, [string]$Path) {
    $repo = $Url; $ref = $null
    if ($Url -match '^(https://github\.com/[^/]+/[^/]+?)(?:\.git)?/(?:tree|blob)/([^/]+)(?:/(.*))?$') {
        $repo = $Matches[1]; $ref = $Matches[2]
        if (-not $Path -and $Matches[3]) { $Path = $Matches[3] }
    }
    if ($Path) { $Path = $Path.Trim('/') -replace '/SKILL\.md$', '' }
    return @{ Repo = $repo.TrimEnd('/'); Ref = $ref; Path = $Path }
}

function Get-Checkout([string]$Repo, [string]$Ref) {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("skills-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $cloneArgs = @('clone', '--quiet', '--depth', '1')
    if ($Ref) { $cloneArgs += @('--branch', $Ref) }
    $cloneArgs += @($Repo, $tmp)
    & git @cloneArgs
    if ($LASTEXITCODE -ne 0) { throw "git clone $Repo failed." }
    $commit = (& git -C $tmp rev-parse HEAD).Trim()
    return @{ Dir = $tmp; Commit = $commit }
}

function Remove-Checkout([string]$Dir) {
    if ($Dir -and (Test-Path $Dir)) {
        # git marks pack files read-only; clear that so the delete succeeds.
        Get-ChildItem $Dir -Recurse -Force -File | ForEach-Object { $_.IsReadOnly = $false }
        Remove-Item $Dir -Recurse -Force
    }
}

function Find-SkillFolders([string]$Dir) {
    Get-ChildItem $Dir -Recurse -Filter SKILL.md -File |
        Where-Object { $_.FullName -notmatch '\\\.git\\' } |
        ForEach-Object { $_.Directory.FullName.Substring($Dir.Length).TrimStart('\') -replace '\\', '/' }
}

function Copy-SkillFolder([string]$From, [string]$To) {
    New-Item -ItemType Directory -Path $To -Force | Out-Null
    Get-ChildItem $From -Force | Where-Object { $_.Name -ne '.git' } |
        Copy-Item -Destination $To -Recurse -Force
}

function Write-Source([string]$Dir, [hashtable]$Src, [string]$Commit, [string]$Saved) {
    $lines = @(
        "# Where this skill came from. Used by ``./scripts/skills.ps1 update``."
        "repo: $($Src.Repo)"
        "path: $($Src.Path)"
        "ref: $($Src.Ref)"
        "commit: $Commit"
        "saved: $Saved"
        "updated: $(Get-Date -Format 'yyyy-MM-dd')"
    )
    [IO.File]::WriteAllText((Join-Path $Dir 'SOURCE.yml'), (($lines -join "`n") + "`n"), $Utf8)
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
    $skills = @(Get-Skills)
    $mine   = @($skills | Where-Object { $_.Kind -eq 'mine' })
    $saved  = @($skills | Where-Object { $_.Kind -eq 'saved' })
    $out = New-Object System.Collections.Generic.List[string]

    $out.Add('### Mine'); $out.Add('')
    if ($mine.Count -eq 0) {
        $out.Add('_None yet. Run `./scripts/skills.ps1 new <name>` to add one._')
    } else {
        $out.Add('| Skill | What it does |'); $out.Add('|---|---|')
        foreach ($s in $mine) { $out.Add("| [``$($s.Name)``]($($s.RelPath)/SKILL.md) | $(Format-Desc $s) |") }
    }

    $out.Add(''); $out.Add('### Saved from others'); $out.Add('')
    if ($saved.Count -eq 0) {
        $out.Add('_None yet. Run `./scripts/skills.ps1 add <github-url>` to save one._')
    } else {
        $out.Add('| Skill | What it does | Source |'); $out.Add('|---|---|---|')
        foreach ($s in $saved) {
            $repo = $s.Source['repo']
            $label = if ($repo) { ($repo -replace '^https?://(www\.)?github\.com/', '') -replace '\.git$', '' } else { 'unknown' }
            $link = if ($repo) { "[$label]($repo)" } else { $label }
            $out.Add("| [``$($s.Name)``]($($s.RelPath)/SKILL.md) | $(Format-Desc $s) | $link |")
        }
    }
    $table = $out -join "`n"

    $text  = [IO.File]::ReadAllText($Readme) -replace "`r`n", "`n"
    $start = '<!-- skills:start -->'
    $end   = '<!-- skills:end -->'
    $a = $text.IndexOf($start); $b = $text.IndexOf($end)
    if ($a -lt 0 -or $b -lt $a) { throw "README.md is missing the $start / $end markers." }
    $text = $text.Substring(0, $a + $start.Length) + "`n" + $table + "`n" + $text.Substring($b)
    [IO.File]::WriteAllText($Readme, $text, $Utf8)
    Write-Host "README.md updated: $($mine.Count) of yours, $($saved.Count) saved."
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

# Copies one skill folder from a checkout into saved/. Returns the saved name, or nothing if skipped.
function Save-Skill([string]$From, [string]$Path, [hashtable]$Src, [string]$Commit, [string]$AsName, [bool]$Strict) {
    $meta = Read-Frontmatter (Join-Path $From 'SKILL.md')
    $own  = $meta['name']
    $name = if ($AsName) { $AsName } elseif ($own -and $own -match $NameRule) { $own } else { Split-Path $From -Leaf }
    try { Assert-NameFree $name } catch {
        if ($Strict) { throw }
        Write-Warning "skipped $Path : $($_.Exception.Message)"
        return
    }
    if ($own -and $own -ne $name) {
        Write-Warning "$Path calls itself '$own' in its frontmatter but is saved as '$name'; Claude Code may list it as '$own'."
    }
    $dest = Join-Path $SavedDir $name
    Copy-SkillFolder $From $dest
    Write-Source $dest @{ Repo = $Src.Repo; Ref = $Src.Ref; Path = $Path } $Commit (Get-Date -Format 'yyyy-MM-dd')
    Write-Host "saved  $Path -> saved/$name"
    return $name
}

function Invoke-Add {
    if (-not $Arg) { throw 'Usage: ./scripts/skills.ps1 add <git-or-github-url> [path-in-repo] [-As <name>] [-All]' }
    $src = Resolve-SourceUrl $Arg $SubPath
    $co = Get-Checkout $src.Repo $src.Ref
    $saved = @()
    try {
        $base = if ($src.Path) { Join-Path $co.Dir ($src.Path -replace '/', '\') } else { $co.Dir }
        if (-not (Test-Path $base)) { throw "$($src.Repo) has no folder '$($src.Path)'." }

        if (Test-Path (Join-Path $base 'SKILL.md')) {
            $saved += Save-Skill $base $src.Path $src $co.Commit $As $true
        } else {
            $found = @(Find-SkillFolders $base)
            if ($found.Count -eq 0) { throw "No SKILL.md found in $($src.Repo) $($src.Path)." }
            $prefix = if ($src.Path) { "$($src.Path)/" } else { '' }
            if (-not $All) {
                Write-Host "That location has no SKILL.md of its own. Skills found there:"
                $found | ForEach-Object { Write-Host "  $prefix$_" }
                Write-Host "`nSave one with:   ./scripts/skills.ps1 add $($src.Repo) <path>"
                Write-Host "Save them all:   ./scripts/skills.ps1 add $Arg $SubPath -All"
                return
            }
            if ($As) { throw '-As names a single skill; it does not work with -All.' }
            foreach ($rel in $found) {
                $saved += Save-Skill (Join-Path $base ($rel -replace '/', '\')) "$prefix$rel" $src $co.Commit $null $false
            }
        }
    } finally {
        Remove-Checkout $co.Dir
    }
    $saved = @($saved | Where-Object { $_ })
    if ($saved.Count) {
        Write-Host "`nSaved $($saved.Count) skill(s) from $($src.Repo) at commit $($co.Commit.Substring(0, 7))."
        Write-Host "None are linked yet: read them first, since a skill is instructions Claude will follow."
        Write-Host "Then link the ones you want:  ./scripts/skills.ps1 link name1,name2   (or link with no names for all)"
    }
    Invoke-Index
}

function Invoke-Update {
    $targets = if ($Arg) { @(Split-Names $Arg | ForEach-Object { Find-Skill $_ }) } else { @(Get-Skills | Where-Object { $_.Kind -eq 'saved' }) }
    foreach ($s in $targets) {
        if ($s.Kind -ne 'saved') { throw "$($s.Dir) is one of yours; only saved skills can be updated." }
        if (-not $s.Source['repo']) { Write-Warning "saved/$($s.Dir) has no repo in SOURCE.yml; skipped." }
    }

    # One download per source repo and ref, however many skills come from it.
    $groups = $targets | Where-Object { $_.Source['repo'] } | Group-Object { "$($_.Source['repo'])|$($_.Source['ref'])" }
    $changed = 0
    foreach ($g in $groups) {
        $first = $g.Group[0].Source
        $co = Get-Checkout $first['repo'] $first['ref']
        try {
            foreach ($s in $g.Group) {
                $old = $s.Source
                $src = @{ Repo = $old['repo']; Path = $old['path']; Ref = $old['ref'] }
                $from = if ($src.Path) { Join-Path $co.Dir ($src.Path -replace '/', '\') } else { $co.Dir }
                if (-not (Test-Path (Join-Path $from 'SKILL.md'))) {
                    Write-Warning "$($src.Repo) no longer has a SKILL.md at '$($src.Path)'; left saved/$($s.Dir) as it is."
                    continue
                }
                # Compare files, not commits, so unrelated commits upstream don't touch this skill.
                if ((Get-FolderHash $from) -eq (Get-FolderHash $s.Path)) {
                    Write-Host "up to date  $($s.Dir)"
                    continue
                }
                # Replace the contents, keeping the folder itself so the junction stays valid.
                Get-ChildItem $s.Path -Force | Remove-Item -Recurse -Force
                Copy-SkillFolder $from $s.Path
                Write-Source $s.Path $src $co.Commit $old['saved']
                Write-Host "updated     $($s.Dir)"
                $changed++
            }
        } finally {
            Remove-Checkout $co.Dir
        }
    }
    if ($changed) { Write-Host "`n$changed skill(s) changed. Linked ones are live now: review with git diff, undo with git checkout saved/<name>." }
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
        '{0,-6} {1,-34} {2}' -f $s.Kind, $s.Name, $state
    }
}

switch ($Command) {
    'new'    { Invoke-New }
    'add'    { Invoke-Add }
    'update' { Invoke-Update }
    'remove' { Invoke-Remove }
    'link'   { Invoke-Link }
    'unlink' { Invoke-Unlink }
    'index'  { Invoke-Index }
    'list'   { Invoke-List }
}
