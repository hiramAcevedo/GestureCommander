import Foundation
import Cocoa

// MARK: - Open Application Action

class OpenAppAction: GestureAction {
    let id: String
    let displayName: String
    let description: String
    
    private let appName: String
    
    init(appName: String) {
        self.appName = appName
        self.id = "open_app_\(appName.lowercased().replacingOccurrences(of: " ", with: "_"))"
        self.displayName = "Abrir \(appName)"
        self.description = "Abre la aplicación \(appName)"
    }
    
    func execute() {
        let workspace = NSWorkspace.shared
        
        if let appURL = workspace.urlForApplication(withBundleIdentifier: appName) {
            workspace.openApplication(at: appURL, configuration: NSWorkspace.OpenConfiguration())
            print("🚀 Abriendo \(appName)...")
        } else {
            // Intentar abrir por nombre
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            task.arguments = ["-a", appName]
            
            do {
                try task.run()
                print("🚀 Abriendo \(appName)...")
            } catch {
                print("❌ Error al abrir \(appName): \(error)")
            }
        }
    }
}

// MARK: - Shell Command Action

class ShellCommandAction: GestureAction {
    let id: String
    let displayName: String
    let description: String
    
    private let command: String
    
    init(id: String, name: String, command: String, description: String? = nil) {
        self.id = id
        self.displayName = name
        self.command = command
        self.description = description ?? "Ejecuta: \(command)"
    }
    
    func execute() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/zsh")
        task.arguments = ["-c", command]
        
        do {
            try task.run()
            print("⚡ Ejecutando comando: \(command)")
        } catch {
            print("❌ Error al ejecutar comando: \(error)")
        }
    }
}

// MARK: - Toggle Do Not Disturb

class ToggleDNDAction: GestureAction {
    let id = "toggle_dnd"
    let displayName = "Alternar No Molestar"
    let description = "Activa o desactiva el modo No Molestar"
    
    func execute() {
        // Usar shortcuts de macOS para DND
        let script = """
        tell application "System Events"
            tell application process "Control Center"
                click menu bar item "Focus" of menu bar 1
            end tell
        end tell
        """
        
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        task.arguments = ["-e", script]
        
        do {
            try task.run()
            print("🔕 Alternando No Molestar...")
        } catch {
            print("❌ Error: \(error)")
        }
    }
}

// MARK: - Lock Screen

class LockScreenAction: GestureAction {
    let id = "lock_screen"
    let displayName = "Bloquear Pantalla"
    let description = "Bloquea la pantalla del Mac"
    
    func execute() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        task.arguments = ["displaysleepnow"]
        
        do {
            try task.run()
            print("🔒 Bloqueando pantalla...")
        } catch {
            print("❌ Error: \(error)")
        }
    }
}

// MARK: - Show Desktop

class ShowDesktopAction: GestureAction {
    let id = "show_desktop"
    let displayName = "Mostrar Escritorio"
    let description = "Muestra el escritorio ocultando todas las ventanas"
    
    func execute() {
        // Simular F11 o usar Exposé
        let script = """
        tell application "System Events"
            key code 103
        end tell
        """
        
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        task.arguments = ["-e", script]
        
        do {
            try task.run()
            print("🖥️ Mostrando escritorio...")
        } catch {
            print("❌ Error: \(error)")
        }
    }
}

// MARK: - Mission Control

class MissionControlAction: GestureAction {
    let id = "mission_control"
    let displayName = "Mission Control"
    let description = "Abre Mission Control"
    
    func execute() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        task.arguments = ["-a", "Mission Control"]
        
        do {
            try task.run()
            print("🚀 Abriendo Mission Control...")
        } catch {
            print("❌ Error: \(error)")
        }
    }
}

// MARK: - Launchpad

class LaunchpadAction: GestureAction {
    let id = "launchpad"
    let displayName = "Launchpad"
    let description = "Abre Launchpad"
    
    func execute() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        task.arguments = ["-a", "Launchpad"]
        
        do {
            try task.run()
            print("🚀 Abriendo Launchpad...")
        } catch {
            print("❌ Error: \(error)")
        }
    }
}

// MARK: - Clipboard History (placeholder para integración con apps)

class ClipboardHistoryAction: GestureAction {
    let id = "clipboard_history"
    let displayName = "Historial del Portapapeles"
    let description = "Muestra el historial del portapapeles (requiere app externa)"
    
    func execute() {
        // Intentar abrir Maccy u otra app de clipboard
        let clipboardApps = ["Maccy", "Paste", "CopyClip"]
        
        for app in clipboardApps {
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            task.arguments = ["-a", app]
            
            do {
                try task.run()
                task.waitUntilExit()
                if task.terminationStatus == 0 {
                    print("📋 Abriendo \(app)...")
                    return
                }
            } catch {
                continue
            }
        }
        
        print("⚠️ No se encontró ninguna app de historial de portapapeles instalada")
    }
}
