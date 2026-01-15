import Foundation
import Cocoa

// MARK: - Debug File Logger
private let debugLogPath = "/tmp/gesture_commander_debug.log"
private func debugLog(_ message: String) {
    let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
    let logMessage = "[\(timestamp)] \(message)\n"
    print(message)  // También al stdout
    
    if let data = logMessage.data(using: .utf8) {
        if FileManager.default.fileExists(atPath: debugLogPath) {
            if let handle = FileHandle(forWritingAtPath: debugLogPath) {
                handle.seekToEndOfFile()
                handle.write(data)
                handle.closeFile()
            }
        } else {
            FileManager.default.createFile(atPath: debugLogPath, contents: data)
        }
    }
}

// MARK: - Multitouch Private API Declarations
// Estas son las funciones del framework privado MultitouchSupport

typealias MTDeviceRef = UnsafeMutableRawPointer

struct MTPoint {
    var x: Float
    var y: Float
}

struct MTVector {
    var position: MTPoint
    var velocity: MTPoint
}

struct MTTouch {
    var frame: Int32
    var timestamp: Double
    var identifier: Int32
    var state: Int32          // 1=not touching, 2=starting, 3=hovering, 4=touching, 5=lifting, 6=?, 7=leaving
    var fingerID: Int32
    var handID: Int32
    var normalizedVector: MTVector
    var zTotal: Float
    var unknown1: Int32
    var angle: Float
    var majorAxis: Float
    var minorAxis: Float
    var absoluteVector: MTVector
    var unknown2: Int32
    var unknown3: Int32
    var zDensity: Float
}

// Callback type para eventos multitouch
// Usamos punteros opacos para compatibilidad con C
typealias MTContactCallbackFunction = @convention(c) (
    UnsafeMutableRawPointer,      // device
    UnsafeMutableRawPointer?,     // touches array
    Int32,                        // touch count
    Double,                       // timestamp
    Int32                         // frame
) -> Void

// Funciones del framework privado
@_silgen_name("MTDeviceCreateList")
func MTDeviceCreateList() -> Unmanaged<CFArray>?

@_silgen_name("MTRegisterContactFrameCallback")
func MTRegisterContactFrameCallback(_ device: MTDeviceRef, _ callback: MTContactCallbackFunction) -> Void

@_silgen_name("MTUnregisterContactFrameCallback")
func MTUnregisterContactFrameCallback(_ device: MTDeviceRef, _ callback: MTContactCallbackFunction) -> Void

@_silgen_name("MTDeviceStart")
func MTDeviceStart(_ device: MTDeviceRef, _ mode: Int32) -> Void

@_silgen_name("MTDeviceStop")
func MTDeviceStop(_ device: MTDeviceRef) -> Void

// MARK: - Gesture Types

enum GestureType: String, Codable, CaseIterable {
    // Gestos básicos
    case twoFingerDoubleTap = "2finger_2tap"
    case threeFingerDoubleTap = "3finger_2tap"
    case fourFingerDoubleTap = "4finger_2tap"
    case threeFingerTripleTap = "3finger_3tap"
    case fourFingerTripleTap = "4finger_3tap"
    case fiveFingerDoubleTap = "5finger_2tap"
    
    // Gestos con Ctrl
    case ctrlThreeFingerDoubleTap = "ctrl_3finger_2tap"
    case ctrlFourFingerDoubleTap = "ctrl_4finger_2tap"
    
    // Gestos con Cmd
    case cmdThreeFingerDoubleTap = "cmd_3finger_2tap"
    case cmdFourFingerDoubleTap = "cmd_4finger_2tap"
    
    // Gestos con Option/Alt
    case optThreeFingerDoubleTap = "opt_3finger_2tap"
    case optFourFingerDoubleTap = "opt_4finger_2tap"
    
    var description: String {
        switch self {
        case .twoFingerDoubleTap: return "2 dedos, 2 toques"
        case .threeFingerDoubleTap: return "3 dedos, 2 toques"
        case .fourFingerDoubleTap: return "4 dedos, 2 toques"
        case .threeFingerTripleTap: return "3 dedos, 3 toques"
        case .fourFingerTripleTap: return "4 dedos, 3 toques"
        case .fiveFingerDoubleTap: return "5 dedos, 2 toques"
        case .ctrlThreeFingerDoubleTap: return "Ctrl + 3 dedos, 2 toques"
        case .ctrlFourFingerDoubleTap: return "Ctrl + 4 dedos, 2 toques"
        case .cmdThreeFingerDoubleTap: return "Cmd + 3 dedos, 2 toques"
        case .cmdFourFingerDoubleTap: return "Cmd + 4 dedos, 2 toques"
        case .optThreeFingerDoubleTap: return "Opt + 3 dedos, 2 toques"
        case .optFourFingerDoubleTap: return "Opt + 4 dedos, 2 toques"
        }
    }
}

// MARK: - Keyboard Modifiers Helper

struct KeyboardModifiers {
    static var current: NSEvent.ModifierFlags {
        return NSEvent.modifierFlags
    }
    
