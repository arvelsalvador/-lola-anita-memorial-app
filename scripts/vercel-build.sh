#!/usr/bin/env bash
set -euo pipefail

# Build Flutter Web on Vercel (Vercel build images do not preinstall Flutter).
FLUTTER_DIR="${HOME}/flutter"

if [ ! -d "${FLUTTER_DIR}/.git" ]; then
  echo "Installing Flutter (stable)..."
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
fi

export PATH="${FLUTTER_DIR}/bin:${PATH}"

flutter config --enable-web --no-analytics
flutter --version
flutter pub get

BUILD_ARGS=(
  build web --release
  --pwa-strategy=none
  --no-web-resources-cdn
  --base-href "/"
)

if [ -n "${SUPABASE_URL:-}" ]; then
  BUILD_ARGS+=(--dart-define="SUPABASE_URL=${SUPABASE_URL}")
fi

if [ -n "${SUPABASE_PUBLISHABLE_KEY:-}" ]; then
  BUILD_ARGS+=(--dart-define="SUPABASE_PUBLISHABLE_KEY=${SUPABASE_PUBLISHABLE_KEY}")
fi

flutter "${BUILD_ARGS[@]}"

# Resolve Open Graph / Twitter URLs to the live Vercel domain at build time.
SITE_HOST="${VERCEL_PROJECT_PRODUCTION_URL:-${VERCEL_URL:-}}"
if [ -n "${SITE_HOST}" ] && [ -f "build/web/index.html" ]; then
  SITE_URL="https://${SITE_HOST}"
  sed -i "s|content=\"/\"|content=\"${SITE_URL}/\"|g; s|content=\"/og-image.jpg\"|content=\"${SITE_URL}/og-image.jpg\"|g" build/web/index.html
fi
