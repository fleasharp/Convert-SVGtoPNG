# SVG to PNG Converter Script
# Hard-coded directory path - modify this to your desired directory
$directoryPath = "C:\Resources\Images"

# Ensure the directory exists
if (-not (Test-Path $directoryPath)) {
    Write-Host "Directory does not exist: $directoryPath" -ForegroundColor Red
    Write-Host "Creating directory..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $directoryPath -Force | Out-Null
}

# Add necessary assemblies
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

# Function to install Svg NuGet package and dependencies
function Install-SvgLibrary {
    $nugetPath = Join-Path $env:TEMP "nuget.exe"
    $packageDir = Join-Path $env:TEMP "SvgPackages"
    
    # Download NuGet.exe if not present
    if (-not (Test-Path $nugetPath)) {
        Write-Host "Downloading NuGet..." -ForegroundColor Yellow
        Invoke-WebRequest -Uri "https://dist.nuget.org/win-x86-commandline/latest/nuget.exe" -OutFile $nugetPath
    }
    
    # Install Svg package and dependencies
    if (-not (Test-Path $packageDir)) {
        New-Item -ItemType Directory -Path $packageDir -Force | Out-Null
    }
    
    Write-Host "Installing Svg library and dependencies..." -ForegroundColor Yellow
    & $nugetPath install Svg -OutputDirectory $packageDir -Version 3.4.7 | Out-Null
    
    # Load dependencies first (order matters)
    $dependencies = @("ExCSS.dll", "Fizzler.dll", "System.Buffers.dll", "System.Memory.dll")
    foreach ($dep in $dependencies) {
        $depDll = Get-ChildItem -Path $packageDir -Filter $dep -Recurse | Select-Object -First 1
        if ($depDll) {
            try {
                Add-Type -Path $depDll.FullName -ErrorAction SilentlyContinue
                Write-Host "  Loaded: $dep" -ForegroundColor Gray
            } catch {
                # Some may already be loaded or not needed
            }
        }
    }
    
    # Load main Svg.dll
    $svgDll = Get-ChildItem -Path $packageDir -Filter "Svg.dll" -Recurse | Select-Object -First 1
    if ($svgDll) {
        Add-Type -Path $svgDll.FullName
        Write-Host "Svg library loaded successfully" -ForegroundColor Green
        return $true
    }
    return $false
}

# Try to load Svg library
try {
    Add-Type -AssemblyName "Svg" -ErrorAction Stop
} catch {
    Write-Host "Svg library not found. Installing..." -ForegroundColor Yellow
    if (-not (Install-SvgLibrary)) {
        Write-Host "Failed to install Svg library. Exiting..." -ForegroundColor Red
        exit 1
    }
}

# Get all SVG files in the directory
$svgFiles = Get-ChildItem -Path $directoryPath -Filter "*.svg" -File

if ($svgFiles.Count -eq 0) {
    Write-Host "No SVG files found in: $directoryPath" -ForegroundColor Yellow
    exit
}

Write-Host "Found $($svgFiles.Count) SVG file(s) to convert" -ForegroundColor Green

foreach ($svgFile in $svgFiles) {
    try {
        Write-Host "Converting: $($svgFile.Name)..." -ForegroundColor Cyan
        
        # Define output PNG file path
        $pngPath = Join-Path $directoryPath ($svgFile.BaseName + ".png")
        
        # Load the SVG document
        $svgDocument = [Svg.SvgDocument]::Open($svgFile.FullName)
        
        # Get dimensions or use defaults
        $width = if ($svgDocument.Width.Value -gt 0) { [int]$svgDocument.Width.Value } else { 1024 }
        $height = if ($svgDocument.Height.Value -gt 0) { [int]$svgDocument.Height.Value } else { 1024 }
        
        # Create bitmap and draw SVG onto it
        $bitmap = New-Object System.Drawing.Bitmap($width, $height)
        $svgDocument.Draw($bitmap)
        
        # Save as PNG
        $bitmap.Save($pngPath, [System.Drawing.Imaging.ImageFormat]::Png)
        $bitmap.Dispose()
        
        Write-Host "  [SUCCESS] Saved: $($svgFile.BaseName).png" -ForegroundColor Green
        
    } catch {
        Write-Host "  [ERROR] Failed to convert $($svgFile.Name): $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`nConversion complete!" -ForegroundColor Green