    static var hasControl: Bool {
        return current.contains(.control)
    }
    
    static var hasCommand: Bool {
        return current.contains(.command)
    }
    
    static var hasOption: Bool {
        return current.contains(.option)
    }
    
    static var hasShift: Bool {
        return current.contains(.shift)
    }
    
    static var description: String {
        var parts: [String] = []
        if hasControl { parts.append("Ctrl") }
        if hasCommand { parts.append("Cmd") }
        if hasOption { parts.append("Opt") }
        if hasShift { parts.append("Shift") }
        return parts.isEmpty ? "" : parts.joined(separator: "+") + " + "
    }
}

// MARK: - Touch State Tracking

class TouchState {
    var activeTouchCount: Int = 0
    var lastTouchCount: Int = 0
    var maxTouchCount: Int = 0  // Máximo de dedos en este tap
    var tapSequence: [(fingerCount: Int, timestamp: Date)] = []
    var isTouching: Bool = false
    var touchStartTime: Date?
    
    // PARÁMETROS CONFIGURABLES
    let tapTimeout: TimeInterval = 0.6      // Tiempo máximo entre toques (600ms)
    let minTapDuration: TimeInterval = 0.01 // Duración mínima de un tap (10ms)
    let maxTapDuration: TimeInterval = 0.5  // Duración máxima de un tap (500ms) - más permisivo
    
    func reset() {
        tapSequence.removeAll()
        maxTouchCount = 0
    }
}

// MARK: - Multitouch Manager

class MultitouchManager {
    static let shared = MultitouchManager()
    
    private var devices: [MTDeviceRef] = []
    private var touchState = TouchState()
    private var isRunning = false
    
    // Debug mode
    var debugMode = true
    
    var onGestureDetected: ((GestureType) -> Void)?
    
    private init() {}
    
    func start() {
        guard !isRunning else { return }
        
        // Limpiar log anterior
        try? "".write(toFile: debugLogPath, atomically: true, encoding: .utf8)
        debugLog("🚀 Iniciando MultitouchManager...")
        
        // Obtener lista de dispositivos
        guard let deviceListUnmanaged = MTDeviceCreateList() else {
            debugLog("❌ MTDeviceCreateList() devolvió nil")
            debugLog("   Asegúrate de tener permisos de Accesibilidad")
            return
        }
        
        let deviceListRef = deviceListUnmanaged.takeRetainedValue()
        let deviceCount = CFArrayGetCount(deviceListRef)
        debugLog("📱 CFArray contiene \(deviceCount) dispositivo(s)")
        
        if deviceCount == 0 {
            debugLog("❌ Lista de dispositivos multitouch vacía")
            return
        }
        
        // Extraer dispositivos del CFArray
        devices = []
        for i in 0..<deviceCount {
            if let device = CFArrayGetValueAtIndex(deviceListRef, i) {
                devices.append(UnsafeMutableRawPointer(mutating: device))
            }
        }
        debugLog("📱 Dispositivos multitouch encontrados: \(devices.count)")
        
        for (index, device) in devices.enumerated() {
            MTRegisterContactFrameCallback(device, multitouchCallback)
            MTDeviceStart(device, 0)
            debugLog("   ✓ Dispositivo \(index + 1) registrado")
        }
        
        isRunning = true
        debugLog("✅ Multitouch monitoring iniciado")
        debugLog("   Parámetros:")
        debugLog("   - Tiempo entre toques: \(touchState.tapTimeout * 1000)ms")
        debugLog("   - Duración mín de tap: \(touchState.minTapDuration * 1000)ms")
        debugLog("   - Duración máx de tap: \(touchState.maxTapDuration * 1000)ms")
        debugLog("")
        
        if debugMode {
            debugLog("🔍 MODO DEBUG ACTIVADO - Toca el trackpad para ver eventos")
            debugLog("   Log en: \(debugLogPath)")
            debugLog("")
        }
    }
    
    func stop() {
        guard isRunning else { return }
        
        for device in devices {
            MTUnregisterContactFrameCallback(device, multitouchCallback)
            MTDeviceStop(device)
        }
        
        isRunning = false
        debugLog("⏹️ Multitouch monitoring detenido")
    }
    
