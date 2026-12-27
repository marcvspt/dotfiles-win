#Requires -Version 5.1
# install.ps1 - Instala Windows Terminal, Oh My Posh, fnm, fzf y copia la configuracion
# Uso: .\install.ps1            (usuario actual)
#      .\install.ps1 --system   (todos los usuarios, requiere administrador)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # descargas mucho mas rapidas en 5.1
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

function Paso($m)  { Write-Host "`n[*] $m" -ForegroundColor Cyan }
function Ok($m)    { Write-Host "[+] $m" -ForegroundColor Green }
function Aviso($m) { Write-Host "[!] $m" -ForegroundColor Yellow }
function Fallo($m) { Write-Host "[x] $m" -ForegroundColor Red }
function Preguntar($m) {
    Write-Host "[?] $m (s/N): " -ForegroundColor Magenta -NoNewline
    (Read-Host) -match '^\s*s'
}
trap { Fallo "$_"; exit 1 }

# Archivos de configuracion que acompanan al script
$origenTema   = Join-Path $PSScriptRoot 'omp.json'
$origenPerfil = Join-Path $PSScriptRoot 'Microsoft.PowerShell_profile.ps1'
$origenWT     = Join-Path $PSScriptRoot 'winterm.settings.json'
foreach ($a in $origenTema, $origenPerfil, $origenWT) {
    if (-not (Test-Path $a)) { throw "Falta el archivo: $a" }
}

$desconocidos = @($args | Where-Object { $_ -notin '--system', '-System' })
if ($desconocidos) { throw "Parametro no reconocido: $desconocidos" }
$System = $args.Count -gt 0

if ($PSVersionTable.PSEdition -eq 'Core') {
    throw 'Ejecuta este script con Windows PowerShell 5.1 (powershell.exe), no con pwsh.'
}

if ($System) {
    $identidad = [Security.Principal.WindowsIdentity]::GetCurrent()
    $admin = [Security.Principal.WindowsPrincipal]::new($identidad).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) {
        Fallo 'Necesitas ejecutar este script como root (Administrador) para usar --system.'
        Aviso 'Clic derecho en PowerShell > Ejecutar como administrador.'
        exit 1
    }
}

# Carpeta compartida: administradores escriben, usuarios solo leen y ejecutan
function New-CarpetaComun($Path) {
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
    icacls $Path /setowner '*S-1-5-32-544' /T /Q | Out-Null
    icacls $Path /inheritance:r /grant:r '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-545:(OI)(CI)RX' /Q | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "No se pudieron asignar permisos a $Path" }
}

function Backup-File($Path) {
    if (Test-Path $Path) { Copy-Item $Path "$Path.$(Get-Date -Format yyyyMMdd-HHmmss).bak" }
}

# Preguntas (al inicio, para que el resto corra solo)
$instalar7 = $false
$defecto7 = $false
$hay7 = [bool](Get-Command pwsh -ErrorAction SilentlyContinue)
if (-not $hay7) { $instalar7 = Preguntar 'Instalar PowerShell 7' }
if ($hay7 -or $instalar7) { $defecto7 = Preguntar 'Usar PowerShell 7 por defecto en Windows Terminal' }

# 1. Programas
Paso 'Instalando programas'
$paquetes = 'Git.Git', 'Microsoft.WindowsTerminal', 'JanDeDobbeleer.OhMyPosh', 'Schniz.fnm', 'junegunn.fzf'
$scope = @(if ($System) { '--scope', 'machine' })
if ($instalar7) { $paquetes += 'Microsoft.PowerShell' }
foreach ($id in $paquetes) {
    winget list --id $id -e @scope --accept-source-agreements | Out-Null
    if ($LASTEXITCODE -ne 0) {
        winget install --id $id -e --source winget @scope --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0) { Aviso "winget no pudo instalar $id (codigo $LASTEXITCODE)." }
    }
}

# Recargar PATH sin cerrar la consola
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User')

foreach ($cmd in 'oh-my-posh', 'fnm', 'fzf') {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        throw "No se encontro '$cmd'. Abre una terminal nueva y vuelve a ejecutar el script."
    }
}

# 2. Modulo PSFzf, fuente y Node LTS
Paso 'Modulo PSFzf'
$alcance = if ($System) { 'AllUsers' } else { 'CurrentUser' }
Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope $alcance -Force | Out-Null
if ($System) {
    if (-not (Test-Path "$env:ProgramFiles\WindowsPowerShell\Modules\PSFzf")) {
        Install-Module PSFzf -Scope AllUsers -Force
    }
    # Node compartido para todos los usuarios
    $env:FNM_DIR = "$env:ProgramData\fnm"
    New-CarpetaComun $env:FNM_DIR
    [Environment]::SetEnvironmentVariable('FNM_DIR', $env:FNM_DIR, 'Machine')
} elseif (-not (Get-Module -ListAvailable PSFzf)) {
    Install-Module PSFzf -Scope CurrentUser -Force
}

# FiraCode Nerd Font Mono, ultima version
Paso 'FiraCode Nerd Font Mono'
$zip = Join-Path $env:TEMP 'FiraCode.zip'
$ext = Join-Path $env:TEMP "FiraCode-$(Get-Random)"
Invoke-WebRequest 'https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip' -OutFile $zip -UseBasicParsing
Expand-Archive $zip -DestinationPath $ext

