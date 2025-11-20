# PowerShell script to build Flutter app with OneDrive workaround
Write-Host "=== Flutter Release Build Script ===" -ForegroundColor Cyan
Write-Host ""

# Get the current directory
$projectPath = Get-Location

Write-Host "Step 1: Removing build folder..." -ForegroundColor Yellow
if (Test-Path ".\build") {
    # Try to remove build folder
    try {
        Remove-Item -Path ".\build" -Recurse -Force -ErrorAction Stop
        Write-Host "Build folder removed successfully" -ForegroundColor Green
    } catch {
        Write-Host "Warning: Could not remove build folder completely" -ForegroundColor Yellow
        Write-Host "Trying alternative method..." -ForegroundColor Yellow
        
        # Kill any processes that might be locking files
        Get-Process | Where-Object {$_.Path -like "*OneDrive*"} | ForEach-Object {
            Write-Host "OneDrive process found: $($_.ProcessName)" -ForegroundColor Yellow
        }
        
        # Try removing specific problematic folders
        Remove-Item -Path ".\build\audioplayers_android" -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -Path ".\build\app" -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ""
Write-Host "Step 2: Running flutter clean..." -ForegroundColor Yellow
flutter clean

Write-Host ""
Write-Host "Step 3: Getting dependencies..." -ForegroundColor Yellow
flutter pub get

Write-Host ""
Write-Host "Step 4: Building app bundle..." -ForegroundColor Yellow
Write-Host "This may take a few minutes..." -ForegroundColor Cyan
Write-Host ""

# Set environment variable to avoid OneDrive issues
$env:GRADLE_OPTS = "-Dorg.gradle.daemon=false"

# Build the app bundle
flutter build appbundle --release

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "=== BUILD SUCCESSFUL ===" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your app bundle is located at:" -ForegroundColor Cyan
    Write-Host ".\build\app\outputs\bundle\release\app-release.aab" -ForegroundColor White
    Write-Host ""
    
    # Check if file exists and show size
    $aabPath = ".\build\app\outputs\bundle\release\app-release.aab"
    if (Test-Path $aabPath) {
        $fileSize = (Get-Item $aabPath).Length / 1MB
        Write-Host "File size: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Cyan
    }
} else {
    Write-Host ""
    Write-Host "=== BUILD FAILED ===" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting steps:" -ForegroundColor Yellow
    Write-Host "1. Pause OneDrive sync (right-click OneDrive icon > Pause sync)" -ForegroundColor White
    Write-Host "2. Close Android Studio if it's running" -ForegroundColor White
    Write-Host "3. Run this script again" -ForegroundColor White
    Write-Host ""
    Write-Host "Or move your project to a local folder (e.g., C:\Projects\)" -ForegroundColor White
}

Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