    func processTouch(touchCount: Int, timestamp: Double) {
        let now = Date()
        let currentlyTouching = touchCount > 0
        let wasTouching = touchState.isTouching
        
        // Debug: mostrar cada cambio de estado
        if debugMode && touchCount != touchState.activeTouchCount {
            if touchCount > 0 {
                debugLog("👆 Dedos: \(touchCount)")
            }
        }
        
        // Limpiar toques antiguos (fuera del timeout)
        let oldCount = touchState.tapSequence.count
        touchState.tapSequence = touchState.tapSequence.filter {
            now.timeIntervalSince($0.timestamp) < touchState.tapTimeout
        }
        if debugMode && touchState.tapSequence.count != oldCount {
            debugLog("   🗑️ Secuencia limpiada (timeout)")
        }
        
        // Inicio de un nuevo toque
        if !wasTouching && currentlyTouching {
            touchState.touchStartTime = now
            touchState.maxTouchCount = touchCount
            if debugMode {
                debugLog("   ▶️ Inicio de toque")
            }
        }
        
        // Durante el toque, registrar el máximo de dedos
        if currentlyTouching {
            touchState.maxTouchCount = max(touchState.maxTouchCount, touchCount)
        }
        
        // Fin del toque (dedos levantados)
        if wasTouching && !currentlyTouching {
            let fingerCount = touchState.maxTouchCount
            
            // Verificar duración del tap
            var isValidTap = true
            if let startTime = touchState.touchStartTime {
                let duration = now.timeIntervalSince(startTime)
                
                if debugMode {
                    debugLog("   ⏱️ Duración: \(Int(duration * 1000))ms, Dedos: \(fingerCount)")
                }
                
                if duration < touchState.minTapDuration {
                    isValidTap = false
                    if debugMode {
                        debugLog("   ❌ Muy corto (< \(Int(touchState.minTapDuration * 1000))ms)")
                    }
                } else if duration > touchState.maxTapDuration {
                    isValidTap = false
                    if debugMode {
                        debugLog("   ❌ Muy largo (> \(Int(touchState.maxTapDuration * 1000))ms)")
                    }
                }
            }
            
            // Registrar el tap si es válido
            if isValidTap && fingerCount >= 2 {
                touchState.tapSequence.append((fingerCount: fingerCount, timestamp: now))
                
                if debugMode {
                    debugLog("   ✅ Tap registrado: \(fingerCount) dedos (secuencia: \(touchState.tapSequence.count) taps)")
                }
                
                checkForGesture()
            }
            
            touchState.maxTouchCount = 0
            touchState.touchStartTime = nil
        }
        
        touchState.isTouching = currentlyTouching
        touchState.activeTouchCount = touchCount
    }
    
    private func checkForGesture() {
        let sequence = touchState.tapSequence
        guard sequence.count >= 2 else { return }
        
        // Verificar que todos los taps tengan el mismo número de dedos
        let fingerCounts = sequence.map { $0.fingerCount }
        guard let firstCount = fingerCounts.first,
              fingerCounts.allSatisfy({ $0 == firstCount }) else {
            if debugMode {
                debugLog("   ⚠️ Dedos inconsistentes en secuencia: \(fingerCounts)")
            }
            return
        }
        
        let tapCount = sequence.count
        var detectedGesture: GestureType?
        
        // Capturar estado de modificadores
        let hasCtrl = KeyboardModifiers.hasControl
        let hasCmd = KeyboardModifiers.hasCommand
        let hasOpt = KeyboardModifiers.hasOption
        
        if debugMode && (hasCtrl || hasCmd || hasOpt) {
            debugLog("   ⌨️ Modificadores: \(KeyboardModifiers.description)")
        }
        
        // Primero verificar gestos con modificadores (tienen prioridad)
        if hasCtrl {
            switch (firstCount, tapCount) {
            case (3, 2):
                detectedGesture = .ctrlThreeFingerDoubleTap
            case (4, 2):
                detectedGesture = .ctrlFourFingerDoubleTap
            default:
                break
            }
        } else if hasCmd {
            switch (firstCount, tapCount) {
            case (3, 2):
                detectedGesture = .cmdThreeFingerDoubleTap
            case (4, 2):
                detectedGesture = .cmdFourFingerDoubleTap
            default:
                break
            }
        } else if hasOpt {
            switch (firstCount, tapCount) {
            case (3, 2):
                detectedGesture = .optThreeFingerDoubleTap
            case (4, 2):
                detectedGesture = .optFourFingerDoubleTap
            default:
                break
            }
        }
        
        // Si no hay modificadores o el gesto con modificador no está definido, usar gesto básico
        if detectedGesture == nil {
            switch (firstCount, tapCount) {
            case (2, 2):
                detectedGesture = .twoFingerDoubleTap
            case (3, 2):
                detectedGesture = .threeFingerDoubleTap
            case (4, 2):
                detectedGesture = .fourFingerDoubleTap
            case (3, 3):
                detectedGesture = .threeFingerTripleTap
            case (4, 3):
                detectedGesture = .fourFingerTripleTap
            case (5, 2):
                detectedGesture = .fiveFingerDoubleTap
            default:
                break
            }
        }
        
        if let gesture = detectedGesture {
            debugLog("🎉 ¡GESTO DETECTADO!: \(gesture.description)")
            touchState.reset()
            DispatchQueue.main.async { [weak self] in
                self?.onGestureDetected?(gesture)
            }
        }
    }
}

// Variable para contar callbacks (debug)
private var callbackCount = 0

// Callback global para multitouch (debe ser una función C)
private let multitouchCallback: MTContactCallbackFunction = { device, touches, touchCount, timestamp, frame in
    callbackCount += 1
    if callbackCount == 1 {
        debugLog("🎉 ¡Primer callback recibido! MultitouchSupport funciona")
    }
    MultitouchManager.shared.processTouch(touchCount: Int(touchCount), timestamp: timestamp)
}
