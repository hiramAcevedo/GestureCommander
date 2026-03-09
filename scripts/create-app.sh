#!/bin/bash
# Script para crear GestureCommander.app

APP_NAME="GestureCommander"
PROJECT_DIR="$(dirname "$0")/.."
BUILD_DIR="$PROJECT_DIR/.build/release"
APP_DIR="$PROJECT_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "🔨 Compilando en modo release..."
cd "$PROJECT_DIR"
swift build -c release

if [ $? -ne 0 ]; then
    echo "❌ Error de compilación"
    exit 1
fi

echo "📦 Creando bundle $APP_NAME.app..."

# Limpiar bundle anterior si existe
rm -rf "$APP_DIR"

# Crear estructura de directorios
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Copiar ejecutable
cp "$BUILD_DIR/$APP_NAME" "$MACOS_DIR/"

# Crear Info.plist
cat > "$CONTENTS_DIR/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>es</string>
    <key>CFBundleExecutable</key>
    <string>GestureCommander</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.local.gesturecommander</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>GestureCommander</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>© 2024 GestureCommander</string>
    <key>NSScreenCaptureUsageDescription</key>
    <string>GestureCommander necesita acceso a grabación de pantalla para capturar screenshots con gestos del trackpad.</string>
    <key>NSAppleEventsUsageDescription</key>
    <string>GestureCommander necesita controlar otras aplicaciones para ejecutar acciones del sistema.</string>
</dict>
</plist>
EOF

# Crear PkgInfo
echo -n "APPL????" > "$CONTENTS_DIR/PkgInfo"

echo "✅ Bundle creado: $APP_DIR"
echo ""
echo "Para usar la app:"
echo "  1. Arrastra $APP_NAME.app a /Applications"
echo "  2. Abre la app desde Finder o Spotlight"
echo "  3. Da permisos de Accesibilidad cuando se solicite"
echo ""
echo "Para que inicie automáticamente:"
echo "  1. Abre Preferencias del Sistema > General > Ítems de inicio"
echo "  2. Agrega $APP_NAME.app"
