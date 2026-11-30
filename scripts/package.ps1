<#
.SYNOPSIS
  Validates the skill and builds the Agensi upload zip (SKILL.md at the zip root).

.DESCRIPTION
  Fails, and builds nothing, if:
    - SKILL.md frontmatter is missing or invalid (name, description)
    - a relative Markdown link points at a file that doesn't exist
    - an author TODO marker is still present (the agent reads raw text, comments included)
    - the zip would exceed Agensi's 50 MB limit
  Files and folders whose names start with "_" are author-only and are never packaged.

.EXAMPLE
  ./scripts/package.ps1 -Version 0.1.0
  ./scripts/package.ps1 -Version 0.1.0 -AllowTodo   # local preview only; never upload this build
#>
param(
    [Parameter(Mandatory)] [ValidatePattern('^\d+\.\d+\.\d+$')] [string] $Version,
    [switch] $AllowTodo
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$skillDir = Join-Path $repo 'skill'
$distDir = Join-Path $repo 'dist'
$maxBytes = 50MB
$errors = [System.Collections.Generic.List[string]]::new()

# --- files to ship -------------------------------------------------------------------------------
$files = Get-ChildItem $skillDir -Recurse -File | Where-Object {
    $rel = $_.FullName.Substring($skillDir.Length + 1)
    -not ($rel -split '[\\/]' | Where-Object { $_.StartsWith('_') })
}

# --- frontmatter ---------------------------------------------------------------------------------
$skillMd = Join-Path $skillDir 'SKILL.md'
if (-not (Test-Path $skillMd)) { throw "skill/SKILL.md not found." }
$text = Get-Content $skillMd -Raw
if ($text -notmatch '(?s)\A---\r?\n(.*?)\r?\n---\r?\n') {
    $errors.Add('SKILL.md must start with a --- frontmatter block.')
} else {
    $front = $Matches[1]
    $name = if ($front -match '(?m)^name:\s*(.+?)\s*$') { $Matches[1] } else { $null }
    $desc = if ($front -match '(?m)^description:\s*(.+?)\s*$') { $Matches[1] } else { $null }

    if (-not $name) { $errors.Add('Frontmatter is missing "name".') }
    elseif ($name -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$' -or $name.Length -gt 64) {
        $errors.Add("name '$name' must be lowercase letters, digits and single hyphens, max 64 chars.")
    }

    if (-not $desc) { $errors.Add('Frontmatter is missing "description".') }
    elseif ($desc.Length -gt 1024) { $errors.Add("description is $($desc.Length) chars; max 1024.") }
    elseif ($desc -match '[<>]') { $errors.Add('description must not contain < or >.') }
}

# --- links and TODO markers ----------------------------------------------------------------------
foreach ($f in $files | Where-Object Extension -eq '.md') {
    $content = Get-Content $f.FullName -Raw
    $rel = $f.FullName.Substring($skillDir.Length + 1)

    foreach ($m in [regex]::Matches($content, '\]\(([^)#\s]+)(#[^)]*)?\)')) {
        $target = $m.Groups[1].Value
        if ($target -match '^[a-z]+:') { continue }               # http:, https:, mailto:
        $resolved = Join-Path $f.DirectoryName $target
        if (-not (Test-Path $resolved)) { $errors.Add("${rel}: broken link -> $target") }
    }

    if (-not $AllowTodo -and $content -match 'TODO \(author\)') {
        $errors.Add("${rel}: still contains an author TODO.")
    }
}

if ($errors.Count) {
    $errors | ForEach-Object { Write-Host "ERROR: $_" -ForegroundColor Red }
    throw "Validation failed ($($errors.Count) problem(s)); nothing was built."
}

# --- build ---------------------------------------------------------------------------------------
New-Item -ItemType Directory -Force $distDir | Out-Null
$suffix = if ($AllowTodo) { '-PREVIEW' } else { '' }
$zip = Join-Path $distDir "$name-$Version$suffix.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }

Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::Open($zip, 'Create')
try {
    foreach ($f in $files) {
        $entry = $f.FullName.Substring($skillDir.Length + 1).Replace('\', '/')
        [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, $f.FullName, $entry, [System.IO.Compression.CompressionLevel]::Optimal)
    }
} finally {
    $archive.Dispose()
}

$size = (Get-Item $zip).Length
if ($size -gt $maxBytes) {
    Remove-Item $zip -Force
    throw "Zip is $([math]::Round($size / 1MB, 1)) MB; Agensi's limit is 50 MB."
}

Write-Host "Built $zip ($([math]::Round($size / 1KB, 1)) KB, $($files.Count) files)" -ForegroundColor Green
if ($AllowTodo) { Write-Host 'PREVIEW build: contains author TODOs. Do not upload.' -ForegroundColor Yellow }
