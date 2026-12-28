# Entorno de terminal en Windows

Instalador para Windows PowerShell 5.1: instala las herramientas y copia mi configuración.

## Contenido

| Archivo | Destino |
|---|---|
| `install.ps1` | Instalador |
| `winterm.settings.json` | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json` |
| `omp.json` | `$HOME\` |
| `Microsoft.PowerShell_profile.ps1` | `$PROFILE` |

## Instalación

```powershell
winget install --id Git.Git -e
```

Abre una terminal nueva y sustituye `USUARIO` y `REPO`:

```powershell
git clone https://github.com/marcvspt/dotfiles-win.git entorno
cd entorno
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Sin Git: en GitHub, **Code > Download ZIP**, extrae y ejecuta la última línea dentro de la carpeta.

El script pregunta (Enter equivale a **no**):

1. Si quieres instalar PowerShell 7 (solo si no está instalado).
2. Si quieres usarlo por defecto en Windows Terminal.

Ejecútalo siempre con `powershell` (5.1), no con `pwsh`.

Al terminar, cierra todas las ventanas de la terminal y vuelve a abrirla.

### Para todos los usuarios

En PowerShell **como administrador**:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 --system
```

- Tema: `C:\ProgramData\oh-my-posh\`. Perfil: `$PROFILE.AllUsersCurrentHost`.
- Fuente: `C:\Windows\Fonts`. Node: `C:\ProgramData\fnm` (solo un administrador instala versiones).
- PowerShell 7.7 o posterior se instala como MSIX: su perfil queda solo para el usuario actual.
- `settings.json` se **reemplaza en cada usuario** que ya tenga Windows Terminal.

## Qué instala

| Componente | Repositorio |
|---|---|
| Git | https://github.com/git-for-windows/git |
| Windows Terminal | https://github.com/microsoft/terminal |
| Oh My Posh | https://github.com/JanDeDobbeleer/oh-my-posh |
| fnm (con Node LTS) | https://github.com/Schniz/fnm |
| fzf | https://github.com/junegunn/fzf |
| PSFzf | https://github.com/kelleyma49/PSFzf |
| FiraCode Nerd Font Mono | https://github.com/ryanoasis/nerd-fonts |

- Fuente: [descargas de Nerd Fonts](https://github.com/ryanoasis/nerd-fonts/releases/latest)
- PowerShell 7 (opcional, lo instala el script si respondes `s`): [descargas](https://github.com/PowerShell/PowerShell/releases/latest)

## Atajos

| Atajo | Función |
|---|---|
| `Alt+Shift+D` | Duplicar panel en el mismo directorio |
| `Ctrl+C` / `Ctrl+V` | Copiar / pegar |
| `Ctrl+Shift+F` | Buscar en la terminal |
| `Ctrl+T` | Buscar archivos con fzf |
| `Ctrl+R` | Buscar en el historial con fzf |

## Respaldos

Antes de reemplazar un archivo existente se crea una copia `.bak` con fecha, junto al original.

## Actualizar el repo

Desde la carpeta del repo:

```powershell
Copy-Item "$HOME\omp.json", $PROFILE .
Copy-Item "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" .\winterm.settings.json
```
