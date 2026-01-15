import Foundation
import Cocoa

// MARK: - Screenshot to Clipboard (Selection)

class ScreenshotToClipboardAction: GestureAction {
    let id = "screenshot_selection_clipboard"
    let displayName = "Captura de selección → Portapapeles"
    let description = "Captura una selección de pantalla y la copia al portapapeles"
    
    func execute() {
        // -i: interactivo (selección), -c: al clipboard
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = ["-ic"]
        
        do {
            try task.run()
            // No esperamos porque screencapture es interactivo
            print("📸 Iniciando captura de selección al portapapeles...")
        } catch {
            print("❌ Error al ejecutar screencapture: \(error)")
        }
    }
}

// MARK: - Screenshot to File (Selection)

class ScreenshotToFileAction: GestureAction {
    let id = "screenshot_selection_file"
    let displayName = "Captura de selección → Archivo"
    let description = "Captura una selección de pantalla y la guarda en el escritorio"
    
    private let savePath: String
    
    init(savePath: String = "~/Desktop") {
        self.savePath = savePath
    }
    
    func execute() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestamp = dateFormatter.string(from: Date())
        
        let expandedPath = NSString(string: savePath).expandingTildeInPath
        let filename = "\(expandedPath)/screenshot_\(timestamp).png"
        
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = ["-i", filename]
        
        do {
            try task.run()
            print("📸 Iniciando captura de selección a archivo: \(filename)")
        } catch {
            print("❌ Error al ejecutar screencapture: \(error)")
        }
    }
}

// MARK: - Screenshot Window to Clipboard

class ScreenshotWindowToClipboardAction: GestureAction {
    let id = "screenshot_window_clipboard"
    let displayName = "Captura de ventana → Portapapeles"
    let description = "Captura una ventana y la copia al portapapeles"
    
    func execute() {
        // -i: interactivo, -c: clipboard, -W: modo ventana
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = ["-icW"]
        
        do {
            try task.run()
            print("📸 Iniciando captura de ventana al portapapeles...")
        } catch {
            print("❌ Error al ejecutar screencapture: \(error)")
        }
    }
}

// MARK: - Screenshot Window to File

class ScreenshotWindowToFileAction: GestureAction {
    let id = "screenshot_window_file"
    let displayName = "Captura de ventana → Archivo"
    let description = "Captura una ventana y la guarda en el escritorio"
    
    private let savePath: String
    
    init(savePath: String = "~/Desktop") {
        self.savePath = savePath
    }
    
    func execute() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestamp = dateFormatter.string(from: Date())
        
        let expandedPath = NSString(string: savePath).expandingTildeInPath
        let filename = "\(expandedPath)/screenshot_window_\(timestamp).png"
        
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = ["-iW", filename]
        
        do {
            try task.run()
            print("📸 Iniciando captura de ventana a archivo: \(filename)")
        } catch {
            print("❌ Error al ejecutar screencapture: \(error)")
        }
    }
}

// MARK: - Full Screen Screenshot

class FullScreenshotToClipboardAction: GestureAction {
    let id = "screenshot_full_clipboard"
    let displayName = "Captura pantalla completa → Portapapeles"
    let description = "Captura toda la pantalla y la copia al portapapeles"
    
    func execute() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = ["-c"]
        
        do {
            try task.run()
            task.waitUntilExit()
            print("📸 Pantalla completa capturada al portapapeles")
        } catch {
            print("❌ Error al ejecutar screencapture: \(error)")
        }
    }
}

class FullScreenshotToFileAction: GestureAction {
    let id = "screenshot_full_file"
    let displayName = "Captura pantalla completa → Archivo"
    let description = "Captura toda la pantalla y la guarda en el escritorio"
    
    private let savePath: String
    
    init(savePath: String = "~/Desktop") {
        self.savePath = savePath
    }
    
    func execute() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestamp = dateFormatter.string(from: Date())
        
        let expandedPath = NSString(string: savePath).expandingTildeInPath
        let filename = "\(expandedPath)/screenshot_full_\(timestamp).png"
        
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = [filename]
        
        do {
            try task.run()
            task.waitUntilExit()
            print("📸 Pantalla completa guardada en: \(filename)")
        } catch {
            print("❌ Error al ejecutar screencapture: \(error)")
        }
    }
}
