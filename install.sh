#!/bin/bash
# Builds T3^2 (an unofficial build of T3 Code with File > New Window)
# and installs it beside the regular T3 Code app. Nothing here uses sudo.
set -euo pipefail

COMMIT=4fe0441efdaeb2ec863a45843ddb86fc5cbf0835
REPO=https://github.com/pingdotgg/t3code.git
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCHES="$HERE/patches"
NODE_VERSION=26.15.1
PNPM_VERSION=12.26.0
WORK="$HOME/t3-multi-window-build"
SRC="$WORK/src"
APP_NAME="T3^2.app"
DEST="/Applications/$APP_NAME"
OLD_DEST="/Applications/T3 Code Multi-Window.app"

step() { printf '\n==> %s\n' "$1"; }
die() { printf '\nStopped: %s\n' "$1" >&2; exit 1; }

[ "$(uname -s)" = Darwin ] || die "this installer is for macOS."
xcode-select -p >/dev/null 2>&1 || die "Apple's Command Line Tools are missing. Run: xcode-select --install"
[ ! -e "$DEST" ] || die "$DEST already exists. Quit it and move it to the Trash, then run this again."
# Same app ID and data folder, so the two must not run side by side.
[ ! -e "$OLD_DEST" ] || die "$OLD_DEST is the old name of this app. Quit it and move it to the Trash, then run this again. Your data is kept."
FREE_GB=$(df -g "$HOME" | awk 'NR==2 {print $4}')
[ "$FREE_GB" -ge 12 ] || die "about 12 GB of free disk space is needed; you have ${FREE_GB} GB."

# Settings inherited from T3 Code's own terminal would end up in the build.
for v in $(env | cut -d= -f1 | grep -E '^(T3CODE_|VITE_|CSC_|APPLE_)|^(ELECTRON_RUN_AS_NODE|GITHUB_REPOSITORY)$' || true); do unset "$v"; done

if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ]; then
  ARCH=arm64; RUST_ARCH=aarch64
  NODE_SHA=61736b6519adcc3142aba5a7cffe0763cd750f96b58a27ea4c95f109d9fe6515
else
  ARCH=x64; RUST_ARCH=x86_64
  NODE_SHA=e03baed9ebdf74d98987bff133984d3546458ace517fe6669c6e995ff0c61a32
fi
mkdir -p "$WORK"

step "1/6 Getting private copies of Node and pnpm"
if [ ! -x "$WORK/node/bin/node" ]; then
  curl -fsSL "https://nodejs.org/dist/v$NODE_VERSION/node-v$NODE_VERSION-darwin-$ARCH.tar.gz" -o "$WORK/node.tar.gz"
  echo "$NODE_SHA  $WORK/node.tar.gz" | shasum -a 256 -c - || die "the Node download did not match its checksum."
  rm -rf "$WORK/node.partial"; mkdir "$WORK/node.partial"
  tar -xzf "$WORK/node.tar.gz" -C "$WORK/node.partial" --strip-components 1
  mv "$WORK/node.partial" "$WORK/node"
fi
export PATH="$SRC/node_modules/.bin:$WORK/node/bin:$WORK/pnpm/node_modules/.bin:$PATH:$HOME/.cargo/bin"
[ -x "$WORK/pnpm/node_modules/.bin/pnpm" ] || npm install --silent --prefix "$WORK/pnpm" "pnpm@$PNPM_VERSION"

step "2/6 Checking for Rust"
if ! cargo --version 2>/dev/null; then
  export RUSTUP_HOME="$WORK/rustup" CARGO_HOME="$WORK/cargo"
  export PATH="$CARGO_HOME/bin:$PATH"
  if ! cargo --version 2>/dev/null; then
    URL="https://static.rust-lang.org/rustup/dist/$RUST_ARCH-apple-darwin/rustup-init"
    curl -fsSL "$URL" -o "$WORK/rustup-init"
    RUST_SHA=$(curl -fsSL "$URL.sha256" | awk '{print $1}')
    echo "$RUST_SHA  $WORK/rustup-init" | shasum -a 256 -c - || die "the Rust download did not match its checksum."
    chmod +x "$WORK/rustup-init"
    "$WORK/rustup-init" -y --no-modify-path --profile minimal
  fi
fi

step "3/6 Downloading the source"
[ -d "$SRC/.git" ] || git clone --filter=blob:none --no-checkout "$REPO" "$SRC"
cd "$SRC"
git cat-file -e "$COMMIT^{commit}" 2>/dev/null || git fetch origin "$COMMIT"
git checkout --quiet --force --detach "$COMMIT"

# The build folder is ours, so leftovers from an earlier run can go. This keeps node_modules.
git clean -fdq
git apply "$PATCHES/1-new-window.patch"
# Its own name, ID and data folder, so it cannot touch the regular app's.
git apply "$PATCHES/2-separate-app.patch"
cp "$HERE/icon/icon.png" assets/prod/black-macos-1024.png
# macOS 26 prefers a compiled icon, which only Xcode 26 or newer can make. Without one, use the plain icon.
rm -rf "$WORK/icon"; mkdir "$WORK/icon"
xcrun actool "$HERE/icon/app-icon.icon" --compile "$WORK/icon" --app-icon app-icon \
  --output-partial-info-plist "$WORK/icon/partial.plist" --target-device mac --platform macosx \
  --minimum-deployment-target 26.0 >"$WORK/icon/actool.log" 2>&1 || true
if [ -s "$WORK/icon/Assets.car" ] && [ -s "$WORK/icon/app-icon.icns" ]; then
  cp "$WORK/icon/Assets.car" assets/prod/Assets.car
else
  rm assets/prod/Assets.car
  sed -i '' '/CFBundleIconName: "app-icon"/d' scripts/build-desktop-artifact.ts
fi

step "4/6 Installing dependencies"
pnpm install --frozen-lockfile

step "5/6 Building (log: $WORK/build.log)"
rm -rf "$WORK/release"
node scripts/build-desktop-artifact.ts --platform mac --target dir --arch "$ARCH" --output-dir "$WORK/release" >"$WORK/build.log" 2>&1 ||
  { tail -40 "$WORK/build.log"; die "the build failed. The full log is $WORK/build.log"; }

BUILT=$(find "$WORK/release" -maxdepth 2 -name "$APP_NAME" -type d | head -1)
[ -n "$BUILT" ] || die "the build finished, but no app was found in $WORK/release."
ID=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$BUILT/Contents/Info.plist")
[ "$ID" = local.t3code.multi-window ] || die "the built app has an unexpected ID ($ID), so it was not installed."
codesign --verify --deep --strict "$BUILT" || die "the built app's signature is not valid."

step "6/6 Installing"
# Without this marker, the first launch adds a `t3` command that could replace the regular app's.
mkdir -p -m 700 "$HOME/.t3-multi-window/userdata"
touch "$HOME/.t3-multi-window/userdata/cli-command-first-launch"
ditto "$BUILT" "$DEST"
open -a "$DEST"

printf '\nDone. T3^2 is in Applications and opening now.\nTo free up space, you can delete %s\n' "$WORK"
