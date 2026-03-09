#!/bin/bash
# Script para iniciar GestureCommander

APP_NAME="GestureCommander"
INSTALLED_APP="/Applications/GestureCommander.app"
LOCAL_APP="$(dirname "$0")/../GestureCommander.app"

# Verificar si ya está corriendo
if pgrep -x "$APP_NAME" > /dev/null; then
    echo "⚠️  $APP_NAME ya está corriendo (PID: $(pgrep -x $APP_NAME))"
    exit 1
fi

# Preferir la versión instalada en /Applications (tiene permisos)
if [ -d "$INSTALLED_APP" ]; then
    echo "🚀 Iniciando $APP_NAME desde /Applications..."
    open "$INSTALLED_APP"
elif [ -d "$LOCAL_APP" ]; then
    echo "🚀 Iniciando $APP_NAME local..."
    echo "⚠️  Nota: Para evitar problemas de permisos, instala con:"
    echo "   ./scripts/install-app.sh"
    open "$LOCAL_APP"
else
    echo "❌ No se encontró GestureCommander.app"
    echo "   Compila primero con: ./scripts/create-app.sh"
    exit 1
fi

sleep 2

if pgrep -x "$APP_NAME" > /dev/null; then
    echo "✅ $APP_NAME iniciado correctamente (PID: $(pgrep -x $APP_NAME))"
    echo "   Log: /tmp/gesture_commander_debug.log"
else
    echo "❌ Error al iniciar $APP_NAME"
    echo "   Puede que necesites dar permisos de Accesibilidad"
    exit 1
fi
