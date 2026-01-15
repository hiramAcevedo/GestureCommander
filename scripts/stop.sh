#!/bin/bash
# Script para detener GestureCommander

APP_NAME="GestureCommander"

if pgrep -x "$APP_NAME" > /dev/null; then
    PID=$(pgrep -x "$APP_NAME")
    echo "⏹️  Deteniendo $APP_NAME (PID: $PID)..."
    pkill -x "$APP_NAME"
    sleep 1
    
    if pgrep -x "$APP_NAME" > /dev/null; then
        echo "⚠️  Forzando cierre..."
        pkill -9 -x "$APP_NAME"
    fi
    
    echo "✅ $APP_NAME detenido"
else
    echo "ℹ️  $APP_NAME no está corriendo"
fi
