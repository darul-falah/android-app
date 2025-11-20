# PowerShell script to update app icon and rebuild
Write-Host "=== Updating App Icon and Building Release ===" -ForegroundColor Cyan
Write-Host ""

$projectPath = Get-Location

Write-Host "Step 1: Getting dependencies..." -ForegroundColor Yellow
flutter pub get

Write-Host ""
Write-Host "Step 2: Generating app icons from logo.png..." -ForegroundColor Yellow
flutter pub run flutter_launcher_icons

Write-Host ""
Write-Host "Step 3: Cleaning previous build..." -ForegroundColor Yellow
if (Test-Path ".\build") {
    Remove-Item -Path ".\build" -Recurse -Force -ErrorAction SilentlyContinue
}
flutter clean

Write-Host ""
Write-Host "Step 4: Getting dependencies again..." -ForegroundColor Yellow
flutter pub get

Write-Host ""
Write-Host "Step 5: Building app bundle with new icon..." -ForegroundColor Yellow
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
    Write-Host "✓ App icon updated with your logo" -ForegroundColor Green
    Write-Host "✓ App name set to: Darul Falah Prayer Times" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your app bundle is located at:" -ForegroundColor Cyan
    Write-Host ".\build\app\outputs\bundle\release\app-release.aab" -ForegroundColor White
    Write-Host ""
    
    # Check if file exists and show size
    $aabPath = ".\build\app\outputs\bundle\release\app-release.aab"
    if (Test-Path $aabPath) {
        $fileSize = (Get-Item $aabPath).Length / 1MB
        Write-Host "File size: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Upload this new AAB file to Google Play Console" -ForegroundColor Yellow
    }
} else {
    Write-Host ""
    Write-Host "=== BUILD FAILED ===" -ForegroundColor Red
    Write-Host ""
    Write-Host "Make sure OneDrive sync is paused!" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

