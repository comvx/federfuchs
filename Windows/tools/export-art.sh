#!/bin/bash
# Run on macOS after changing the original Swift pixel art.
set -euo pipefail
cd "$(dirname "$0")/../.."
work="$(mktemp -d "${TMPDIR:-/tmp}/federfuchs-export.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
sources=()
for source in Sources/Federfuchs/Artwork/*.swift; do
    case "$source" in
        */StudioScene.swift) continue ;;
    esac
    sources+=("$source")
done
xcrun swiftc -swift-version 6 -default-isolation MainActor -O -whole-module-optimization \
    -parse-as-library "${sources[@]}" Windows/tools/ExportArt.swift -o "$work/export"
mkdir -p Windows/Federfuchs/Assets/Art
"$work/export" Windows/Federfuchs/Assets/Art/Studio.ffart
