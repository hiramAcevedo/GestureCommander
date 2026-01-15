#!/bin/bash
# Script para configurar inicio automático con LaunchAgent

APP_NAME="GestureCommander"
PROJECT_DIR="$(dirname "$0")/.."
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
PLIST_FILE="$LAUNCH_AGENTS_DIR/com.local.gesturecommander.plist"

# Determinar la ruta del ejecutable
if [ -f "$PROJECT_DIR/.build/release/$APP_NAME" ]; then
    EXECUTABLE="$PROJECT_DIR/.build/release/$APP_NAME"
elif [ -f "/usr/local/bin/$APP_NAME" ]; then
    EXECUTABLE="/usr/local/bin/$APP_NAME"
elif [ -f "$PROJECT_DIR/$APP_NAME.app/Contents/MacOS/$APP_NAME" ]; then
    EXECUTABLE="$PROJECT_DIR/$APP_NAME.app/Contents/MacOS/$APP_NAME"
else
    echo "❌ No se encontró el ejecutable. Compila primero con:"
    echo "   ./scripts/gesture build"
    exit 1
fi

# Convertir a ruta absoluta
EXECUTABLE="$(cd "$(dirname "$EXECUTABLE")" && pwd)/$(basename "$EXECUTABLE")"

echo "📦 Configurando inicio automático..."
echo "   Ejecutable: $EXECUTABLE"

# Crear directorio si no existe
mkdir -p "$LAUNCH_AGENTS_DIR"

# Crear el plist
cat > "$PLIST_FILE" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.local.gesturecommander</string>
    <key>ProgramArguments</key>
    <array>
        <string>$EXECUTABLE</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/tmp/gesture_commander.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/gesture_commander_error.log</string>
</dict>
</plist>
EOF

# Cargar el LaunchAgent
launchctl unload "$PLIST_FILE" 2>/dev/null
launchctl load "$PLIST_FILE"

echo "✅ LaunchAgent instalado"
echo ""
echo "GestureCommander ahora iniciará automáticamente al iniciar sesión."
echo ""
echo "Para desinstalar el inicio automático:"
echo "   launchctl unload $PLIST_FILE"
echo "   rm $PLIST_FILE"
