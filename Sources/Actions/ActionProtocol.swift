import Foundation

/// Protocolo base para todas las acciones que pueden ejecutarse con gestos
protocol GestureAction {
    /// Identificador único de la acción
    var id: String { get }
    
    /// Nombre descriptivo para mostrar en la UI
    var displayName: String { get }
    
    /// Descripción de lo que hace la acción
    var description: String { get }
    
    /// Ejecuta la acción
    func execute()
}

/// Registro de acciones disponibles
class ActionRegistry {
    static let shared = ActionRegistry()
    
    private var actions: [String: GestureAction] = [:]
    
    private init() {
        // Registrar acciones por defecto
        registerDefaults()
    }
    
    private func registerDefaults() {
        register(ScreenshotToClipboardAction())
        register(ScreenshotToFileAction())
        register(ScreenshotWindowToClipboardAction())
        register(ScreenshotWindowToFileAction())
        register(OpenAppAction(appName: "Finder"))
        register(ShellCommandAction(id: "open_terminal", name: "Abrir Terminal", command: "open -a Terminal"))
    }
    
    func register(_ action: GestureAction) {
        actions[action.id] = action
        print("📝 Acción registrada: \(action.id) - \(action.displayName)")
    }
    
    func action(for id: String) -> GestureAction? {
        return actions[id]
    }
    
    func allActions() -> [GestureAction] {
        return Array(actions.values)
    }
    
    func actionIDs() -> [String] {
        return Array(actions.keys).sorted()
    }
}
