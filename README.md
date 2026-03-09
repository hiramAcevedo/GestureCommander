# 🖐️ GestureCommander

**Gestos personalizados para el trackpad de tu Mac.**  
Una alternativa gratuita y open source a apps como BetterTouchTool.

> Desarrollado por **Hiram Acevedo — 希拉木**

![GestureCommander Menu Bar](screenshot.png)

---

## ✨ Características

- **Detección de gestos multi-touch**: 2, 3, 4 y 5 dedos con doble y triple tap
- **Capturas de pantalla rápidas**: Selección, ventana o pantalla completa
- **Totalmente configurable**: Archivo JSON para personalizar gestos
- **Modular**: Fácil de agregar nuevas acciones
- **Ligero**: Corre en background sin ícono en el Dock
- **Barra de menú**: Control rápido desde la barra de estado
- **Modo Debug**: Toggle para ver eventos en tiempo real

---

## 🚀 Instalación

### Requisitos
- macOS 12.0 o superior
- Xcode Command Line Tools

```bash
# Instalar Command Line Tools si no los tienes
xcode-select --install
```

### Compilar

```bash
cd GestosTrackpad

# Compilar en modo release (recomendado)
swift build -c release

# O usar el script
./scripts/gesture build
```

### Crear App Bundle

```bash
./scripts/create-app.sh
```

Esto creará `GestureCommander.app` que puedes mover a `/Applications`.

---

## 🎯 Uso

### Opción 1: Abrir la App
```bash
open GestureCommander.app
```
O haz doble clic en Finder.

### Opción 2: Comando de Control
```bash
./scripts/gesture start    # Iniciar
./scripts/gesture stop     # Detener
./scripts/gesture restart  # Reiniciar
./scripts/gesture status   # Ver estado
./scripts/gesture log      # Ver log en tiempo real
```

### Opción 3: Inicio Automático
```bash
./scripts/install-autostart.sh    # Instalar
./scripts/uninstall-autostart.sh  # Desinstalar
```

---

## ⚙️ Configuración

La configuración se guarda automáticamente en:
```
~/Library/Application Support/GestureCommander/config.json
```

### Gestos Disponibles

#### Gestos Básicos
| Gesto | Identificador |
|-------|---------------|
| 2 dedos, 2 toques | `2finger_2tap` |
| 3 dedos, 2 toques | `3finger_2tap` |
| 4 dedos, 2 toques | `4finger_2tap` |
| 3 dedos, 3 toques | `3finger_3tap` |
| 4 dedos, 3 toques | `4finger_3tap` |
| 5 dedos, 2 toques | `5finger_2tap` |

#### Gestos con Modificadores
| Gesto | Identificador |
|-------|---------------|
| Ctrl + 3 dedos, 2 toques | `ctrl_3finger_2tap` |
| Ctrl + 4 dedos, 2 toques | `ctrl_4finger_2tap` |
| Cmd + 3 dedos, 2 toques | `cmd_3finger_2tap` |
| Cmd + 4 dedos, 2 toques | `cmd_4finger_2tap` |
| Opt + 3 dedos, 2 toques | `opt_3finger_2tap` |
| Opt + 4 dedos, 2 toques | `opt_4finger_2tap` |

### Acciones Disponibles

| Acción | Identificador |
|--------|---------------|
| Captura selección → Portapapeles | `screenshot_selection_clipboard` |
| Captura selección → Archivo | `screenshot_selection_file` |
| Captura ventana → Portapapeles | `screenshot_window_clipboard` |
| Captura ventana → Archivo | `screenshot_window_file` |
| Captura pantalla → Portapapeles | `screenshot_full_clipboard` |
| Captura pantalla → Archivo | `screenshot_full_file` |
| **Selección Bloqueada (Toggle)** | `selection_lock_toggle` |
| Selección Bloqueada (Activar) | `selection_lock_activate` |
| Selección Bloqueada (Desactivar) | `selection_lock_deactivate` |
| Mission Control | `mission_control` |
| Launchpad | `launchpad` |
| Mostrar Escritorio | `show_desktop` |
| Bloquear Pantalla | `lock_screen` |
| Abrir Terminal | `open_terminal` |
| Abrir Finder | `open_app_finder` |
| **Clic + Pegar + Enter** | `quick_paste` |
| Pegar (Cmd+V) | `paste` |
| Clic + Pegar | `click_paste` |

