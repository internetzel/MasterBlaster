<#
.SYNOPSIS
Builds a portable Windows x64 release folder for MasterBlaster 2006.

.DESCRIPTION
Uses the BlitzMax NG build tool supplied by the caller and copies the game
resources and PDF manuals alongside the executable in build\MasterBlaster
2006. Generates a temporary multi-size Windows icon from the project PNG for
embedding in the executable.

.PARAMETER BmkPath
Path to the BlitzMax NG build tool (bmk.exe).
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$BmkPath
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$BuildDir = Join-Path $ScriptDir "build"
$OutputDir = Join-Path $BuildDir "MasterBlaster 2006"
$ExecutablePath = Join-Path $OutputDir "MasterBlaster 2006.exe"
$SourceDir = Join-Path $ScriptDir "source"
$IconPngPath = Join-Path $ScriptDir "masterblaster2006.png"
$SourceIconPath = Join-Path $SourceDir "main.ico"
$ManualDir = Join-Path $ScriptDir "oldmanual"
$ResourceDirs = @("data", "font", "gfx", "config", "music", "sfx", "player", "video")

function New-WindowsIcon {
    param(
        [string]$ImagePath,
        [string]$IconPath
    )

    Add-Type -AssemblyName System.Drawing
    $SourceImage = [System.Drawing.Image]::FromFile($ImagePath)
    try {
        $Sizes = @(16, 32, 48, 64, 128, 256)
        $Frames = New-Object 'System.Collections.Generic.List[byte[]]'
        foreach ($Size in $Sizes) {
            $Bitmap = [System.Drawing.Bitmap]::new(
                $Size,
                $Size,
                [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
            )
            try {
                $Graphics = [System.Drawing.Graphics]::FromImage($Bitmap)
                try {
                    $Graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                    $Graphics.DrawImage($SourceImage, 0, 0, $Size, $Size)
                    $PngStream = [System.IO.MemoryStream]::new()
                    try {
                        $Bitmap.Save($PngStream, [System.Drawing.Imaging.ImageFormat]::Png)
                        $Frames.Add([byte[]]$PngStream.ToArray())
                    }
                    finally {
                        $PngStream.Dispose()
                    }
                }
                finally {
                    $Graphics.Dispose()
                }
            }
            finally {
                $Bitmap.Dispose()
            }
        }

        $IconStream = [System.IO.MemoryStream]::new()
        $Writer = [System.IO.BinaryWriter]::new($IconStream)
        try {
            $Writer.Write([UInt16]0)
            $Writer.Write([UInt16]1)
            $Writer.Write([UInt16]$Frames.Count)

            $Offset = 6 + (16 * $Frames.Count)
            foreach ($Frame in $Frames) {
                $Size = $Sizes[$Frames.IndexOf($Frame)]
                $EntrySize = if ($Size -eq 256) { 0 } else { $Size }
                $Writer.Write([byte]$EntrySize)
                $Writer.Write([byte]$EntrySize)
                $Writer.Write([byte]0)
                $Writer.Write([byte]0)
                $Writer.Write([UInt16]1)
                $Writer.Write([UInt16]32)
                $Writer.Write([UInt32]$Frame.Length)
                $Writer.Write([UInt32]$Offset)
                $Offset += $Frame.Length
            }

            foreach ($Frame in $Frames) {
                $Writer.Write($Frame)
            }

            [System.IO.File]::WriteAllBytes($IconPath, $IconStream.ToArray())
        }
        finally {
            $Writer.Dispose()
            $IconStream.Dispose()
        }
    }
    finally {
        $SourceImage.Dispose()
    }
}

if (-not (Test-Path -LiteralPath $BmkPath -PathType Leaf)) {
    Write-Error "BlitzMax NG build tool (bmk) not found: $BmkPath"
    exit 1
}

if (-not (Test-Path -LiteralPath $SourceDir -PathType Container)) {
    Write-Error "Source directory not found: $SourceDir"
    exit 1
}

Write-Host "Using bmk: $BmkPath"

if (-not (Test-Path -LiteralPath $IconPngPath -PathType Leaf)) {
    Write-Error "Icon source not found: $IconPngPath"
    exit 1
}

if (-not (Test-Path -LiteralPath $ManualDir -PathType Container)) {
    Write-Error "Manual directory not found: $ManualDir"
    exit 1
}
$ManualFiles = @(Get-ChildItem -LiteralPath $ManualDir -Filter "*.pdf" -File)
if ($ManualFiles.Count -eq 0) {
    Write-Error "No PDF manuals found in: $ManualDir"
    exit 1
}

if (Test-Path -LiteralPath $OutputDir) {
    Remove-Item -LiteralPath $OutputDir -Recurse -Force
}
New-Item -ItemType Directory -Path $OutputDir | Out-Null

Write-Host ""
Write-Host "=== Building game (Windows x64, release) ==="
try {
    New-WindowsIcon -ImagePath $IconPngPath -IconPath $SourceIconPath
    Write-Host "  Regenerated and embedding icon from masterblaster2006.png"

    Push-Location $SourceDir
    try {
        & $BmkPath makeapp -r -a -w -l win32 -g x64 -hi -t gui -o $ExecutablePath main.bmx
        if ($LASTEXITCODE -ne 0) {
            throw "BlitzMax build failed with exit code $LASTEXITCODE."
        }
    }
    finally {
        Pop-Location
    }
}
finally {
    if (Test-Path -LiteralPath $SourceIconPath) {
        Remove-Item -LiteralPath $SourceIconPath -Force
    }
}

if (-not (Test-Path -LiteralPath $ExecutablePath -PathType Leaf)) {
    Write-Error "Build did not produce $ExecutablePath"
    exit 1
}

Write-Host ""
Write-Host "=== Packing game resources ==="
foreach ($Directory in $ResourceDirs) {
    $ResourcePath = Join-Path $ScriptDir $Directory
    if (Test-Path -LiteralPath $ResourcePath -PathType Container) {
        Write-Host "  Packing: $Directory\"
        Copy-Item -LiteralPath $ResourcePath -Destination $OutputDir -Recurse
        Get-ChildItem -LiteralPath (Join-Path $OutputDir $Directory) -Recurse -File -Force |
            Where-Object { $_.Name -eq ".DS_Store" -or $_.Name -eq "Thumbs.db" } |
            Remove-Item -Force
    }
    else {
        Write-Warning "Resource directory '$Directory' not found, skipping."
    }
}

Write-Host ""
Write-Host "=== Packing PDF manuals beside the executable ==="
foreach ($Manual in $ManualFiles) {
    Write-Host "  Packing: $($Manual.Name)"
    Copy-Item -LiteralPath $Manual.FullName -Destination $OutputDir
}

Write-Host ""
Write-Host "=== Done ==="
Write-Host "Portable game folder created at: $OutputDir"
Get-ChildItem -LiteralPath $OutputDir -Recurse |
    ForEach-Object { Write-Host ("  " + $_.FullName.Substring($OutputDir.Length + 1)) }
