#!/bin/bash
# Script para ver el estado de GestureCommander

APP_NAME="GestureCommander"

echo "═══════════════════════════════════════════════════════════"
echo "           GestureCommander - Estado"
echo "═══════════════════════════════════════════════════════════"
echo ""

if pgrep -x "$APP_NAME" > /dev/null; then
    PID=$(pgrep -x "$APP_NAME")
    echo "Estado: ✅ CORRIENDO"
    echo "PID: $PID"
    echo ""
    echo "Uso de memoria:"
    ps -o pid,rss,%mem,command -p $PID | tail -1
else
    echo "Estado: ⏹️  DETENIDO"
fi

echo ""
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "Últimas líneas del log de debug:"
echo ""
if [ -f /tmp/gesture_commander_debug.log ]; then
    tail -10 /tmp/gesture_commander_debug.log
else
    echo "(No hay log disponible)"
fi
