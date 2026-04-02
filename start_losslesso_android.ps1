$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$flutterHome = 'C:\Users\luisn\tools\flutter'
$gitCmd = 'C:\Program Files\Git\cmd'
$flutterBat = Join-Path $flutterHome 'bin\flutter.bat'

if (-not (Test-Path $flutterBat)) {
  throw "Flutter no encontrado en $flutterBat"
}

$env:Path = "$flutterHome\bin;$gitCmd;$env:Path"
Set-Location $projectRoot

Write-Host '[1/5] Verificando Flutter...'
& $flutterBat --version

Write-Host '[2/5] Verificando scaffold Android...'
if (-not (Test-Path (Join-Path $projectRoot 'android\app\src\main\AndroidManifest.xml'))) {
  & $flutterBat create . --org com.losslesso.app --platforms android
}

Write-Host '[3/5] Descargando dependencias...'
& $flutterBat pub get

Write-Host '[4/5] Detectando dispositivo Android...'
$devices = & $flutterBat devices --machine | ConvertFrom-Json
$androidDevice = $devices | Where-Object { $_.targetPlatform -like 'android*' } | Select-Object -First 1
if (-not $androidDevice) {
  throw 'No hay ningun dispositivo Android conectado.'
}

Write-Host "Dispositivo detectado: $($androidDevice.name) [$($androidDevice.id)]"
Write-Host '[5/5] Iniciando LOSSLESSO...'
& $flutterBat run -d $androidDevice.id
