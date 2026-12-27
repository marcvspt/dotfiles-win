# Contribuir a entorno

Consulta el [README](README.md) para conocer el entorno y la instalación. Si trabajas con un agente, sigue también [AGENTS.md](AGENTS.md).

## Preparar un cambio

1. Indica qué herramienta, versión de PowerShell y modo de instalación (usuario o `--system`) afecta el cambio. Describe el comportamiento actual y el esperado.
2. Revisa el archivo de origen, quién lo carga y su ruta de instalación. Mantén un objetivo por cambio y conserva el trabajo previo.
3. Documenta los requisitos y los cambios de uso en el README. Distingue los componentes necesarios de los opcionales, como PowerShell 7. Anota en `Errores.md` (créalo con el primer caso) los problemas reproducibles, con su solución y el entorno donde se comprobó.
4. Usa nombres en inglés para archivos nuevos y respeta los nombres exigidos por cada herramienta. Redacta la documentación y los commits en español. Reserva los emojis para unos pocos puntos del README, como el título o una advertencia. Conserva los encabezados enlazados y los mensajes de commit sin emojis.

Al traer configuración desde tu equipo, revisa el diff para excluir historiales, credenciales, claves privadas, rutas personales, perfiles de terminal propios de esa máquina y datos sensibles en capturas o ejemplos.

## Verificación

El repositorio no tiene integración continua ni pruebas automáticas. En sesiones con IA, el propietario crea las ramas y ejecuta las pruebas e instalaciones, salvo autorización expresa para comprobaciones concretas. El agente trabaja en la rama actual y revisa los resultados.

| Cambio | Qué comprobar |
| --- | --- |
| Documentación | Revisa enlaces, anclas, mayúsculas y bloques de código. Contrasta las opciones y los destinos con [install.ps1](install.ps1). |
| Instalador | Sintaxis en PowerShell 5.1, solo caracteres ASCII y ejecución repetida sin errores. |
| Paquetes | Comprueba los identificadores con `winget show --id <id> -e` y actualiza la tabla del README. |
| PowerShell 7 | Prueba las respuestas `n`; `s`, `n`; y `s`, `s`. Revisa el perfil predeterminado en cada caso. |
| `--system` | Sin administrador debe detenerse antes de instalar. Como administrador, comprueba con un segundo usuario. |
| Perfil de PowerShell | Abre una sesión nueva y revisa prompt, fnm, `Ctrl+T` y `Ctrl+R`. |
| Tema o terminal | Revisa fuente, símbolos y colores. Comprueba que `Alt+Shift+D` conserve el directorio. |

Desde la raíz del repositorio, en Windows PowerShell 5.1, revisa los archivos sin ejecutar el instalador.

```powershell
foreach ($file in '.\install.ps1', '.\Microsoft.PowerShell_profile.ps1') {
    $errores = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path $file), [ref]$null, [ref]$errores)
    $errores
}
Get-Content .\winterm.settings.json -Raw -Encoding UTF8 | ConvertFrom-Json | Out-Null
Get-Content .\omp.json -Raw -Encoding UTF8 | ConvertFrom-Json | Out-Null
Select-String -Path .\install.ps1 -Pattern '[^\x00-\x7F]'
```

Los comandos deben terminar sin mostrar errores ni coincidencias. PowerShell 5.1 no admite comentarios en `ConvertFrom-Json`, así que mantén los dos archivos JSON sin ellos.

El instalador no tiene modo de simulación. Prueba la instalación real en una máquina virtual desechable con Windows limpio y conserva una copia de los archivos que vayas a sustituir.

Antes de entregar, revisa `git status --short`, `git diff` y `git diff --check`. Para cambios preparados, añade `--cached` a los dos comandos de diff. Revisa por separado el contenido de los archivos nuevos sin seguimiento.

## Mensajes de commit

Usa `Prefijo: descripción` o `Prefijo(área): descripción`. Empieza la descripción con un verbo concreto en español y omite el punto final. Conserva la capitalización de los prefijos.

| Prefijo | Uso |
| --- | --- |
| `Fix:` | Corregir un defecto. |
| `Feature:` | Añadir una función o capacidad. |
| `Refactor:` | Reorganizar sin alterar el comportamiento. |
| `Style:` | Ajustar el formato del código. |
| `UI:` | Cambiar la apariencia del terminal o del prompt. |
| `Docs:` | Actualizar documentación. |
| `Test:` | Añadir comprobaciones. |
| `Perf:` | Mejorar el rendimiento. |
| `Build:` | Cambiar dependencias o compilación. |
| `CI:` | Modificar la integración continua. |
| `Chore:` | Realizar otras tareas de mantenimiento. |
| `Revert:` | Revertir un cambio previo. |

```text
Fix(install): evita fallar si la fuente está en uso
UI(omp): ajusta el color del segmento de Git
Docs: aclara cómo instalar PowerShell 7
```

## Entrega

Explica qué cambió y por qué. Indica qué comprobaste, en qué entorno y qué queda pendiente. Si el cambio requiere pasos manuales, incluye cómo aplicarlo y cómo recuperar la configuración anterior.
