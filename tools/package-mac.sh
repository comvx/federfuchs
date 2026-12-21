#!/bin/zsh
# Build a universal, locally signed bundle without reading or changing a save.
set -euo pipefail
cd "${0:A:h:h}"
scratch="$HOME/Library/Developer/Federfuchs"
mkdir -p "$scratch" Downloads
stage=$(mktemp -d "$scratch/package.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
app="$stage/Federfuchs.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
for arch in arm64 x86_64; do
    directory="$scratch/package-$arch"
    swift build -c release --triple "$arch-apple-macosx26.0" --scratch-path "$directory" \
        -Xswiftc -gnone -Xswiftc -file-prefix-map -Xswiftc "$PWD=."
    bin="$directory/release/Federfuchs"
    lipo "$bin" -verify_arch "$arch"
    cp "$bin" "$stage/$arch"
done
exe="$app/Contents/MacOS/Federfuchs"
lipo -create "$stage/arm64" "$stage/x86_64" -output "$exe"
lipo "$exe" -verify_arch arm64 x86_64
sed "s/__BUILD__/$(date -u +%Y%m%d%H%M)/" Info.plist.in > "$app/Contents/Info.plist"
plutil -lint "$app/Contents/Info.plist"
cp -X Resources/AppIcon.icns "$app/Contents/Resources/"
if [[ -f Resources/Assets.car ]]; then cp -X Resources/Assets.car "$app/Contents/Resources/"; fi
xattr -cr "$app"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --all-architectures "$app"
ditto -c -k --norsrc --keepParent "$app" "$stage/Federfuchs-macOS.zip"
ditto -x -k "$stage/Federfuchs-macOS.zip" "$stage/check"
codesign --verify --strict --all-architectures "$stage/check/Federfuchs.app"
cmp "$exe" "$stage/check/Federfuchs.app/Contents/MacOS/Federfuchs"
if [[ -e Downloads/Federfuchs.app ]]; then
    [[ $(plutil -extract CFBundleIdentifier raw -o - Downloads/Federfuchs.app/Contents/Info.plist) == com.federfuchs.desktop ]]
    mv Downloads/Federfuchs.app "$stage/previous.app"
fi
mv "$app" Downloads/
mv -f "$stage/Federfuchs-macOS.zip" Downloads/
echo "Downloads/Federfuchs.app · Downloads/Federfuchs-macOS.zip"
