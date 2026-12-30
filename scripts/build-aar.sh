#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
ndk_bin="${1:?Usage: bash scripts/build-aar.sh NDK_BIN}/"
target_dir="$(pwd)/target"
export CARGO_TARGET_DIR="$target_dir"
unset RUSTFLAGS CARGO_ENCODED_RUSTFLAGS
jni_entry="Java_ceui_pixiv_ui_bulk_NativeUgoiraGifEncoder_nativeEncodeGif"

build_abi() {
    local triple="$1" target_key="$2"
    local library="$target_dir/$triple/release/libshaft_ugoira.so"
    local flags="-C link-arg=-Wl,-z,max-page-size=16384 -C link-arg=-Wl,-z,common-page-size=16384"
    flags+=" -C link-arg=-Wl,-z,relro -C link-arg=-Wl,-z,now"

    env "CARGO_TARGET_${target_key}_LINKER=${ndk_bin}${triple}24-clang" \
        "CARGO_TARGET_${target_key}_RUSTFLAGS=$flags" \
        cargo build --release --locked --target "$triple"

    "${ndk_bin}llvm-readelf" --program-headers --wide "$library" |
        gawk '$1 == "LOAD" { count++; if (strtonum($NF) < 16384) bad = 1 }
             END { exit(count == 0 || bad) }'
    "${ndk_bin}llvm-nm" --dynamic --defined-only "$library" |
        awk -v entry="$jni_entry" '$NF == entry { found = 1 } END { exit(!found) }'
}

build_abi aarch64-linux-android AARCH64_LINUX_ANDROID
build_abi x86_64-linux-android X86_64_LINUX_ANDROID
cargo metadata --locked --format-version 1 | python3 scripts/package-aar.py
