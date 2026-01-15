#!/bin/bash
# Script para desinstalar inicio automático

PLIST_FILE="$HOME/Library/LaunchAgents/com.local.gesturecommander.plist"

if [ -f "$PLIST_FILE" ]; then
    echo "🗑️  Desinstalando inicio automático..."
    launchctl unload "$PLIST_FILE" 2>/dev/null
    rm "$PLIST_FILE"
    echo "✅ Inicio automático desinstalado"
else
    echo "ℹ️  El inicio automático no estaba configurado"
fi
