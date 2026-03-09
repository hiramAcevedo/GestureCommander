#!/bin/bash
# Script para instalar GestureCommander.app en /Applications

APP_NAME="GestureCommander"
PROJECT_DIR="$(dirname "$0")/.."
LOCAL_APP="$PROJECT_DIR/$APP_NAME.app"
INSTALLED_APP="/Applications/$APP_NAME.app"

echo "📦 Instalando $APP_NAME..."

# Compilar si es necesario
if [ ! -d "$LOCAL_APP" ]; then
    echo "🔨 Compilando primero..."
    "$PROJECT_DIR/scripts/create-app.sh"
fi

# Detener si está corriendo
if pgrep -x "$APP_NAME" > /dev/null; then
    echo "⏹️  Deteniendo instancia actual..."
    pkill -x "$APP_NAME"
    sleep 1
fi

# Hacer backup si existe
if [ -d "$INSTALLED_APP" ]; then
    echo "🔄 Actualizando instalación existente..."
    rm -rf "$INSTALLED_APP"
fi

# Copiar a /Applications
cp -R "$LOCAL_APP" "$INSTALLED_APP"

if [ -d "$INSTALLED_APP" ]; then
    echo ""
    echo "✅ Instalado en: $INSTALLED_APP"
    echo ""
    echo "⚠️  IMPORTANTE - Permisos:"
    echo "   Si es la primera vez o actualizaste la app:"
    echo ""
    echo "   1. Abre: Configuración del Sistema → Privacidad y Seguridad"
    echo "   2. Ve a 'Accesibilidad'"
    echo "   3. Quita entradas antiguas de GestureCommander"
    echo "   4. Agrega: /Applications/GestureCommander.app"
    echo ""
    echo "   5. Ve a 'Grabación de Pantalla' (para capturas)"
    echo "   6. Agrega: /Applications/GestureCommander.app"
    echo ""
    echo "Para iniciar:"
    echo "   open /Applications/GestureCommander.app"
    echo "   o desde Launchpad/Spotlight"
else
    echo "❌ Error al instalar"
    exit 1
fi
