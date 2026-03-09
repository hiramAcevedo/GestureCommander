import Cocoa
import Foundation

// MARK: - App Delegate

class AppDelegate: NSObject, NSApplicationDelegate {
    private let statusBar = StatusBarController()
    private var isMonitoring = true
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        print("""
        
        ╔═══════════════════════════════════════════════════════════╗
        ║           🖐️  GestureCommander v1.0                       ║
        ║           Gestos personalizados para tu trackpad          ║
        ╚═══════════════════════════════════════════════════════════╝
        
        """)
        
        // Verificar permisos
        if !checkAccessibilityPermissions() {
            showAccessibilityAlert()
        }
        
        // Registrar acciones adicionales
        registerAdditionalActions()
        
        // Configurar el mapeo de gestos
        setupGestureHandling()
        
        // Mostrar configuración actual
        ConfigManager.shared.printCurrentConfig()
        
        // Guardar config por defecto si no existe
        ConfigManager.shared.save()
        
        // Configurar barra de estado
        setupStatusBar()
        
        // Solicitar permisos de notificación
        statusBar.requestNotificationPermission()
        
        // Iniciar monitoreo
        startMonitoring()
        
        print("🚀 GestureCommander está corriendo...")
        print("   Usa el ícono en la barra de menú para controlar la app")
        print("   Presiona Ctrl+C en terminal para salir\n")
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        MultitouchManager.shared.stop()
        print("\n👋 GestureCommander cerrado")
    }
    
    private func registerAdditionalActions() {
        // Registrar acciones adicionales que no están en el registro por defecto
        let registry = ActionRegistry.shared
        
        registry.register(FullScreenshotToClipboardAction())
        registry.register(FullScreenshotToFileAction())
        registry.register(LockScreenAction())
        registry.register(ShowDesktopAction())
        registry.register(MissionControlAction())
        registry.register(LaunchpadAction())
        registry.register(ToggleDNDAction())
        registry.register(ClipboardHistoryAction())
        
        // Selección bloqueada
        registry.register(SelectionLockAction())
        registry.register(SelectionLockActivateAction())
        registry.register(SelectionLockDeactivateAction())
        
        // Acciones de pegado rápido
        registry.register(QuickPasteAction())      // Clic + Pegar + Enter
        registry.register(PasteAction())           // Solo Pegar
        registry.register(ClickPasteAction())      // Clic + Pegar
        
        // Configurar callback para mostrar estado de selección bloqueada
        SelectionLockManager.shared.onStateChange = { [weak self] isLocked in
            let message = isLocked 
                ? "🔒 Selección bloqueada - Haz scroll para seleccionar"
                : "🔓 Selección desbloqueada"
            self?.statusBar.showNotification(title: "GestureCommander", body: message)
        }
        
        // Puedes agregar más acciones personalizadas aquí
        // registry.register(OpenAppAction(appName: "Safari"))
        // registry.register(ShellCommandAction(id: "custom", name: "Mi Comando", command: "echo hola"))
    }
    
    private func setupGestureHandling() {
        MultitouchManager.shared.onGestureDetected = { [weak self] gesture in
            guard self?.isMonitoring == true else { return }
            
            print("🎯 Gesto detectado: \(gesture.description)")
            
            if let action = ConfigManager.shared.action(for: gesture) {
                print("   → Ejecutando: \(action.displayName)")
                action.execute()
                
                // Mostrar notificación
                self?.statusBar.showNotification(
                    title: "GestureCommander",
                    body: action.displayName
                )
            } else {
                print("   ⚠️ No hay acción configurada para este gesto")
            }
        }
    }
    
    private func setupStatusBar() {
        statusBar.setup()
        
        // Sincronizar estado inicial de debug
        statusBar.setDebugMode(MultitouchManager.shared.debugMode)
        
        statusBar.onToggle = { [weak self] enabled in
            self?.isMonitoring = enabled
            if enabled {
                print("▶️ Monitoreo reanudado")
            } else {
                print("⏸️ Monitoreo pausado")
            }
        }
        
        statusBar.onDebugToggle = { enabled in
            MultitouchManager.shared.debugMode = enabled
            if enabled {
                print("🔍 Modo debug activado")
            } else {
                print("🔕 Modo debug desactivado (menos output)")
            }
        }
        
        statusBar.onQuit = {
            NSApplication.shared.terminate(nil)
        }
        
        statusBar.onShowConfig = {
            // Abrir el archivo de configuración
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            let configFile = appSupport.appendingPathComponent("GestureCommander/config.json")
            NSWorkspace.shared.open(configFile)
        }
    }
    
    private func startMonitoring() {
        MultitouchManager.shared.start()
    }
    
    private func checkAccessibilityPermissions() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: false]
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    private func showAccessibilityAlert() {
        print("""
        
        ⚠️  PERMISOS REQUERIDOS
        ═══════════════════════════════════════════════════════════
        
        GestureCommander necesita permisos de Accesibilidad para
        detectar los gestos del trackpad.
        
        Por favor, ve a:
          Configuración del Sistema → Privacidad y Seguridad 
          → Accesibilidad
        
        Y agrega GestureCommander a la lista de apps permitidas.
        
        ═══════════════════════════════════════════════════════════
        
        """)
        
        // Abrir preferencias de accesibilidad
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
}

// MARK: - Main Entry Point

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate

// Configurar como app de background (sin dock icon)
app.setActivationPolicy(.accessory)

// Correr el loop principal
app.run()
