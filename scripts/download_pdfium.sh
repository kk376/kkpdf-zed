#!/usr/bin/env bash
set -euo pipefail

# scripts/download_pdfium.sh
# Verified runtime downloader for Google Pdfium dynamic libraries.
# Source: bblanchon/pdfium-binaries (Chromium 8179)

VERSION="8179"
RELEASE_TAG="chromium%2F${VERSION}"
BASE_URL="https://github.com/bblanchon/pdfium-binaries/releases/download/${RELEASE_TAG}"

TARGET_DIR="${1:-${HOME}/.local/share/kkpdf-zed/lib}"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"

case "${OS}" in
    linux)
        case "${ARCH}" in
            x86_64)
                ARCHIVE="pdfium-linux-x64.tgz"
                EXPECTED_SHA256="b4766a6bf2856efbcc6c3cc7d6ae9022bdc6bb36ddc1acdd92d1f1873f773f4b"
                LIB_NAME="libpdfium.so"
                ;;
            aarch64|arm64)
                ARCHIVE="pdfium-linux-arm64.tgz"
                EXPECTED_SHA256="18bb6d568257b28d14f6c3b8bfb48caf73d4615b319ca4d43b424c2a03431d9f"
                LIB_NAME="libpdfium.so"
                ;;
            *)
                echo "Unsupported Linux architecture: ${ARCH}" >&2
                exit 1
                ;;
        esac
        ;;
    darwin)
        case "${ARCH}" in
            x86_64)
                ARCHIVE="pdfium-mac-x64.tgz"
                EXPECTED_SHA256="b29bbfe37efcad5b443fa3556c0485ec96fc1992d5b19d84df49d48fbed1d0d2"
                LIB_NAME="libpdfium.dylib"
                ;;
            arm64|aarch64)
                ARCHIVE="pdfium-mac-arm64.tgz"
                EXPECTED_SHA256="44b7c6f55dd33454d0909728bd0adf6c86a8e141b36f07a6b6f50e228e1dfb46"
                LIB_NAME="libpdfium.dylib"
                ;;
            *)
                echo "Unsupported macOS architecture: ${ARCH}" >&2
                exit 1
                ;;
        esac
        ;;
    msys*|mingw*|cygwin*|windows*)
        case "${ARCH}" in
            x86_64|amd64)
                ARCHIVE="pdfium-win-x64.tgz"
                EXPECTED_SHA256="836a77c9053f624839c66010cddea7b675628a36b8831d2330178bb169d241b6"
                LIB_NAME="pdfium.dll"
                ;;
            *)
                echo "Unsupported Windows architecture: ${ARCH}" >&2
                exit 1
                ;;
        esac
        ;;
    *)
        echo "Unsupported OS: ${OS}" >&2
        exit 1
        ;;
esac

echo "==> Target directory: ${TARGET_DIR}"
echo "==> Target asset:     ${ARCHIVE} (${LIB_NAME})"
echo "==> Expected SHA256:  ${EXPECTED_SHA256}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

ARCHIVE_PATH="${TMP_DIR}/${ARCHIVE}"

echo "==> Downloading from ${BASE_URL}/${ARCHIVE}..."
curl --proto '=https' --tlsv1.2 -fsSL "${BASE_URL}/${ARCHIVE}" -o "${ARCHIVE_PATH}"

echo "==> Verifying SHA256 checksum..."
if command -v sha256sum >/dev/null 2>&1; then
    ACTUAL_SHA256="$(sha256sum "${ARCHIVE_PATH}" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
    ACTUAL_SHA256="$(shasum -a 256 "${ARCHIVE_PATH}" | awk '{print $1}')"
else
    echo "ERROR: Neither sha256sum nor shasum is available for checksum verification" >&2
    exit 1
fi
if [[ "${ACTUAL_SHA256}" != "${EXPECTED_SHA256}" ]]; then
    echo "ERROR: SHA256 mismatch for ${ARCHIVE}!" >&2
    echo "  Expected: ${EXPECTED_SHA256}" >&2
    echo "  Actual:   ${ACTUAL_SHA256}" >&2
    exit 1
fi
echo "==> Checksum verified successfully."

mkdir -p "${TARGET_DIR}"

echo "==> Extracting ${LIB_NAME} to ${TARGET_DIR}..."
tar -xzf "${ARCHIVE_PATH}" -C "${TMP_DIR}"

install_atomic() {
    local src="$1"
    local dst="$2"
    local mode="$3"
    local tmp_dst
    tmp_dst="$(mktemp "${TARGET_DIR}/.$(basename "${dst}").XXXXXX")"
    cp -f "${src}" "${tmp_dst}"
    chmod "${mode}" "${tmp_dst}"
    mv -f "${tmp_dst}" "${dst}"
}

if [[ -f "${TMP_DIR}/bin/${LIB_NAME}" ]]; then
    install_atomic "${TMP_DIR}/bin/${LIB_NAME}" "${TARGET_DIR}/${LIB_NAME}" 755
elif [[ -f "${TMP_DIR}/lib/${LIB_NAME}" ]]; then
    install_atomic "${TMP_DIR}/lib/${LIB_NAME}" "${TARGET_DIR}/${LIB_NAME}" 755
elif [[ -f "${TMP_DIR}/${LIB_NAME}" ]]; then
    install_atomic "${TMP_DIR}/${LIB_NAME}" "${TARGET_DIR}/${LIB_NAME}" 755
else
    echo "ERROR: Could not find ${LIB_NAME} inside archive!" >&2
    exit 1
fi

if [[ -f "${TMP_DIR}/lib/${LIB_NAME}.lib" ]]; then
    install_atomic "${TMP_DIR}/lib/${LIB_NAME}.lib" "${TARGET_DIR}/${LIB_NAME}.lib" 644
fi

echo "==> Installed ${TARGET_DIR}/${LIB_NAME} successfully."