### 🔒 Selección Bloqueada (Selection Lock)

Esta función especial permite seleccionar texto fácilmente usando el scroll del trackpad:

**¿Cómo funciona?**
1. Haz **2 toques con 5 dedos** en el trackpad → 🔒 Se activa
2. Haz **scroll con 2 dedos** → El texto se va seleccionando
3. Usa las **teclas Fn** normalmente (play/pause, volumen, etc.)
4. Haz **clic** o **repite el gesto** → 🔓 Se desactiva
5. El texto queda seleccionado → Copia con `Cmd+C`

**Ventajas:**
- ✅ No necesitas mantener ninguna tecla presionada
- ✅ Las teclas Fn (multimedia, volumen) funcionan normalmente
- ✅ Ideal para copiar texto mientras ves videos/escuchas audio

**Configuración por defecto:**
```json
{
  "gesture": "5finger_2tap",
  "action": "selection_lock_toggle",
  "enabled": true
}
```

**Caso de uso:** Ver un video con transcripción, seleccionar texto con scroll, pausar el video con la tecla Fn, copiar el texto seleccionado.

### Ejemplo de Configuración

```json
{
  "mappings": [
    {
      "gesture": "3finger_2tap",
      "action": "screenshot_selection_clipboard",
      "enabled": true
    },
    {
      "gesture": "4finger_2tap",
      "action": "screenshot_selection_file",
      "enabled": true
    }
  ],
  "launchAtLogin": false,
  "showInMenuBar": true,
  "showNotifications": true,
  "screenshotSavePath": "~/Desktop"
}
```

### Parámetros de Detección

Los parámetros de detección están en `Sources/Core/MultitouchManager.swift`:

```swift
let tapTimeout: TimeInterval = 0.6      // Tiempo máximo entre toques (600ms)
let minTapDuration: TimeInterval = 0.01 // Duración mínima de un tap (10ms)
let maxTapDuration: TimeInterval = 0.5  // Duración máxima de un tap (500ms)
```

---

## 🔐 Permisos Requeridos

GestureCommander necesita los siguientes permisos:

### 1. Accesibilidad (Obligatorio)
Para detectar eventos del trackpad:
1. Ve a **Configuración del Sistema** → **Privacidad y Seguridad** → **Accesibilidad**
2. Haz clic en el candado para desbloquear
3. Agrega `GestureCommander` a la lista

### 2. Grabación de Pantalla (Para capturas)
Para las funciones de captura de pantalla:
1. Ve a **Configuración del Sistema** → **Privacidad y Seguridad** → **Grabación de Pantalla**
2. Agrega `GestureCommander` a la lista

---

## 🛡️ Consideraciones de Seguridad

### Framework Privado
GestureCommander usa `MultitouchSupport.framework`, un framework privado de Apple:
- ✅ Funciona correctamente para uso personal
- ⚠️ No está documentado oficialmente
- ⚠️ Podría cambiar en futuras versiones de macOS
- ❌ No pasaría revisión de App Store

### Permisos de Accesibilidad
Los permisos de accesibilidad otorgan acceso a eventos globales del sistema:
- Solo otorga estos permisos a apps de confianza
- La app solo lee eventos del trackpad, no registra teclas ni otros datos

### Archivo de Configuración
El archivo `config.json` puede contener comandos shell personalizados:
- **Protege el archivo**: Asegúrate de que solo tú puedas modificarlo
- **Revisa los comandos**: Antes de agregar comandos personalizados, verifica su seguridad
- Ubicación: `~/Library/Application Support/GestureCommander/config.json`

### Logs
Los logs de debug se escriben en `/tmp/gesture_commander_debug.log`:
- Este archivo es accesible por otros usuarios del sistema
- No contiene información sensible (solo eventos de gestos)
- Se sobrescribe cada vez que inicia la app

### Sin Firma de Código
La app no está firmada con un certificado de desarrollador de Apple:
- macOS mostrará una advertencia la primera vez que la abras
- Para abrirla: clic derecho → Abrir → Abrir
- Esto es normal para apps compiladas localmente

