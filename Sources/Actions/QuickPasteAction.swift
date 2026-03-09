import Foundation
import Cocoa
import CoreGraphics

/// Acción de Pegado Rápido: Clic + Pegar + Enter
/// Ideal para pegar contenido rápidamente en campos de texto
class QuickPasteAction: GestureAction {
    let id = "quick_paste"
    let displayName = "Clic + Pegar + Enter"
    let description = "Hace clic, pega el contenido del portapapeles y presiona Enter"
    
    func execute() {
        // Pequeño delay entre acciones para asegurar que se procesen
        let shortDelay: useconds_t = 50_000  // 50ms
        
        // 1. Simular clic en la posición actual del mouse
        simulateClick()
        usleep(shortDelay)
        
        // 2. Simular Cmd+V (pegar)
        simulatePaste()
        usleep(shortDelay)
        
        // 3. Simular Enter
        simulateEnter()
        
        print("⚡ QuickPaste ejecutado: Clic + Pegar + Enter")
    }
    
    private func simulateClick() {
        let mouseLocation = NSEvent.mouseLocation
        let screenHeight = NSScreen.main?.frame.height ?? 0
        let point = CGPoint(x: mouseLocation.x, y: screenHeight - mouseLocation.y)
        
        // Mouse down
        if let mouseDown = CGEvent(mouseEventSource: nil, mouseType: .leftMouseDown, mouseCursorPosition: point, mouseButton: .left) {
            mouseDown.post(tap: .cghidEventTap)
        }
        
        usleep(20_000) // 20ms
        
        // Mouse up
        if let mouseUp = CGEvent(mouseEventSource: nil, mouseType: .leftMouseUp, mouseCursorPosition: point, mouseButton: .left) {
            mouseUp.post(tap: .cghidEventTap)
        }
    }
    
    private func simulatePaste() {
        // Cmd+V
        let source = CGEventSource(stateID: .hidSystemState)
        
        // Key down V con Cmd
        if let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true) { // 0x09 = V
            keyDown.flags = .maskCommand
            keyDown.post(tap: .cghidEventTap)
        }
        
        usleep(20_000)
        
        // Key up V
        if let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false) {
            keyUp.flags = .maskCommand
            keyUp.post(tap: .cghidEventTap)
        }
    }
    
    private func simulateEnter() {
        let source = CGEventSource(stateID: .hidSystemState)
        
        // Key down Enter - SIN modificadores (flags vacío)
        if let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x24, keyDown: true) { // 0x24 = Return/Enter
            keyDown.flags = []  // Asegurar que no hay modificadores
            keyDown.post(tap: .cghidEventTap)
        }
        
        usleep(20_000)
        
        // Key up Enter - SIN modificadores
        if let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x24, keyDown: false) {
            keyUp.flags = []  // Asegurar que no hay modificadores
            keyUp.post(tap: .cghidEventTap)
        }
    }
}

/// Acción de solo Pegar (Cmd+V)
class PasteAction: GestureAction {
    let id = "paste"
    let displayName = "Pegar (Cmd+V)"
    let description = "Pega el contenido del portapapeles"
    
    func execute() {
        let source = CGEventSource(stateID: .hidSystemState)
        
        if let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true) {
            keyDown.flags = .maskCommand
            keyDown.post(tap: .cghidEventTap)
        }
        
        usleep(20_000)
        
        if let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false) {
            keyUp.flags = .maskCommand
            keyUp.post(tap: .cghidEventTap)
        }
        
        print("📋 Pegar ejecutado")
    }
}

/// Acción de Clic + Pegar (sin Enter)
class ClickPasteAction: GestureAction {
    let id = "click_paste"
    let displayName = "Clic + Pegar"
    let description = "Hace clic y pega el contenido del portapapeles"
    
    func execute() {
        let mouseLocation = NSEvent.mouseLocation
        let screenHeight = NSScreen.main?.frame.height ?? 0
        let point = CGPoint(x: mouseLocation.x, y: screenHeight - mouseLocation.y)
        
        // Clic
        if let mouseDown = CGEvent(mouseEventSource: nil, mouseType: .leftMouseDown, mouseCursorPosition: point, mouseButton: .left) {
            mouseDown.post(tap: .cghidEventTap)
        }
        usleep(20_000)
        if let mouseUp = CGEvent(mouseEventSource: nil, mouseType: .leftMouseUp, mouseCursorPosition: point, mouseButton: .left) {
            mouseUp.post(tap: .cghidEventTap)
        }
        
        usleep(50_000)
        
        // Pegar
        let source = CGEventSource(stateID: .hidSystemState)
        if let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true) {
            keyDown.flags = .maskCommand
            keyDown.post(tap: .cghidEventTap)
        }
        usleep(20_000)
        if let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false) {
            keyUp.flags = .maskCommand
            keyUp.post(tap: .cghidEventTap)
        }
        
        print("📋 Clic + Pegar ejecutado")
    }
}
