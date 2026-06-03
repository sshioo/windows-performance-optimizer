# Windows Performance Optimizer

Optimizador conservador para Windows orientado a estudiantes, desarrolladores y usuarios que quieren reducir carga en segundo plano sin romper el sistema.

El proyecto prioriza seguridad:

- No toca Wallpaper Engine.
- No elimina programas.
- No desactiva servicios criticos de Windows.
- No modifica drivers esenciales.
- Genera logs.
- Incluye modo diagnostico.
- Incluye rollback para cambios de servicios/inicio.

## Modulos

- `scripts/Analyze-System.ps1`: diagnostico de procesos, servicios, memoria e inicio.
- `scripts/Optimize-Safe.ps1`: optimizacion segura de servicios no esenciales y procesos comunes.
- `scripts/Trim-Memory.ps1`: recorte de memoria retenida por procesos y vaciado de standby si RAMMap existe.
- `scripts/Restore-Defaults.ps1`: rollback de cambios conocidos.

## Uso Rapido

Abrir PowerShell como Administrador en la carpeta del proyecto:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\Run-Optimizer.ps1
```

O ejecutar modulos por separado:

```powershell
.\scripts\Analyze-System.ps1
.\scripts\Optimize-Safe.ps1
.\scripts\Trim-Memory.ps1
```

Probar cambios sin aplicarlos:

```powershell
.\scripts\Optimize-Safe.ps1 -WhatIfMode
```

## Rollback

```powershell
.\scripts\Restore-Defaults.ps1
```

## Que Optimiza

- Pone PostgreSQL en inicio manual si existe.
- Pone Microsoft PC Manager en inicio manual si existe.
- Quita Riot Vanguard del inicio automatico si existe.
- Cierra procesos de juegos/launchers comunes si estan abiertos.
- Recorta working sets de procesos grandes sin cerrarlos.
- Vacia memoria standby usando RAMMap si esta instalado.

## Que No Toca

- Wallpaper Engine.
- Windows Defender.
- Servicios criticos de Windows.
- Drivers principales de GPU/audio/red.
- DWM, Explorer, LSASS, Winlogon, servicios base.

## Requisitos

- Windows 10/11.
- PowerShell 5+.
- Permisos de administrador para cambios persistentes.
- RAMMap opcional para vaciar standby/cache.

## Filosofia

La memoria "Cached" o "Standby" de Windows no siempre es mala. Windows la usa como cache reutilizable. Este proyecto permite vaciarla cuando el usuario quiere recuperar memoria inmediatamente, pero no recomienda hacerlo cada minuto.

## Advertencia

Este proyecto no promete FPS magicos ni reemplaza mantenimiento real. Es una herramienta conservadora para reducir procesos y memoria retenida de forma controlada.

Antes de ejecutar scripts de optimizacion, revisa el contenido y ejecuta como Administrador solo si entiendes los cambios.
