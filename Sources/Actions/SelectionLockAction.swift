import Foundation
import Cocoa
import CoreGraphics

/// Acción de Selección Bloqueada (Toggle Mode)
/// Activa/desactiva el modo de selección con un gesto
/// NO requiere mantener ninguna tecla presionada
class SelectionLockManager {
    static let shared = SelectionLockManager()
    
    private var isLocked = false
    private var clickMonitor: Any?
    private var initialMouseLocation: CGPoint?
    
    var onStateChange: ((Bool) -> Void)?
    
    private init() {}
    
    var isSelectionLocked: Bool {
        return isLocked
    }
    
    /// Activa el modo de selección bloqueada
    func activate() {
        guard !isLocked else { return }
        
        isLocked = true
        initialMouseLocation = NSEvent.mouseLocation
        
        // Convertir coordenadas (NSEvent usa coordenadas invertidas)
        let screenHeight = NSScreen.main?.frame.height ?? 0
        let cgPoint = CGPoint(
            x: initialMouseLocation!.x,
            y: screenHeight - initialMouseLocation!.y
        )
        
        // Simular mouseDown (mantener clic presionado)
        simulateMouseDown(at: cgPoint)
        
        // Monitorear clics para desactivar
        startClickMonitoring()
        
        print("🔒 Selección bloqueada ACTIVADA")
        print("   → Haz scroll con 2 dedos para seleccionar")
        print("   → Haz CLIC o repite el gesto para desactivar")
        print("   → Las teclas Fn (multimedia, volumen) funcionan normalmente")
        onStateChange?(true)
    }
    
    /// Desactiva el modo de selección bloqueada
    func deactivate() {
        guard isLocked else { return }
        
        isLocked = false
        
        // Obtener posición actual del mouse
        let currentLocation = NSEvent.mouseLocation
        let screenHeight = NSScreen.main?.frame.height ?? 0
        let cgPoint = CGPoint(
            x: currentLocation.x,
            y: screenHeight - currentLocation.y
        )
        
        // Simular mouseUp (soltar clic)
        simulateMouseUp(at: cgPoint)
        
        // Dejar de monitorear
        stopClickMonitoring()
        
        print("🔓 Selección bloqueada DESACTIVADA - Texto listo para copiar (Cmd+C)")
        onStateChange?(false)
    }
    
    /// Toggle del modo
    func toggle() {
        if isLocked {
            deactivate()
        } else {
            activate()
        }
    }
    
    // MARK: - Simulación de Mouse
    
    private func simulateMouseDown(at point: CGPoint) {
        guard let event = CGEvent(
            mouseEventSource: nil,
            mouseType: .leftMouseDown,
            mouseCursorPosition: point,
            mouseButton: .left
        ) else { return }
        
        event.post(tap: .cghidEventTap)
    }
    
    private func simulateMouseUp(at point: CGPoint) {
        guard let event = CGEvent(
            mouseEventSource: nil,
            mouseType: .leftMouseUp,
            mouseCursorPosition: point,
            mouseButton: .left
        ) else { return }
        
        event.post(tap: .cghidEventTap)
    }
    
    // MARK: - Monitoreo de Clics
    
    private func startClickMonitoring() {
        // Monitorear clics del mouse/trackpad para desactivar
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            // Si hay un clic mientras está bloqueado, desactivar
            // Pequeño delay para no interferir con el scroll
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                if self?.isLocked == true {
                    self?.deactivate()
                }
            }
        }
    }
    
    private func stopClickMonitoring() {
        if let monitor = clickMonitor {
            NSEvent.removeMonitor(monitor)
            clickMonitor = nil
        }
    }
}

// MARK: - Acciones para GestureCommander

class SelectionLockAction: GestureAction {
    let id = "selection_lock_toggle"
    let displayName = "Bloquear/Desbloquear Selección"
    let description = "Toggle: activa/desactiva el modo de selección con scroll"
    
    func execute() {
        SelectionLockManager.shared.toggle()
    }
}

class SelectionLockActivateAction: GestureAction {
    let id = "selection_lock_activate"
    let displayName = "Activar Selección Bloqueada"
    let description = "Activa el modo de selección bloqueada"
    
    func execute() {
        SelectionLockManager.shared.activate()
    }
}

class SelectionLockDeactivateAction: GestureAction {
    let id = "selection_lock_deactivate"
    let displayName = "Desactivar Selección Bloqueada"
    let description = "Desactiva el modo de selección bloqueada"
    
    func execute() {
        SelectionLockManager.shared.deactivate()
    }
}
