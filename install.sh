#!/bin/bash
set -euo pipefail
umask 077

OWNER="hoabba3i-dev"
REPO_NAME="bub-tunnel-releases"
REPO="https://github.com/${OWNER}/${REPO_NAME}"
LATEST_URL="${REPO}/releases/latest"
INSTALL_DIR="/opt/bub-tunnel"
BIN_DIR="/usr/local/bin"
LOG_FILE="/var/log/bub-tunnel/install.log"
TMP=""
PROGRESS=0

ANSI_RESET='\033[0m'
ANSI_YELLOW='\033[33m'
ANSI_GREEN='\033[32m'
ANSI_RED='\033[31m'
PROGRESS_WIDTH=36

cleanup() {
    if [ -n "${TMP:-}" ] && [ -d "${TMP:-}" ]; then rm -rf "$TMP"; fi
}
render_progress() {
    local color="$1" filled empty
    filled=$((PROGRESS * PROGRESS_WIDTH / 100))
    empty=$((PROGRESS_WIDTH - filled))
    printf '\r%bInstalling BUB  [' "$color"
    printf '%*s' "$filled" '' | tr ' ' '='
    printf '%*s' "$empty" ''
    printf '] %3d%%%b' "$PROGRESS" "$ANSI_RESET"
}

abort_install() {
    printf 'ERROR: %s\n' "$*" >&2
    return 1
}

fail() {
    local rc=$?
    render_progress "$ANSI_RED" >&2
    printf '\n\n%bInstallation failed.%b\nLog: %s\n' "$ANSI_RED" "$ANSI_RESET" "$LOG_FILE" >&2
    exit "$rc"
}
trap cleanup EXIT
trap fail ERR

if [ "$(id -u)" != "0" ]; then
    abort_install "Please run as root."
fi
# Fresh installation only. Rust's authenticated durable recovery remains
# available after an interrupted installation; Go never used this journal.
if [[ ! -f "$BIN_DIR/.bub-install.pending.json" ]]; then
    for existing in "$BIN_DIR/bub" "$BIN_DIR/bub-server" "$BIN_DIR/bub-client" "$BIN_DIR/bub-control-center" "$INSTALL_DIR/VERSION" /etc/bub-tunnel/tunnels /etc/bub-control-center.env /etc/bub-control-agent.env; do
        if [[ -e "$existing" || -L "$existing" ]]; then
            abort_install "Existing BUB installation detected. Uninstall it first; use Manager Update for installed Rust releases."
        fi
    done
fi
# Bootstrap logging must never follow a hostile link or block on a FIFO.
# Python 3 is a bootstrap prerequisite, before package installation starts.
export DEBIAN_FRONTEND=noninteractive
BOOTSTRAP_APT_UPDATED=0
if [[ ! -x /usr/bin/python3 ]]; then
    printf 'Preparing installer prerequisites...\n'
    apt-get update
    apt-get install -y --no-install-recommends python3
    BOOTSTRAP_APT_UPDATED=1
fi
/usr/bin/python3 -I - "$LOG_FILE" <<'BUB_LOG_SETUP'
import os, pathlib, stat, sys
path = pathlib.Path(sys.argv[1])
current = pathlib.Path("/")
for part in path.parent.parts[1:]:
    current /= part
    try:
        current.mkdir(mode=0o700)
    except FileExistsError:
        pass
    meta = current.lstat()
    if not stat.S_ISDIR(meta.st_mode) or meta.st_uid != 0 or meta.st_mode & 0o022:
        raise ValueError("unsafe installer log directory")
fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_NOFOLLOW | os.O_NONBLOCK, 0o600)
try:
    meta = os.fstat(fd)
    if not stat.S_ISREG(meta.st_mode) or meta.st_uid != 0 or meta.st_nlink != 1:
        raise ValueError("unsafe installer log file")
    os.fchmod(fd, 0o600)
    os.ftruncate(fd, 0)
finally:
    os.close(fd)
BUB_LOG_SETUP
exec 3>>"$LOG_FILE"

progress_to() {
    local target="$1"
    while [ "$PROGRESS" -lt "$target" ]; do
        PROGRESS=$((PROGRESS + 1))
        render_progress "$ANSI_YELLOW"
        sleep 0.015
    done
}

printf '\033[2J\033[H'
printf 'BUB Tunnel Installer\n\n'
printf 'Installing...\n\n'
progress_to 3

