param(
  [string]$StagePath = "C:\ufc_app_release_stage"
)

$projectPath = (Resolve-Path $PSScriptRoot).Path
$javaPath = "C:\Program Files\Android\Android Studio\jbr"
$releaseArtifactsPath = Join-Path $projectPath "build\release-artifacts"

if (Test-Path $javaPath) {
  $env:JAVA_HOME = $javaPath
}

if (Test-Path $StagePath) {
  Remove-Item $StagePath -Recurse -Force
}

New-Item -ItemType Directory -Path $StagePath | Out-Null

$null = robocopy $projectPath $StagePath /E `
  /XD `
  "$projectPath\.dart_tool" `
  "$projectPath\build" `
  "$projectPath\.git" `
  "$projectPath\.idea" `
  "$projectPath\android\.gradle" `
  "$projectPath\android\app\build" `
  "$projectPath\ios\Pods" `
  "$projectPath\ios\.symlinks" `
  "$projectPath\macos\Pods" `
  "$projectPath\linux\build" `
  "$projectPath\windows\flutter\ephemeral" `
  /XF `
  "ufc_app_course_project.zip"

Push-Location $StagePath
try {
  flutter pub get
  flutter build apk --release
  flutter build appbundle
} finally {
  Pop-Location
}

if (-not (Test-Path $releaseArtifactsPath)) {
  New-Item -ItemType Directory -Path $releaseArtifactsPath | Out-Null
}

Copy-Item `
  (Join-Path $StagePath "build\app\outputs\flutter-apk\app-release.apk") `
  (Join-Path $releaseArtifactsPath "app-release.apk") `
  -Force

Copy-Item `
  (Join-Path $StagePath "build\app\outputs\bundle\release\app-release.aab") `
  (Join-Path $releaseArtifactsPath "app-release.aab") `
  -Force

Write-Host "Release APK: $(Join-Path $releaseArtifactsPath 'app-release.apk')"
Write-Host "Release AAB: $(Join-Path $releaseArtifactsPath 'app-release.aab')"
