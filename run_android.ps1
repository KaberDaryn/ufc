param(
  [string]$Device = "emulator-5554",
  [string]$Emulator = "Pixel_7",
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$FlutterArgs
)

$projectPath = (Resolve-Path $PSScriptRoot).Path
$aliasPath = "C:\ufc_app"
$javaPath = "C:\Program Files\Android\Android Studio\jbr"
$androidSdk = if ($env:ANDROID_HOME) {
  $env:ANDROID_HOME
} elseif ($env:ANDROID_SDK_ROOT) {
  $env:ANDROID_SDK_ROOT
} else {
  Join-Path $env:LOCALAPPDATA "Android\Sdk"
}
$adbPath = Join-Path $androidSdk "platform-tools\adb.exe"
$emulatorPath = Join-Path $androidSdk "emulator\emulator.exe"

if (Test-Path $aliasPath) {
  $item = Get-Item $aliasPath -Force
  $target = if ($item.Target) { [string]$item.Target[0] } else { "" }
  if ($item.LinkType -ne "Junction" -or $target -ne $projectPath) {
    Remove-Item $aliasPath -Force
  }
}

if (-not (Test-Path $aliasPath)) {
  cmd /c "mklink /J `"$aliasPath`" `"$projectPath`"" | Out-Null
}

if (Test-Path $javaPath) {
  $env:JAVA_HOME = $javaPath
}

function Test-AndroidDevice {
  param([string]$TargetDevice)

  if (-not (Test-Path $adbPath)) {
    return $false
  }

  $adbOutput = & $adbPath devices
  return $adbOutput -match "^$([regex]::Escape($TargetDevice))\s+device$"
}

function Get-AndroidDeviceState {
  param([string]$TargetDevice)

  if (-not (Test-Path $adbPath)) {
    return ""
  }

  $adbOutput = & $adbPath devices
  foreach ($line in $adbOutput) {
    if ($line -match "^$([regex]::Escape($TargetDevice))\s+(\S+)$") {
      return $matches[1]
    }
  }

  return ""
}

if ((Get-AndroidDeviceState -TargetDevice $Device) -eq "offline") {
  & $adbPath kill-server | Out-Null
  & $adbPath start-server | Out-Null
}

if (-not (Test-AndroidDevice -TargetDevice $Device)) {
  if (Test-Path $adbPath) {
    & $adbPath start-server | Out-Null
  }

  if (Test-Path $emulatorPath) {
    Start-Process $emulatorPath -ArgumentList "-avd", $Emulator | Out-Null
  }

  for ($i = 0; $i -lt 24; $i++) {
    if (Test-AndroidDevice -TargetDevice $Device) {
      break
    }
    Start-Sleep -Seconds 5
  }
}

Push-Location $aliasPath
try {
  flutter run -d $Device @FlutterArgs
} finally {
  Pop-Location
}