if ($System) {
    $dirFuentes = "$env:windir\Fonts"
    $regFuentes = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
} else {
    $dirFuentes = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
    $regFuentes = 'HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
}
New-Item -ItemType Directory -Path $dirFuentes -Force | Out-Null
if (-not (Test-Path $regFuentes)) { New-Item -Path $regFuentes -Force | Out-Null }

foreach ($f in Get-ChildItem $ext -Filter 'FiraCodeNerdFontMono-*.ttf') {
    $destino = Join-Path $dirFuentes $f.Name
    if (-not (Test-Path $destino) -or (Get-FileHash $destino).Hash -ne (Get-FileHash $f.FullName).Hash) {
        try { Copy-Item $f.FullName $destino -Force }
        catch { Aviso "$($f.Name) esta en uso; cierra los programas que la usan y repite." }
    }
    $valor = if ($System) { $f.Name } else { $destino }
    New-ItemProperty -Path $regFuentes -Name "$($f.BaseName) (TrueType)" -Value $valor -PropertyType String -Force | Out-Null
}
Remove-Item $zip, $ext -Recurse -Force
Paso 'Node LTS'
fnm install --lts
fnm default lts-latest

# 3. Copiar configuracion
Paso 'Tema y perfil'
if ($System) {
    New-CarpetaComun "$env:ProgramData\oh-my-posh"
    $tema = "$env:ProgramData\oh-my-posh\omp.json"
    $perfil = $PROFILE.AllUsersCurrentHost
} else {
    $tema = "$HOME\omp.json"
    $perfil = $PROFILE.CurrentUserCurrentHost
}
Backup-File $tema
Copy-Item $origenTema $tema -Force
Ok "Tema: $tema"

New-Item -ItemType Directory -Path (Split-Path $perfil) -Force | Out-Null
Backup-File $perfil
$contenido = Get-Content $origenPerfil -Raw -Encoding UTF8
if ($System) { $contenido = $contenido.Replace('$HOME\omp.json', $tema) }
Set-Content $perfil -Value $contenido -Encoding UTF8
Ok "Perfil: $perfil"

$politica = if ($System) { 'LocalMachine' } else { 'CurrentUser' }
try { Set-ExecutionPolicy -Scope $politica RemoteSigned -Force }
catch { Aviso "Execution policy: $($_.Exception.Message)" }

if ($System -and (Test-Path $PROFILE.CurrentUserCurrentHost)) {
    Aviso "Existe un perfil personal que se carga despues del global: $($PROFILE.CurrentUserCurrentHost)"
}

# PowerShell 7: su propio modulo y perfil
$hay7 = [bool](Get-Command pwsh -ErrorAction SilentlyContinue)
if ($hay7) {
    Paso 'PowerShell 7'
    pwsh -NoProfile -Command "if (-not (Get-Module -ListAvailable PSFzf)) { Install-Module PSFzf -Scope $alcance -Force }"
    $home7 = pwsh -NoProfile -Command '$PSHOME'
    # La version MSIX no permite escribir un perfil para todos los usuarios
    if ($System -and $home7 -notlike '*\WindowsApps\*') {
        $perfil7 = pwsh -NoProfile -Command '$PROFILE.AllUsersCurrentHost'
    } else {
        $perfil7 = pwsh -NoProfile -Command '$PROFILE.CurrentUserCurrentHost'
        if ($System) { Aviso 'PowerShell 7 (MSIX): su perfil se configura solo para el usuario actual.' }
    }
    New-Item -ItemType Directory -Path (Split-Path $perfil7) -Force | Out-Null
    Backup-File $perfil7
    Set-Content $perfil7 -Value $contenido.Replace('init powershell', 'init pwsh') -Encoding UTF8
    Ok "Perfil: $perfil7"
} elseif ($defecto7) {
    Aviso 'PowerShell 7 no quedo instalado; el perfil por defecto sigue siendo 5.1.'
    $defecto7 = $false
}

# 4. Windows Terminal
Paso 'Windows Terminal'
$paqueteWT = 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe'
if ($System) {
    # No hay settings.json global: se copia a cada usuario que ya tenga Windows Terminal
    $destinos = @(Get-ChildItem "$env:SystemDrive\Users" -Directory |
        ForEach-Object { Join-Path $_.FullName "AppData\Local\$paqueteWT" } |
        Where-Object { Test-Path $_ })
} else {
    $destinos = @(Join-Path $env:LOCALAPPDATA $paqueteWT)
}
foreach ($d in $destinos) {
    $estado = Join-Path $d 'LocalState'
    New-Item -ItemType Directory -Path $estado -Force | Out-Null
    $wt = Join-Path $estado 'settings.json'
    Backup-File $wt
    Copy-Item $origenWT $wt -Force
    if ($defecto7) {
        $json = Get-Content $wt -Raw -Encoding UTF8
        $json = $json -replace '("defaultProfile"\s*:\s*)"[^"]*"', '$1"{574e775e-4f2a-5b96-ac1e-a2962a402336}"'
        [IO.File]::WriteAllText($wt, $json, (New-Object Text.UTF8Encoding $false))
    }
    Ok "Terminal: $wt"
}
if (-not $destinos) { Aviso 'Ningun usuario ha abierto Windows Terminal todavia.' }

Ok 'Listo. Cierra todas las ventanas de Windows Terminal y vuelve a abrirla.'
