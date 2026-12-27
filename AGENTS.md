# Instrucciones para agentes de entorno

Lee [README.md](README.md) y [CONTRIBUTING.md](CONTRIBUTING.md) antes de editar. Si existe `Errores.md`, consúltalo cuando el cambio afecte a un problema conocido.

## Contexto y rutas

Este repositorio configura la terminal de un PC con Windows. Su base es Windows PowerShell 5.1; PowerShell 7 es opcional. No generalices un cambio a Linux, WSL o macOS.

| Origen | Destino (usuario) | Relación que debes revisar |
| --- | --- | --- |
| [winterm.settings.json](winterm.settings.json) | `settings.json` de Windows Terminal | Se copia con otro nombre. Define fuente, atajos y perfil predeterminado. |
| [omp.json](omp.json) | `$HOME\omp.json` | Se copia tal cual. El perfil de PowerShell lo carga. |
| [Microsoft.PowerShell_profile.ps1](Microsoft.PowerShell_profile.ps1) | `$PROFILE` | Carga Oh My Posh, fnm y PSFzf. Con PowerShell 7 se copia también a su perfil. |

Con [`--system`](README.md#para-todos-los-usuarios), el tema va a `C:\ProgramData\oh-my-posh\`, el perfil de 5.1 a `$PROFILE.AllUsersCurrentHost` y `settings.json` a cada usuario que ya tenga Windows Terminal. La versión MSIX de PowerShell 7 solo admite el perfil del usuario actual.

El instalador [install.ps1](install.ps1) instala los componentes y copia estos archivos. Las únicas sustituciones permitidas al copiar son:

- La ruta del tema en el perfil, con `--system`.
- `init powershell` por `init pwsh` en el perfil de PowerShell 7.
- `defaultProfile`, solo si el usuario elige PowerShell 7 por defecto.

Conserva los [respaldos](README.md#respaldos) antes de sustituir el tema, los perfiles o `settings.json`.

## Antes de editar

- `install.ps1` debe ejecutarse en Windows PowerShell 5.1. No uses sintaxis exclusiva de PowerShell 7 (`??`, `?.`, ternarios, `&&`, `||`).
- Usa solo caracteres ASCII en `install.ps1`. PowerShell 5.1 lee como ANSI los archivos UTF-8 sin BOM.
- Pregunta antes de instalar PowerShell 7 y antes de usarlo por defecto. La respuesta predeterminada es **no**.
- `--system` exige administrador. Sin permisos, muestra el error de root y termina antes de instalar.
- En `--system`, las carpetas compartidas permiten escribir solo a administradores y `SYSTEM`.
- El script debe poder ejecutarse más de una vez sin fallar.
- Trabaja en la rama actual. El propietario crea las ramas nuevas. Revisa el estado de Git y conserva los cambios previos.
- Identifica qué archivos cargan la configuración y cómo se instala. Si el README difiere del código, señala la discrepancia y evita cambiar el comportamiento por suposición.
- Limita la edición al objetivo solicitado. Conserva el formato y los finales de línea existentes.

## Configuraciones y scripts

- Los textos y mensajes van en español. Usa las funciones `Paso` (cian), `Ok` (verde), `Aviso` (amarillo), `Fallo` (rojo) y `Preguntar` (magenta).
- La fuente es FiraCode Nerd Font Mono, descargada de la última versión publicada.
- El tema conserva `"pwd": "osc99"`. Sin él, los paneles duplicados pierden el directorio de trabajo.
- Mantén `winterm.settings.json` y `omp.json` sin comentarios, para poder validarlos con PowerShell 5.1.
- Al cambiar dependencias, revisa los identificadores de winget, los modos usuario y `--system`, y la tabla del README. Consulta fuentes oficiales si la compatibilidad depende de la versión.
- No agregues al perfil instalaciones, actualizaciones ni operaciones que requieran privilegios.
- En el README usa pocos emojis y conserva las anclas enlazadas. Revisa los [atajos](README.md#atajos) cuando cambie `winterm.settings.json`.

## Responsabilidades y entrega

El agente puede inspeccionar el repositorio, editar archivos y comprobar enlaces, referencias y diferencias. El propietario ejecuta los comandos del proyecto, incluidas las pruebas y la instalación. No cargues perfiles, ejecutes el instalador ni copies archivos al sistema para verificarlos, salvo autorización expresa.

Aplica la [guía de contribución](CONTRIBUTING.md). Cuando haga falta una prueba, indica al propietario el directorio, el comando exacto, su propósito y el resultado esperado. Distingue la revisión estática de las pruebas realizadas y señala lo pendiente.

Actualiza el README si cambia la instalación o el uso y este archivo si cambia la estructura o el flujo de trabajo. Incluye una sugerencia de commit en la entrega. No hagas commits ni publiques cambios sin autorización.

No subas contraseñas, tokens, llaves ni rutas con datos personales en los archivos de configuración.
