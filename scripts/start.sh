#!/bin/bash
# Script para iniciar GestureCommander

APP_NAME="GestureCommander"
APP_PATH="$(dirname "$0")/../.build/release/$APP_NAME"
DEBUG_APP_PATH="$(dirname "$0")/../.build/debug/$APP_NAME"

# Verificar si ya está corriendo
if pgrep -x "$APP_NAME" > /dev/null; then
    echo "⚠️  $APP_NAME ya está corriendo (PID: $(pgrep -x $APP_NAME))"
    exit 1
fi

# Buscar el ejecutable
if [ -f "$APP_PATH" ]; then
    EXECUTABLE="$APP_PATH"
elif [ -f "$DEBUG_APP_PATH" ]; then
    EXECUTABLE="$DEBUG_APP_PATH"
    echo "⚠️  Usando versión debug (para release: swift build -c release)"
else
    echo "❌ No se encontró el ejecutable. Compila primero con:"
    echo "   swift build -c release"
    exit 1
fi

echo "🚀 Iniciando $APP_NAME..."
nohup "$EXECUTABLE" > /tmp/gesture_commander.log 2>&1 &
sleep 1

if pgrep -x "$APP_NAME" > /dev/null; then
    echo "✅ $APP_NAME iniciado correctamente (PID: $(pgrep -x $APP_NAME))"
    echo "   Log: /tmp/gesture_commander.log"
    echo "   Debug: /tmp/gesture_commander_debug.log"
else
    echo "❌ Error al iniciar $APP_NAME"
    echo "   Revisa el log: /tmp/gesture_commander.log"
    exit 1
fi
