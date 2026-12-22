$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$androidTarget = Join-Path $projectRoot 'android'
$metadataTarget = Join-Path $projectRoot '.metadata'

if (Test-Path -LiteralPath $androidTarget) {
  throw "Android platform files already exist at $androidTarget. Refusing to replace them."
}

$platformShell = Join-Path $env:TEMP ("fogvision-android-shell-" + [guid]::NewGuid().ToString('N'))

flutter create `
  --platforms=android `
  --org com.fogvision `
  --project-name fogvision_ai `
  $platformShell

if ($LASTEXITCODE -ne 0) {
  throw 'flutter create failed. Install Flutter and Android Studio, then retry.'
}

Copy-Item -LiteralPath (Join-Path $platformShell 'android') -Destination $androidTarget -Recurse
Copy-Item -LiteralPath (Join-Path $platformShell '.metadata') -Destination $metadataTarget

$manifestPath = Join-Path $androidTarget 'app/src/main/AndroidManifest.xml'
$manifestContent = Get-Content -LiteralPath $manifestPath -Raw
$applicationTag = [regex]::Match($manifestContent, '<application\b')
if (-not $applicationTag.Success) {
  throw "Could not find the application element in $manifestPath"
}
$permissionBlock = @'
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
'@
$manifestContent = $manifestContent.Insert($applicationTag.Index, $permissionBlock)
Set-Content -LiteralPath $manifestPath -Value $manifestContent -Encoding utf8

$appGradleKts = Join-Path $androidTarget 'app/build.gradle.kts'
$appGradleGroovy = Join-Path $androidTarget 'app/build.gradle'
if (Test-Path -LiteralPath $appGradleKts) {
  $gradlePath = $appGradleKts
  $gradleContent = Get-Content -LiteralPath $gradlePath -Raw
  $gradleContent = $gradleContent -replace 'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 24'
} elseif (Test-Path -LiteralPath $appGradleGroovy) {
  $gradlePath = $appGradleGroovy
  $gradleContent = Get-Content -LiteralPath $gradlePath -Raw
  $gradleContent = $gradleContent -replace 'minSdkVersion\s+flutter\.minSdkVersion', 'minSdkVersion 24'
} else {
  throw "Could not find the Android app Gradle file under $androidTarget"
}
Set-Content -LiteralPath $gradlePath -Value $gradleContent -Encoding utf8

Write-Host "Generated Android platform files in $androidTarget"
Write-Host 'Next: run flutter pub get, then flutter run.'
