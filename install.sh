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
# Fresh install or authenticated Rust recovery. A harmless leftover directory
# is not an installation. Never remove user files to pass this preflight.
bub_path_exists() { [[ -e "$1" || -L "$1" ]]; }
bub_block() {
    abort_install "Existing BUB installation or protected path detected: $1. Active Go or incomplete/unverified product state cannot be overwritten."
}
bub_safe_regular() {
    [[ ! -L "$1" && -f "$1" && $(stat -c '%u:%h' -- "$1") == 0:1 ]]
}
bub_safe_empty_directory() {
    local entry mode
    [[ ! -L "$1" && -d "$1" && $(stat -c '%u' -- "$1") == 0 ]] || return 1
    mode=$(stat -c '%a' -- "$1") || return 1
    (( (8#$mode & 0022) == 0 )) || return 1
    entry=$(find "$1" -mindepth 1 -maxdepth 1 -printf x -quit) || return 1
    [[ -z "$entry" ]]
}
# An inactive incomplete installation may retain a Control Center and a known Manager launcher.
# Never execute it, guess its provenance, or silently overwrite it.
# Invoking the installer authorizes automatic backup of strictly classified
# inactive residue. Existing installations and unknown paths remain protected.
# Retain the former optional argument for compatibility; no prompt is needed.
if [[ $# -ne 0 && ! ( $# -eq 1 && "$1" == --recover-orphan-control-center ) ]]; then
    abort_install 'Unknown installer argument.'
fi
bub_orphan_regular() {
    local p="$1" mode magic
    bub_safe_regular "$p" || return 1
    mode=$(stat -c '%a' -- "$p") || return 1
    (( (8#$mode & 07022) == 0 && (8#$mode & 0100) != 0 )) || return 1
    magic=$(od -An -N4 -tx1 -- "$p" | tr -d ' \n') || return 1
    [[ "$magic" == 7f454c46 ]]
}
# Only an exact, known forwarding script (never a generic executable) is recoverable.
bub_orphan_manager_regular() {
    local p="$1" mode
    bub_safe_regular "$p" || return 1
    mode=$(stat -c '%a' -- "$p") || return 1
    (( (8#$mode & 07022) == 0 && (8#$mode & 0100) != 0 )) || return 1
    [[ $(stat -c '%s' -- "$p") == 41 ]] || return 1
    cmp -s -- "$p" <(printf '%s\n' '#!/bin/bash' 'exec /usr/local/bin/bub "$@"')
}
bub_orphan_any() {
    bub_path_exists "$BIN_DIR/bub-control-center" || bub_path_exists "$BIN_DIR/bub-manager"
}
bub_orphan_identity() {
    local p
    for p in "$BIN_DIR/bub-control-center" "$BIN_DIR/bub-manager"; do
        if bub_path_exists "$p"; then
            stat -c '%d:%i:%s:%y:%z:%a:%u:%h' -- "$p" || return 1
        else
            printf 'ABSENT\n'
        fi
    done
}
bub_orphan_state_check() {
    local p units
    for p in /etc/bub-control-center /etc/bub-control-agent /var/lib/bub-control-agent /opt/bub-control-center /opt/bub-control-agent; do
        if bub_path_exists "$p"; then bub_block "$p"; return 1; fi
    done
    if [[ -d /run/systemd/system ]]; then
        command -v systemctl >/dev/null 2>&1 || { bub_block 'cannot inspect systemd'; return 1; }
        local unit
        if ! units=$(LC_ALL=C SYSTEMD_COLORS=0 systemctl list-unit-files --no-legend --no-pager); then
            abort_install 'Cannot inspect systemd unit files.'
            return 1
        fi
        while read -r unit _; do
            case "$unit" in
                *license-bot*|*license_bot*) continue ;;
                bub*.service|bub*.timer|bub*.socket|bub*.path)
                    bub_block "existing BUB unit file: $unit"
                    return 1 ;;
            esac
        done <<< "$units"
    fi
    /usr/bin/python3 -I - "$BIN_DIR/bub-control-center" "$BIN_DIR/bub-manager" <<'BUB_ORPHAN_INSPECT'
import os, pathlib, stat, sys
targets={}
for arg in sys.argv[1:]:
    p=pathlib.Path(arg)
    try: target=p.lstat()
    except FileNotFoundError: continue
    if not stat.S_ISREG(target.st_mode) or target.st_uid != 0 or target.st_nlink != 1 or target.st_mode & 0o7022:
        raise SystemExit('Protected BUB executable path: unexpected metadata '+str(p))
    targets[(target.st_dev,target.st_ino)]=p.name
if not targets: raise SystemExit('Incomplete installation changed before recovery')
# Quality measurements are historical data, not installation credentials.
# Quality filenames are data, not installation sentinels. Preserve all safe regular files,
# including unfinished atomic writes, without reading or changing their contents.
def safe_dir(p):
    m=p.lstat()
    return stat.S_ISDIR(m.st_mode) and m.st_uid==0 and not m.st_mode & 0o022
state=pathlib.Path('/var/lib/bub')
if os.path.lexists(state):
    if not safe_dir(state): raise SystemExit('Protected BUB state: '+str(state))
    for child in state.iterdir():
        if child.name!='quality': continue
        if not safe_dir(child): raise SystemExit('Protected BUB quality directory: '+str(child))
        for entry in child.iterdir():
            m=entry.lstat()
            if not stat.S_ISREG(m.st_mode) or m.st_uid!=0 or m.st_nlink!=1 or m.st_mode & 0o022:
                raise SystemExit('Protected BUB quality entry: '+str(entry))
    print('BUB quality history preserved: '+str(state))
# Check the actual executable inode as well as command names. Do not run old code.
proc=pathlib.Path('/proc')
if not (proc/'self/stat').is_file(): raise SystemExit('Cannot inspect running processes')
for d in proc.iterdir():
    if not d.name.isdigit(): continue
    try:
        command=(d/'cmdline').read_bytes().split(b'\0')
        comm=(d/'comm').read_bytes().strip()
    except (FileNotFoundError, ProcessLookupError): continue
    except PermissionError: raise SystemExit('Cannot inspect process '+d.name)
    try:
        m=(d/'exe').stat()
    except (FileNotFoundError, ProcessLookupError, PermissionError): m=None
    if m is not None and (m.st_dev,m.st_ino) in targets:
        name=targets[(m.st_dev,m.st_ino)]
        raise SystemExit(('Running Control Center executable: ' if name=='bub-control-center' else 'Running BUB Manager executable: ')+d.name)
    names=(b'bub',b'bub-manager',b'bub-manager.sh',b'bub-server',b'bub-client',b'bub-control-center',b'bub-control-agent')
    if (command and os.path.basename(command[0]) in names) or (len(command)>1 and os.path.basename(command[0]) in (b'bash',b'sh',b'dash') and os.path.basename(command[1]) in names) or comm in names or comm.startswith((b'bub-control-cen',b'bub-control-age')):
        # Check matching names in this installation's root, not an unrelated
        # host or container. Exact executable inode matches above always block.
        try:
            a=(d/'root').stat(); b=pathlib.Path('/').stat()
            if (a.st_dev,a.st_ino)!=(b.st_dev,b.st_ino): continue
        except (FileNotFoundError, ProcessLookupError): continue
        except PermissionError:
            # In a confined root where /proc/PID/root is inaccessible, compare
            # the root mount's device and filesystem-relative root if readable.
            # Unknown or ambiguous mount identity remains fail-closed.
            def rootmount(path):
                rows=[line.split() for line in path.read_text().splitlines()]
                matches=[(r[2],r[3]) for r in rows if len(r)>6 and r[4]=='/']
                return matches[0] if len(matches)==1 else None
            try:
                left=rootmount(d/'mountinfo'); right=rootmount(proc/'self/mountinfo')
                if left is not None and right is not None and left!=right: continue
            except (OSError,ValueError): pass
        raise SystemExit('Running BUB process: '+d.name)
# Systemd drop-ins are configuration, not standalone unit definitions. An
# orphan drop-in has no unit to configure. Preserve it without traversing it.
# Retain checks of actual unit files, including custom unit names and effective
# drop-ins for exact names, templates, dash-prefixes and unit types.
unit_suffixes=('.service','.timer','.socket','.path')
unit_scopes=(
    ('/etc/systemd/system','/run/systemd/system','/usr/lib/systemd/system','/usr/local/lib/systemd/system','/lib/systemd/system'),
    ('/etc/systemd/user','/usr/lib/systemd/user'),
)
def unit_entries(root):
    try: return list(root.iterdir())
    except FileNotFoundError: return []

def effective_dropin(name,units):
    if not name.endswith('.d'): return False
    unit=name[:-2]
    if unit in units: return True
    if unit in ('service','timer','socket','path'):
        return any(n.endswith('.'+unit) for n in units)
    if not unit.endswith(unit_suffixes): return False
    stem,kind=unit.rsplit('.',1)
    if '@' in stem and not stem.endswith('@'):
        if stem.split('@',1)[0]+'@.'+kind in units: return True
    if stem.endswith(('@','-')):
        return any(n.startswith(stem) and n.endswith('.'+kind) for n in units)
    return False

def product_unit(name):
    return name.startswith('bub') and not any(x in name for x in ('license-bot','license_bot'))

def inspect_unit_reference(q):
    try:
        if q.is_file() and q.stat().st_size <= 1024*1024:
            content=q.read_bytes()
            if b'bub-control-center' in content: raise SystemExit('Protected Control Center unit reference: '+str(q))
            if any(x in content for x in (b'bub-manager',b'bub-server',b'bub-client',b'bub-control-agent',b'/usr/local/bin/bub ',b'/usr/local/bin/bub\n')): raise SystemExit('Protected BUB unit reference: '+str(q))
    except FileNotFoundError: pass

for scope in unit_scopes:
    entries=[q for base in scope for q in unit_entries(pathlib.Path(base))]
    definitions=[q for q in entries if q.name.endswith(unit_suffixes)]
    for q in entries:
        if q.name.endswith(('.wants','.requires','.upholds')) and q.is_dir():
            definitions.extend(f for f in unit_entries(q) if f.name.endswith(unit_suffixes) and f.exists())
    names={q.name for q in definitions}
    for q in definitions:
        if product_unit(q.name):
            raise SystemExit('Protected BUB unit definition: '+str(q))
        inspect_unit_reference(q)
    for q in entries:
        if not q.name.endswith('.d') or not effective_dropin(q.name,names):
            continue
        # Only associated drop-ins can affect a defined unit. Treat unreadable
        # attached directories as an error, not as evidence of safe recovery.
        for f in unit_entries(q):
            if f.name.endswith('.conf'):
                inspect_unit_reference(f)
BUB_ORPHAN_INSPECT
}

# A complete Rust generation is a candidate for the native authenticated update.
# This is classification, not authentication: install-staged verifies the installed
# signed generation before changing any product file. Never run unknown old code.
bub_rust_update_candidate() {
    local p name mode version
    for p in /usr /usr/local "$BIN_DIR" /opt "$INSTALL_DIR"; do
        [[ ! -L "$p" && -d "$p" && $(stat -c '%u' -- "$p") == 0 ]] || return 1
        mode=$(stat -c '%a' -- "$p") || return 1
        (( (8#$mode & 0022) == 0 )) || return 1
    done
    p="$INSTALL_DIR/VERSION"
    bub_safe_regular "$p" || return 1
    mode=$(stat -c '%a' -- "$p") || return 1
    (( (8#$mode & 0022) == 0 )) || return 1
    [[ $(stat -c '%s' -- "$p") -le 64 ]] || return 1
    version=$(cat -- "$p") || return 1
    [[ "$version" =~ ^(rust-)?v?[1-9][0-9]*\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || return 1
    for name in bub bub-server bub-client bub-control-center; do
        p="$BIN_DIR/$name"
        bub_orphan_regular "$p" || return 1
    done
    return 0
}
# Disallow a downgrade even if an old valid release becomes latest.
bub_validate_update_version() {
    local requested="$1" current
    if bub_path_exists "$BIN_DIR/.bub-install.pending.json"; then
        # Native recovery owns the durable journal and its installed generation.
        return 0
    fi
    if ! bub_rust_update_candidate; then return 0; fi
    current=$(cat -- "$INSTALL_DIR/VERSION") || return 1
    /usr/bin/python3 -I - "$current" "$requested" <<'BUB_VERSION_ORDER'
import re,sys
def ver(s):
    m=re.fullmatch(r'(?:rust-)?v?([1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)',s)
    if not m: raise SystemExit('Invalid Rust version')
    v=tuple(map(int,m.groups()))
    if any(n>2**64-1 for n in v): raise SystemExit('Invalid Rust version range')
    return v
if ver(sys.argv[2])<ver(sys.argv[1]):
    raise SystemExit('Refusing to downgrade the installed Rust generation')
print('BUB_INSTALL_MODE=AUTHENTICATED_UPDATE_OR_REINSTALL')
BUB_VERSION_ORDER
}

bub_fresh_preflight() {
    local p marker mode
    if [[ -f "$BIN_DIR/.bub-install.pending.json" && ! -L "$BIN_DIR/.bub-install.pending.json" ]]; then
        return 0
    fi
    if bub_rust_update_candidate; then return 0; fi
    for p in "$BIN_DIR/.bub-install.pending.json" "$BIN_DIR/bub" "$BIN_DIR/bub-server" "$BIN_DIR/bub-client" "$BIN_DIR/bub-manager.sh"; do
        if bub_path_exists "$p"; then bub_block "$p"; return 1; fi
    done
    p="$BIN_DIR/bub-control-center"
    if bub_path_exists "$p"; then
        if ! bub_orphan_regular "$p"; then bub_block "$p"; return 1; fi
        printf 'Possible incomplete BUB installation: %s\n' "$p"
    fi
    p="$BIN_DIR/bub-manager"
    if bub_path_exists "$p"; then
        if ! bub_orphan_manager_regular "$p"; then bub_block "$p"; return 1; fi
        printf 'Known orphan BUB Manager launcher: %s\n' "$p"
    fi
    for p in /etc/bub-control-center.env /etc/bub-control-agent.env; do
        if bub_path_exists "$p"; then bub_block "$p"; return 1; fi
    done
    # Do not follow symlinked parent directories, even if the leaf looks empty.
    for p in "$INSTALL_DIR" /etc/bub-tunnel; do
        if bub_path_exists "$p"; then
            if [[ -L "$p" || ! -d "$p" || $(stat -c '%u' -- "$p") != 0 ]]; then bub_block "$p"; return 1; fi
            mode=$(stat -c '%a' -- "$p") || return 1
            if (( (8#$mode & 0022) != 0 )); then bub_block "$p"; return 1; fi
        fi
    done
    p=/etc/bub-tunnel/tunnels
    if bub_path_exists "$p"; then
        if ! bub_safe_empty_directory "$p"; then bub_block "$p"; return 1; fi
        printf 'Empty BUB directory identified: %s\n' "$p"
    fi
    p="$INSTALL_DIR/VERSION"
    if bub_path_exists "$p"; then
        if ! bub_safe_regular "$p" || [[ $(stat -c '%s' -- "$p") -gt 64 ]]; then bub_block "$p"; return 1; fi
        mode=$(stat -c '%a' -- "$p") || return 1
        if (( (8#$mode & 0022) != 0 )); then bub_block "$p"; return 1; fi
        marker=$(cat -- "$p") || return 1
        if [[ ! "$marker" =~ ^(rust-)?v?[0-9]+\.[0-9]+\.[0-9]+$ ]]; then bub_block "$p"; return 1; fi
        printf 'Orphan version marker identified: %s\n' "$p"
    fi
    # Preserve existing configuration in other locations, and reject active
    # BUB services. On containers without systemd, the unit check is skipped.
    if [[ -d /run/systemd/system ]] && command -v systemctl >/dev/null 2>&1; then
        local units
        local unit
        if ! units=$(LC_ALL=C SYSTEMD_COLORS=0 systemctl list-units --type=service --state=active,activating,reloading,deactivating --no-legend --plain --no-pager); then
            abort_install 'Cannot inspect active systemd services.'; return 1
        fi
        while read -r unit _; do
            case "$unit" in
                *license-bot*|*license_bot*) continue ;;
                bub-server*.service|bub-client*.service|bub-tunnel*.service|bub-control*.service|bub.service)
                    bub_block "active BUB service: $unit"; return 1 ;;
            esac
        done <<< "$units"
    fi
    return 0
}
# Only normalise the exact, verified harmless paths after ReleaseAuth succeeds.
# Rust still independently authenticates the staged release and installed state.
bub_residue_storage_check() {
    local p entry mode
    # Do not normalise paths reached through an untrusted parent.
    for p in /etc /opt /var /var/lib /usr /usr/local "$BIN_DIR"; do
        if [[ -L "$p" || ! -d "$p" || $(stat -c '%u' -- "$p") != 0 ]]; then bub_block "$p"; return 1; fi
        mode=$(stat -c '%a' -- "$p") || return 1
        if (( (8#$mode & 0022) != 0 )); then bub_block "$p"; return 1; fi
    done
    # No extra persistent configuration may be present when treating these paths as residue.
    for p in /etc/bub-tunnel /var/lib/bub-tunnel /var/lib/bub-control-center; do
        if bub_path_exists "$p"; then
            if [[ -L "$p" || ! -d "$p" || $(stat -c '%u' -- "$p") != 0 ]]; then bub_block "$p"; return 1; fi
            mode=$(stat -c '%a' -- "$p") || return 1
            if (( (8#$mode & 0022) != 0 )); then bub_block "$p"; return 1; fi
            if [[ "$p" == /etc/bub-tunnel ]]; then
                entry=$(find "$p" -mindepth 1 -maxdepth 1 ! -name tunnels -printf x -quit) || return 1
            else
                entry=$(find "$p" -mindepth 1 -maxdepth 1 -printf x -quit) || return 1
            fi
            if [[ -n "$entry" ]]; then bub_block "$p"; return 1; fi
        fi
    done
    if bub_path_exists "$INSTALL_DIR"; then
        entry=$(find "$INSTALL_DIR" -mindepth 1 -maxdepth 1 ! -name VERSION ! -name backups ! -name '.bub-installer-residue.*' -printf x -quit) || return 1
        if [[ -n "$entry" ]]; then bub_block "$INSTALL_DIR"; return 1; fi
        p="$INSTALL_DIR/backups"
        if bub_path_exists "$p" && ! bub_safe_empty_directory "$p"; then bub_block "$p"; return 1; fi
    fi
    return 0
}
bub_prepare_residue() {
    local p entry backup mode
    bub_fresh_preflight || return 1
    if bub_path_exists "$BIN_DIR/.bub-install.pending.json"; then return 0; fi
    if bub_rust_update_candidate; then return 0; fi
    if ! bub_path_exists /etc/bub-tunnel/tunnels && ! bub_path_exists "$INSTALL_DIR/VERSION" && ! bub_orphan_any; then return 0; fi
    bub_residue_storage_check || return 1
    if bub_orphan_any; then
        local approved_identity before after ccbackup name
        approved_identity=$(bub_orphan_identity) || return 1
        bub_orphan_state_check || return 1
        bub_fresh_preflight || return 1
        if bub_path_exists "$BIN_DIR/.bub-install.pending.json"; then bub_block 'installation state changed'; return 1; fi
        bub_residue_storage_check || return 1
        [[ $(bub_orphan_identity) == "$approved_identity" ]] || { bub_block 'BUB executable state changed during preflight'; return 1; }
        bub_orphan_state_check || return 1
        [[ $(bub_orphan_identity) == "$approved_identity" ]] || { bub_block 'BUB executable state changed during recovery'; return 1; }
        ccbackup=$(mktemp -d "$BIN_DIR/.bub-installer-residue.XXXXXXXX") || return 1
        # All files are classified before moving either. Preserve both in one
        # private same-filesystem backup. No unknown executables are moved.
        for name in bub-manager bub-control-center; do
            p="$BIN_DIR/$name"
            if bub_path_exists "$p"; then
                if [[ "$name" == bub-manager ]]; then
                    bub_orphan_manager_regular "$p" || { bub_block "$p"; return 1; }
                else
                    bub_orphan_regular "$p" || { bub_block "$p"; return 1; }
                fi
                mv -T -- "$p" "$ccbackup/$name" || return 1
                if [[ "$name" == bub-manager ]]; then
                    printf 'Orphan Manager launcher backed up: %s\n' "$ccbackup/$name"
                else
                    printf 'Orphan Control Center backed up: %s\n' "$ccbackup/$name"
                fi
            fi
        done
    fi
    # A same-filesystem private backup preserves the old version bytes, ownership and mode.
    # Never overwrite a backup, and never write a replacement VERSION ourselves.
    p="$INSTALL_DIR/VERSION"
    if bub_path_exists "$p"; then
        if ! bub_safe_regular "$p" || [[ $(stat -c '%s' -- "$p") -gt 64 ]]; then bub_block "$p"; return 1; fi
        backup=$(mktemp -d "$INSTALL_DIR/.bub-installer-residue.XXXXXXXX") || return 1
        mv -- "$p" "$backup/VERSION" || return 1
        printf 'Orphan version marker backed up: %s\n' "$backup/VERSION"
    fi
    p=/etc/bub-tunnel/tunnels
    if bub_path_exists "$p"; then
        if ! bub_safe_empty_directory "$p"; then bub_block "$p"; return 1; fi
        # rmdir cannot remove any directory that contains user data.
        rmdir -- "$p" || return 1
        printf 'Empty BUB directory removed: %s\n' "$p"
    fi
}
bub_fresh_preflight >/dev/null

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
LOG_FILE="$(
/usr/bin/python3 -I - "$LOG_FILE" <<'BUB_LOG_SETUP'
import os, pathlib, stat, sys, tempfile

DIR_FLAGS = os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW | os.O_CLOEXEC
FILE_FLAGS = os.O_WRONLY | os.O_CREAT | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC

def require_directory(fd, label):
    m = os.fstat(fd)
    if not stat.S_ISDIR(m.st_mode) or m.st_uid != 0 or m.st_mode & 0o022:
        raise ValueError('unsafe installer log directory: ' + str(label))

def open_parent(path, create_last=False):
    path = pathlib.Path(path)
    if not path.is_absolute() or '..' in path.parts:
        raise ValueError('invalid log path')
    fd = os.open('/', DIR_FLAGS)
    try:
        require_directory(fd, '/')
        current = pathlib.Path('/')
        for i, name in enumerate(path.parts[1:]):
            current /= name
            if create_last and i == len(path.parts) - 2:
                try:
                    os.mkdir(name, mode=0o700, dir_fd=fd)
                except FileExistsError:
                    pass
            try:
                child = os.open(name, DIR_FLAGS, dir_fd=fd)
            except OSError as e:
                raise ValueError('unsafe or inaccessible installer log directory: ' + str(current)) from e
            try:
                require_directory(child, current)
            except BaseException:
                os.close(child)
                raise
            os.close(fd)
            fd = child
        return fd
    except BaseException:
        os.close(fd)
        raise

def create_log(path, create_last=False, exclusive=False):
    path = pathlib.Path(path)
    parent = open_parent(path.parent, create_last)
    try:
        # Reject special files before open, not only after opening a device.
        try:
            existing = os.stat(path.name, dir_fd=parent, follow_symlinks=False)
        except FileNotFoundError:
            existing = None
        if existing is not None and (not stat.S_ISREG(existing.st_mode) or existing.st_uid != 0 or existing.st_nlink != 1):
            raise ValueError('unsafe installer log file: ' + str(path))
        flags = FILE_FLAGS | (os.O_EXCL if exclusive or existing is None else 0)
        fd = os.open(path.name, flags, 0o600, dir_fd=parent)
        try:
            meta = os.fstat(fd)
            if not stat.S_ISREG(meta.st_mode) or meta.st_uid != 0 or meta.st_nlink != 1:
                raise ValueError('unsafe installer log file: ' + str(path))
            os.fchmod(fd, 0o600)
            os.ftruncate(fd, 0)
        finally:
            os.close(fd)
    finally:
        os.close(parent)
    return path

def select_log(primary, private_parent):
    try:
        return create_log(primary, create_last=True)
    except (OSError, ValueError) as e:
        print('Standard installer log unavailable: ' + str(e), file=sys.stderr)
        print('Using a private installer log; existing log paths are unchanged.', file=sys.stderr)
    parent = open_parent(private_parent)
    try:
        # Create a unique root-only log directory. The trusted parent has already
        # been checked without following links; no permissions are relaxed.
        folder = pathlib.Path(tempfile.mkdtemp(prefix='.bub-installer-log.', dir=str(private_parent)))
        return create_log(folder / 'install.log', exclusive=True)
    finally:
        os.close(parent)

if __name__ == '__main__':
    try:
        print(select_log(sys.argv[1], '/root'))
    except (OSError, ValueError) as e:
        print('Cannot create a secure installer log: ' + str(e), file=sys.stderr)
        sys.exit(1)
BUB_LOG_SETUP
)"
printf 'Installer log: %s\n' "$LOG_FILE"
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
bub_prepare_residue >&3
NORMALIZED_VERSION="${REPO_REF#rust-v}"
bub_validate_update_version "$NORMALIZED_VERSION" >&3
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
    exec "$BIN_DIR/bub" </dev/tty
fi
printf '\nRun bub to open BUB Manager.\n' 