### Recomendaciones
1. **No ejecutes la app como root**
2. **Revisa el código fuente** antes de compilar si lo descargaste de internet
3. **Mantén actualizadas** las Command Line Tools de Xcode
4. **Haz backup** de tu configuración personalizada

---

## 🛠️ Agregar Acciones Personalizadas

### Opción 1: Comando de Shell

Edita `Sources/Actions/CustomActions.swift` y agrega:

```swift
// En registerAdditionalActions() en main.swift
registry.register(ShellCommandAction(
    id: "mi_comando",
    name: "Mi Comando Personalizado",
    command: "open -a Safari https://google.com"
))
```

### Opción 2: Nueva Clase de Acción

Crea una nueva clase que implemente `GestureAction`:

```swift
class MiAccionPersonalizada: GestureAction {
    let id = "mi_accion"
    let displayName = "Mi Acción"
    let description = "Hace algo genial"
    
    func execute() {
        // Tu código aquí
        print("¡Ejecutando mi acción!")
    }
}
```

Luego regístrala en `main.swift`:

```swift
registry.register(MiAccionPersonalizada())
```

---

## 📁 Estructura del Proyecto

```
GestosTrackpad/
├── GestureCommander.app/      # App bundle lista para usar
├── Package.swift              # Definición del paquete Swift
├── Sources/
│   ├── main.swift             # Punto de entrada
│   ├── Core/
│   │   └── MultitouchManager.swift  # Detección de gestos
│   ├── Actions/
│   │   ├── ActionProtocol.swift     # Protocolo base
│   │   ├── ScreenshotActions.swift  # Capturas de pantalla
│   │   ├── SelectionLockAction.swift # Selección bloqueada
│   │   ├── QuickPasteAction.swift   # Acciones de pegado rápido
│   │   └── CustomActions.swift      # Acciones personalizadas
│   ├── Config/
│   │   └── GestureConfig.swift      # Gestión de configuración
│   └── UI/
│       └── StatusBarController.swift # Ícono en barra de menú
├── scripts/
│   ├── gesture                # Comando principal de control
│   ├── start.sh               # Iniciar la app
│   ├── stop.sh                # Detener la app
│   ├── status.sh              # Ver estado
│   ├── create-app.sh          # Crear bundle .app
│   ├── install-app.sh         # Instalar en /Applications
│   ├── install-autostart.sh   # Configurar inicio automático
│   └── uninstall-autostart.sh # Quitar inicio automático
├── config.example.json        # Ejemplo de configuración
└── README.md
```

---

## 🐛 Solución de Problemas

### Los gestos no se detectan
- Verifica que tienes permisos de Accesibilidad
- Asegúrate de que la app está corriendo (ícono en barra de menú)
- Activa el modo debug desde el menú para ver eventos
- Revisa el log: `./scripts/gesture log`

### La app no inicia
- Verifica que tienes las Command Line Tools: `xcode-select --install`
- Recompila: `./scripts/gesture build`

### Error de compilación con MultitouchSupport
1. Verifica que tienes las Command Line Tools instaladas
2. Intenta: `sudo xcode-select --reset`

### La captura de pantalla no funciona
- Necesitas dar permisos de **Grabación de Pantalla** en Preferencias del Sistema

### macOS bloquea la app
- Clic derecho en la app → Abrir → Abrir
- O ve a Configuración del Sistema → Privacidad → General y permite la app

---

## 📊 Logs y Debug

### Ver log de debug en tiempo real
```bash
tail -f /tmp/gesture_commander_debug.log
```

### Ubicación de archivos
| Archivo | Ubicación |
|---------|-----------|
| Configuración | `~/Library/Application Support/GestureCommander/config.json` |
| Log de debug | `/tmp/gesture_commander_debug.log` |
| Log de app | `/tmp/gesture_commander.log` |
| LaunchAgent | `~/Library/LaunchAgents/com.local.gesturecommander.plist` |

---

## 📝 Licencia

MIT License - Úsalo como quieras 🎉

---

## 👨‍💻 Autor

**Hiram Acevedo — 希拉木 · 2026**

---

## 🤝 Contribuir

¡Las contribuciones son bienvenidas! Abre un issue o PR en el repositorio.
