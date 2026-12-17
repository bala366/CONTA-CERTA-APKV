#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tool="$ANDROID_HOME/build-tools/35.0.0/apksigner"
mkdir -p apk
if [[ ! "${CHAVE:-}" =~ ^[a-fA-F0-9]{32}:[A-Za-z0-9+/=]+$ ]]; then
  echo "::error::Configure CONTA_CERTA_CHAVE com o conteudo de CHAVE_WINDOWS.bat."
  exit 1
fi
export PASS="${CHAVE%%:*}"
printf '%s' "${CHAVE#*:}" | base64 --decode > "$tmp/app.p12"
unset CHAVE
out=apk/Conta_Certa_V054.apk
"$tool" sign --ks "$tmp/app.p12" --ks-type PKCS12 --ks-pass env:PASS --key-pass env:PASS --out "$out" projeto/app/build/outputs/apk/release/app-release-unsigned.apk
"$tool" verify --verbose --print-certs "$out"
