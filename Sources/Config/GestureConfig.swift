import Foundation

// MARK: - Configuration Models

struct GestureMapping: Codable {
    let gesture: String
    let action: String
    let enabled: Bool
    
    init(gesture: GestureType, action: String, enabled: Bool = true) {
        self.gesture = gesture.rawValue
        self.action = action
        self.enabled = enabled
    }
}

struct AppConfig: Codable {
    var mappings: [GestureMapping]
    var launchAtLogin: Bool
    var showInMenuBar: Bool
    var showNotifications: Bool
    var screenshotSavePath: String
    
    static var `default`: AppConfig {
        return AppConfig(
            mappings: [
                // Gestos básicos para capturas
                GestureMapping(gesture: .threeFingerDoubleTap, action: "screenshot_selection_clipboard"),
                GestureMapping(gesture: .fourFingerDoubleTap, action: "screenshot_selection_file"),
                GestureMapping(gesture: .threeFingerTripleTap, action: "screenshot_window_clipboard"),
                GestureMapping(gesture: .fourFingerTripleTap, action: "screenshot_window_file"),
                
                // 5 dedos para selección bloqueada (toggle, no requiere mantener teclas)
                GestureMapping(gesture: .fiveFingerDoubleTap, action: "selection_lock_toggle"),
            ],
            launchAtLogin: false,
            showInMenuBar: true,
            showNotifications: true,
            screenshotSavePath: "~/Desktop"
        )
    }
}

// MARK: - Configuration Manager

class ConfigManager {
    static let shared = ConfigManager()
    
    private let configFileName = "config.json"
    private var config: AppConfig
    
    private var configURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appFolder = appSupport.appendingPathComponent("GestureCommander")
        
        // Crear directorio si no existe
        try? FileManager.default.createDirectory(at: appFolder, withIntermediateDirectories: true)
        
        return appFolder.appendingPathComponent(configFileName)
    }
    
    private init() {
        // Primero inicializar con valor por defecto
        config = .default
        
        // Luego intentar cargar desde archivo
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appFolder = appSupport.appendingPathComponent("GestureCommander")
        let url = appFolder.appendingPathComponent(configFileName)
        
        if let loaded = Self.loadConfig(from: url) {
            config = loaded
        }
    }
    
    private static func loadConfig(from url: URL) -> AppConfig? {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return nil
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            return try decoder.decode(AppConfig.self, from: data)
        } catch {
            print("⚠️ Error cargando configuración: \(error)")
            return nil
        }
    }
    
    func save() {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(config)
            try data.write(to: configURL)
            print("💾 Configuración guardada en: \(configURL.path)")
        } catch {
            print("❌ Error guardando configuración: \(error)")
        }
    }
    
    func reload() {
        if let loaded = Self.loadConfig(from: configURL) {
            config = loaded
            print("🔄 Configuración recargada")
        }
    }
    
    // MARK: - Accessors
    
    var mappings: [GestureMapping] {
        get { config.mappings }
        set { config.mappings = newValue }
    }
    
    var launchAtLogin: Bool {
        get { config.launchAtLogin }
        set { config.launchAtLogin = newValue }
    }
    
    var showInMenuBar: Bool {
        get { config.showInMenuBar }
        set { config.showInMenuBar = newValue }
    }
    
    var showNotifications: Bool {
        get { config.showNotifications }
        set { config.showNotifications = newValue }
    }
    
    var screenshotSavePath: String {
        get { config.screenshotSavePath }
        set { config.screenshotSavePath = newValue }
    }
    
    // MARK: - Gesture Mapping Helpers
    
    func action(for gesture: GestureType) -> GestureAction? {
        guard let mapping = config.mappings.first(where: { 
            $0.gesture == gesture.rawValue && $0.enabled 
        }) else {
            return nil
        }
        
        return ActionRegistry.shared.action(for: mapping.action)
    }
    
    func setMapping(gesture: GestureType, action: String) {
        // Remover mapeo existente para este gesto
        config.mappings.removeAll { $0.gesture == gesture.rawValue }
        
        // Agregar nuevo mapeo
        config.mappings.append(GestureMapping(gesture: gesture, action: action))
        save()
    }
    
    func removeMapping(for gesture: GestureType) {
        config.mappings.removeAll { $0.gesture == gesture.rawValue }
        save()
    }
    
    func toggleMapping(for gesture: GestureType, enabled: Bool) {
        if let index = config.mappings.firstIndex(where: { $0.gesture == gesture.rawValue }) {
            let mapping = config.mappings[index]
            config.mappings[index] = GestureMapping(
                gesture: GestureType(rawValue: mapping.gesture)!,
                action: mapping.action,
                enabled: enabled
            )
            save()
        }
    }
    
    // MARK: - Export/Import
    
    func exportConfig(to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(config)
        try data.write(to: url)
    }
    
    func importConfig(from url: URL) throws {
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        config = try decoder.decode(AppConfig.self, from: data)
        save()
    }
    
    // MARK: - Debug
    
    func printCurrentConfig() {
        print("\n📋 Configuración actual:")
        print("   Ruta: \(configURL.path)")
        print("   Mapeos:")
        for mapping in config.mappings {
            let status = mapping.enabled ? "✅" : "❌"
            print("      \(status) \(mapping.gesture) → \(mapping.action)")
        }
        print("")
    }
}