if [ "$(id -u)" != "0" ]; then
    abort_install "Please run as root."
fi
export DEBIAN_FRONTEND=noninteractive

if [[ "$BOOTSTRAP_APT_UPDATED" == 0 ]]; then
    apt-get update >&3 2>&1
fi
apt-get install -y ca-certificates curl iproute2 iptables tar coreutils python3 openssl python3-cryptography >&3 2>&1
progress_to 25

ARCH="$(dpkg --print-architecture)"
case "$ARCH" in
    amd64) RELEASE_ARCH="amd64" ;;
    arm64) RELEASE_ARCH="arm64" ;;
    *) abort_install "Unsupported architecture: $ARCH" ;;
esac

LATEST_EFFECTIVE="$(curl -fsSL -o /dev/null -w '%{url_effective}' "$LATEST_URL" 2>>"$LOG_FILE")"
REPO_REF="${LATEST_EFFECTIVE##*/}"
if [[ ! "$REPO_REF" =~ ^rust-v[1-9][0-9]*\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
    abort_install "No compatible Rust release published. Go releases cannot be installed by this installer."
fi
progress_to 38

ASSET_CANDIDATES=(
    "bub-${REPO_REF}-linux-${RELEASE_ARCH}.tar.gz"
)
TMP="$(mktemp -d /tmp/bub-install.XXXXXX)"
mkdir -p "$TMP/extracted"
ASSET_NAME=""
for CANDIDATE in "${ASSET_CANDIDATES[@]}"; do
    ASSET_URL="${REPO}/releases/download/${REPO_REF}/${CANDIDATE}"
    if curl -fsSL --retry 2 --retry-delay 1 "$ASSET_URL" -o "$TMP/release.tar.gz" >&3 2>&1; then
        ASSET_NAME="$CANDIDATE"
        break
    fi
done
if [ -z "$ASSET_NAME" ]; then
    abort_install "No compatible release asset found for $REPO_REF / $RELEASE_ARCH"
fi

# GitHub metadata transports the independently signed ReleaseAuth body. Its
# API checksum is not a substitute for that signature. Never run staged code
# until the exact archive bytes have passed the pinned ReleaseAuth verifier.
RELEASE_API="https://api.github.com/repos/${OWNER}/${REPO_NAME}/releases/tags/${REPO_REF}"
RELEASE_JSON="$TMP/release.json"
curl -fsSL --retry 2 --retry-delay 1 \
    -H 'Accept: application/vnd.github+json' \
    -H 'X-GitHub-Api-Version: 2022-11-28' \
    "$RELEASE_API" -o "$RELEASE_JSON" >&3 2>&1
/usr/bin/python3 -I - "$RELEASE_JSON" "$ASSET_NAME" "$TMP/release.tar.gz" "$TMP" <<'BUB_RELEASE_VERIFIER' >&3 2>&1
"""Installer bootstrap verifier. No archive code executes before ReleaseAuth.

The two public trust anchors and signed-body normalization match releaseauth.rs.
This script is embedded verbatim in install.sh; it never accepts a key override.
"""
import base64
import hashlib
import io
import json
import os
import pathlib
import sys
import tarfile
from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

RELEASE_KEYS = (
    "73630b917f817a1b07f460a12e92b901f17a2575b1e2f4eaa2ad345e8042e219",
    "f57addfdbbbedfcdd03a5dd4b0ca1ddbfa9b2c55dc8ff3a2813d550ea4730e8e",
)
BINARIES = {"bub", "bub-server", "bub-client", "bub-control-center"}


def authenticate(body, asset, archive, workspace):
    lines = body.replace("\r\n", "\n").split("\n")
    start = next(i for i, line in enumerate(lines)
                 if line.strip() == "BUB-RELEASE-MANIFEST-v1") + 1
    entries = []
    signature = None
    for raw in lines[start:]:
        line = raw.strip()
        if line.startswith("BUB-RELEASE-SIGNATURE "):
            signature = base64.b64decode(line.split(" ", 1)[1] + "==", validate=True)
            break
        if not line:
            continue
        fields = line.split()
        if len(fields) != 2 or len(fields[0]) != 64:
            raise ValueError("invalid signed release manifest")
        bytes.fromhex(fields[0])
        entries.append((fields[0].lower(), fields[1]))
    if signature is None or len(signature) != 64 or len(entries) != 2:
        raise ValueError("incomplete signed release metadata")
    message = b"BUB-RELEASE-MANIFEST-v1\0" + "".join(
        f"{digest}  {name}\n" for digest, name in entries).encode()
    verified = False
    for public_hex in RELEASE_KEYS:
        try:
            Ed25519PublicKey.from_public_bytes(bytes.fromhex(public_hex)).verify(signature, message)
        except InvalidSignature:
            continue
        verified = True
        break
    if not verified:
        raise ValueError("independent ReleaseAuth signature verification failed")
    expected = next(digest for digest, name in entries if name == asset)
    if not archive or hashlib.sha256(archive).hexdigest() != expected:
        raise ValueError("authenticated archive SHA256 mismatch")


def extract(archive, stage):
    seen = set()
    allowed = BINARIES | {"integrity.manifest", "bub-manager.sh"}
    total = 0
    with tarfile.open(fileobj=io.BytesIO(archive), mode="r:gz") as tf:
        for member in tf:
            path = pathlib.PurePosixPath(member.name)
            if (not member.isfile() or path.is_absolute() or ".." in path.parts
                    or "\\" in member.name or not path.parts
                    or any(p in ("", ".") for p in member.name.split("/"))):
                raise ValueError("unsafe archive entry")
            name = path.name
            limit = 65536 if name in ("integrity.manifest", "bub-manager.sh") else 128 * 1024 * 1024
            if name not in allowed or name in seen or not 0 < member.size <= limit:
                raise ValueError("invalid release entry")
            total += member.size
            if total > 512 * 1024 * 1024:
                raise ValueError("release size limit")
            source = tf.extractfile(member)
            with (stage / name).open("xb") as dest:
                remaining = member.size
                while remaining:
                    chunk = source.read(min(65536, remaining))
                    if not chunk:
                        raise ValueError("truncated release entry")
                    dest.write(chunk)
                    remaining -= len(chunk)
            os.chmod(stage / name, 0o644 if name == "integrity.manifest" else 0o755)
            seen.add(name)
    if not BINARIES | {"integrity.manifest"} <= seen:
        raise ValueError("missing binaries or integrity.manifest")


def main():
    metadata, asset, archive_path, workspace = sys.argv[1:]
    workspace = pathlib.Path(workspace)
    body = json.loads(pathlib.Path(metadata).read_text())["body"]
    # Limit before and during read, including replacement/growth of the source.
    with open(archive_path, "rb") as file:
        archive = file.read(512 * 1024 * 1024 + 1)
    if len(archive) > 512 * 1024 * 1024:
        raise ValueError("archive exceeds size limit")
    authenticate(body, asset, archive, workspace)
    (workspace / "release.body").write_text(body)
    extract(archive, workspace / "extracted")
    print("RELEASEAUTH_ARCHIVE=PASS")


if __name__ == "__main__":
    main()
BUB_RELEASE_VERIFIER
progress_to 80

# The independently authenticated bub now performs its normal Anti-Patch
# startup check using its embedded integrity key and these exact staged bytes.
# The Rust path repeats archive authentication and verifies the whole staged
# generation before touching installed files. Recovery uses this same entry,
# even when an interrupted install made the live binaries fail closed.
NORMALIZED_VERSION="${REPO_REF#rust-v}"
BUB_INTEGRITY_MANIFEST_FILE="$TMP/extracted/integrity.manifest" \
BUB_INTEGRITY_ROOT="$TMP/extracted" \
    "$TMP/extracted/bub" install-staged "$TMP/release.body" "$ASSET_NAME" \
    "$TMP/release.tar.gz" "$TMP/extracted" "$NORMALIZED_VERSION" >&3 2>&1
hash -r 2>/dev/null || true
progress_to 100
render_progress "$ANSI_GREEN"

printf '\n\n%bBUB Tunnel %s installed successfully.%b\n' "$ANSI_GREEN" "$REPO_REF" "$ANSI_RESET"
# When this script is piped from curl, stdin is not the user's terminal.
cleanup
TMP=""
exec 3>&-
if [[ -t 1 ]] && ( : </dev/tty ) 2>/dev/null; then
    printf 'Press Enter to open BUB Manager...'
    if IFS= read -r _ </dev/tty; then
        exec "$BIN_DIR/bub" </dev/tty
    fi
fi
printf '\nRun bub to open BUB Manager.\n' 
