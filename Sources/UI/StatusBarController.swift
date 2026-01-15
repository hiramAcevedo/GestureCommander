import Cocoa
import Foundation

class StatusBarController {
    private var statusItem: NSStatusItem?
    private var isEnabled = true
    private var isDebugMode = true  // Por defecto activado
    
    var onToggle: ((Bool) -> Void)?
    var onDebugToggle: ((Bool) -> Void)?
    var onQuit: (() -> Void)?
    var onShowConfig: (() -> Void)?
    
    func setup() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "hand.tap.fill", accessibilityDescription: "GestureCommander")
            button.image?.isTemplate = true
        }
        
        updateMenu()
    }
    
    func setDebugMode(_ enabled: Bool) {
        isDebugMode = enabled
        updateMenu()
    }
    
    private func updateMenu() {
        let menu = NSMenu()
        
        // Título
        let titleItem = NSMenuItem(title: "GestureCommander", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)
        
        // Estado
        let statusTitle = isEnabled ? "✅ Activo" : "⏸️ Pausado"
        let statusMenuItem = NSMenuItem(title: statusTitle, action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Toggle activar/pausar
        let toggleTitle = isEnabled ? "⏸ Pausar Detección" : "▶️ Reanudar Detección"
        let toggleItem = NSMenuItem(title: toggleTitle, action: #selector(toggleEnabled), keyEquivalent: "p")
        toggleItem.target = self
        menu.addItem(toggleItem)
        
        // Toggle Debug Mode
        let debugTitle = isDebugMode ? "🔍 Modo Debug: ON" : "🔍 Modo Debug: OFF"
        let debugItem = NSMenuItem(title: debugTitle, action: #selector(toggleDebugMode), keyEquivalent: "d")
        debugItem.target = self
        debugItem.state = isDebugMode ? .on : .off
        menu.addItem(debugItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Mapeos actuales
        let mappingsItem = NSMenuItem(title: "Gestos Configurados:", action: nil, keyEquivalent: "")
        mappingsItem.isEnabled = false
        menu.addItem(mappingsItem)
        
        for mapping in ConfigManager.shared.mappings {
            if let gesture = GestureType(rawValue: mapping.gesture) {
                let status = mapping.enabled ? "●" : "○"
                let actionName = ActionRegistry.shared.action(for: mapping.action)?.displayName ?? mapping.action
                let itemTitle = "  \(status) \(gesture.description) → \(actionName)"
                let item = NSMenuItem(title: itemTitle, action: nil, keyEquivalent: "")
                item.isEnabled = false
                menu.addItem(item)
            }
        }
        
        menu.addItem(NSMenuItem.separator())
        
        // Configuración
        let configItem = NSMenuItem(title: "📝 Editar Configuración...", action: #selector(showConfig), keyEquivalent: ",")
        configItem.target = self
        menu.addItem(configItem)
        
        // Recargar config
        let reloadItem = NSMenuItem(title: "🔄 Recargar Configuración", action: #selector(reloadConfig), keyEquivalent: "r")
        reloadItem.target = self
        menu.addItem(reloadItem)
        
        // Abrir carpeta de config
        let openConfigFolder = NSMenuItem(title: "📁 Abrir Carpeta de Configuración", action: #selector(openConfigFolder), keyEquivalent: "")
        openConfigFolder.target = self
        menu.addItem(openConfigFolder)
        
        // Ver log de debug
        let viewLogItem = NSMenuItem(title: "📋 Ver Log de Debug", action: #selector(openDebugLog), keyEquivalent: "l")
        viewLogItem.target = self
        menu.addItem(viewLogItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Salir
        let quitItem = NSMenuItem(title: "Salir", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        self.statusItem?.menu = menu
    }
    
    @objc private func toggleEnabled() {
        isEnabled.toggle()
        onToggle?(isEnabled)
        updateMenu()
        updateIcon()
        
        let message = isEnabled ? "Detección activada" : "Detección pausada"
        showNotification(title: "GestureCommander", body: message)
    }
    
    @objc private func toggleDebugMode() {
        isDebugMode.toggle()
        onDebugToggle?(isDebugMode)
        updateMenu()
        
        let message = isDebugMode ? "Modo debug activado" : "Modo debug desactivado"
        showNotification(title: "GestureCommander", body: message)
    }
    
    @objc private func showConfig() {
        onShowConfig?()
    }
    
    @objc private func reloadConfig() {
        ConfigManager.shared.reload()
        updateMenu()
        showNotification(title: "GestureCommander", body: "Configuración recargada")
    }
    
    @objc private func openConfigFolder() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appFolder = appSupport.appendingPathComponent("GestureCommander")
        NSWorkspace.shared.open(appFolder)
    }
    
    @objc private func openDebugLog() {
        let logPath = "/tmp/gesture_commander_debug.log"
        if FileManager.default.fileExists(atPath: logPath) {
            NSWorkspace.shared.open(URL(fileURLWithPath: logPath))
        } else {
            showNotification(title: "GestureCommander", body: "No hay log de debug disponible")
        }
    }
    
    @objc private func quit() {
        onQuit?()
    }
    
    private func updateIcon() {
        if let button = statusItem?.button {
            let symbolName = isEnabled ? "hand.tap.fill" : "hand.tap"
            button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "GestureCommander")
            button.image?.isTemplate = true
        }
    }
    
    func showNotification(title: String, body: String) {
        guard ConfigManager.shared.showNotifications else { return }
        
        // Usar osascript para mostrar notificaciones sin necesidad de bundle
        let script = """
        display notification "\(body)" with title "\(title)"
        """
        
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        task.arguments = ["-e", script]
        
        do {
            try task.run()
        } catch {
            print("⚠️ Error mostrando notificación: \(error)")
        }
    }
    
    func requestNotificationPermission() {
        // No se necesitan permisos cuando usamos osascript
        print("✅ Sistema de notificaciones listo (via osascript)")
    }
}
