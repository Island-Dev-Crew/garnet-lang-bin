#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# verify-aur-package.sh - mechanically verify garnet-lang-bin PKGBUILD & .SRCINFO
# against the live GPG-signed v0.8.5 GitHub Release SHA256SUMS and tarballs.
#
#   bash verify-aur-package.sh                # full live GPG + SHA-256 + tarball + .SRCINFO check
#   GARNET_KEYS_FILE=/path/keys.asc bash verify-aur-package.sh  # optional local public keyring file
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
PKGBUILD="$HERE/PKGBUILD"
SRCINFO="$HERE/.SRCINFO"

fail() { echo "FAIL  $*" >&2; exit 1; }
ok() { echo "ok    $*"; }

for cmd in curl gpg tar python3 awk; do
  command -v "$cmd" >/dev/null 2>&1 || fail "required command missing: $cmd"
done

if command -v sha256sum >/dev/null 2>&1; then
  sha256_of() { sha256sum "$1" | awk '{print $1}'; }
elif command -v shasum >/dev/null 2>&1; then
  sha256_of() { shasum -a 256 "$1" | awk '{print $1}'; }
else
  fail "neither sha256sum nor shasum found"
fi

[ -f "$PKGBUILD" ] || fail "missing $PKGBUILD"
[ -f "$SRCINFO" ] || fail "missing $SRCINFO"
bash -n "$PKGBUILD" || fail "PKGBUILD failed bash -n"
ok "PKGBUILD passes bash -n syntax check"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/verify-aur-garnet.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

# Extract structured values from PKGBUILD in an isolated subshell.
eval "$(
  bash -euo pipefail -c '
    # shellcheck disable=SC1090
    source "$1"
    printf "PKG_NAME=%q\n" "$pkgname"
    printf "PKG_VER=%q\n" "$pkgver"
    printf "PKG_REL=%q\n" "$pkgrel"
    printf "PKG_PGP=%q\n" "${validpgpkeys[0]}"
    printf "SUM_SUMS=%q\n" "${sha256sums[0]}"
    printf "SUM_ASC=%q\n" "${sha256sums[1]}"
    printf "SUM_MIT=%q\n" "${sha256sums[2]}"
    printf "SUM_APACHE=%q\n" "${sha256sums[3]}"
    printf "SUM_X86=%q\n" "${sha256sums_x86_64[0]}"
    printf "SUM_ARM=%q\n" "${sha256sums_aarch64[0]}"
  ' _ "$PKGBUILD"
)"

[ "$PKG_NAME" = "garnet-lang-bin" ] || fail "unexpected pkgname: $PKG_NAME"
[ "$PKG_PGP" = "7431F1BFAC2A395DE8975A3C3DB8CC713A6BCD50" ] || fail "unexpected validpgpkeys: $PKG_PGP"

REL_URL="https://github.com/Island-Dev-Crew/garnet/releases/download/v${PKG_VER}"
RAW_URL="https://raw.githubusercontent.com/Island-Dev-Crew/garnet/v${PKG_VER}"

curl --proto '=https' --tlsv1.2 -fsSL "${REL_URL}/SHA256SUMS" -o "$TMP/SHA256SUMS"
curl --proto '=https' --tlsv1.2 -fsSL "${REL_URL}/SHA256SUMS.asc" -o "$TMP/SHA256SUMS.asc"
if [ -n "${GARNET_KEYS_FILE:-}" ]; then
  cp "$GARNET_KEYS_FILE" "$TMP/keys.asc"
else
  curl --proto '=https' --tlsv1.2 -fsSL "https://garnet-lang.org/garnet-release-keys.asc" -o "$TMP/keys.asc"
fi

# Verify detached GPG signature against pinned validpgpkeys fingerprint in a throwaway keyring.
GNUPG_HOME="$TMP/gnupg"
mkdir -p "$GNUPG_HOME"
chmod 700 "$GNUPG_HOME"
gpg --homedir "$GNUPG_HOME" --batch --quiet --import "$TMP/keys.asc"
STATUS_OUT="$(gpg --homedir "$GNUPG_HOME" --batch --status-fd 1 --verify "$TMP/SHA256SUMS.asc" "$TMP/SHA256SUMS" 2>/dev/null)" \
  || fail "GPG signature verification failed for SHA256SUMS.asc"
printf '%s\n' "$STATUS_OUT" | awk -v fpr="$PKG_PGP" '
  $1 == "[GNUPG:]" && $2 == "VALIDSIG" && ($3 == fpr || $NF == fpr) { ok = 1 }
  END { exit !ok }
' || fail "VALIDSIG did not match pinned key $PKG_PGP"
ok "live SHA256SUMS.asc GPG VALIDSIG verified against pinned key $PKG_PGP"

# Verify PKGBUILD sums against live SHA256SUMS and SHA256SUMS.asc bytes.
[ "$(sha256_of "$TMP/SHA256SUMS")" = "$SUM_SUMS" ] || fail "SHA256SUMS digest mismatch in PKGBUILD"
[ "$(sha256_of "$TMP/SHA256SUMS.asc")" = "$SUM_ASC" ] || fail "SHA256SUMS.asc digest mismatch in PKGBUILD"

X86_NAME="garnet-${PKG_VER}-x86_64-unknown-linux-gnu.tar.gz"
ARM_NAME="garnet-${PKG_VER}-aarch64-unknown-linux-gnu.tar.gz"
LIVE_X86="$(awk -v f="$X86_NAME" '$2 == f || $2 == ("*" f) { print $1; exit }' "$TMP/SHA256SUMS")"
LIVE_ARM="$(awk -v f="$ARM_NAME" '$2 == f || $2 == ("*" f) { print $1; exit }' "$TMP/SHA256SUMS")"
[ -n "$LIVE_X86" ] && [ "$LIVE_X86" = "$SUM_X86" ] || fail "x86_64 SHA-256 mismatch: PKGBUILD=$SUM_X86 live=$LIVE_X86"
[ -n "$LIVE_ARM" ] && [ "$LIVE_ARM" = "$SUM_ARM" ] || fail "aarch64 SHA-256 mismatch: PKGBUILD=$SUM_ARM live=$LIVE_ARM"
ok "PKGBUILD x86_64 and aarch64 SHA-256 sums match signed SHA256SUMS"

# Download and verify actual release tarballs + license files + archive contents.
curl --proto '=https' --tlsv1.2 -fsSL "${REL_URL}/${X86_NAME}" -o "$TMP/${X86_NAME}"
curl --proto '=https' --tlsv1.2 -fsSL "${REL_URL}/${ARM_NAME}" -o "$TMP/${ARM_NAME}"
curl --proto '=https' --tlsv1.2 -fsSL "${RAW_URL}/LICENSE-MIT" -o "$TMP/LICENSE-MIT"
curl --proto '=https' --tlsv1.2 -fsSL "${RAW_URL}/LICENSE-APACHE" -o "$TMP/LICENSE-APACHE"

[ "$(sha256_of "$TMP/${X86_NAME}")" = "$SUM_X86" ] || fail "downloaded $X86_NAME hash mismatch"
[ "$(sha256_of "$TMP/${ARM_NAME}")" = "$SUM_ARM" ] || fail "downloaded $ARM_NAME hash mismatch"
[ "$(sha256_of "$TMP/LICENSE-MIT")" = "$SUM_MIT" ] || fail "LICENSE-MIT hash mismatch"
[ "$(sha256_of "$TMP/LICENSE-APACHE")" = "$SUM_APACHE" ] || fail "LICENSE-APACHE hash mismatch"

tar -tzf "$TMP/${X86_NAME}" | grep -qx 'bin/garnet' || fail "$X86_NAME missing expected bin/garnet entry"
tar -tzf "$TMP/${ARM_NAME}" | grep -qx 'bin/garnet' || fail "$ARM_NAME missing expected bin/garnet entry"
ok "downloaded x86_64 & aarch64 tarballs and licenses match pinned hashes and contain bin/garnet"

# Cross-check PKGBUILD <-> .SRCINFO field consistency.
python3 -I - "$SRCINFO" "$PKG_NAME" "$PKG_VER" "$PKG_REL" "$PKG_PGP" \
  "$SUM_SUMS" "$SUM_ASC" "$SUM_MIT" "$SUM_APACHE" "$SUM_X86" "$SUM_ARM" <<'PY'
import sys, pathlib

srcinfo_path, pkgname, pkgver, pkgrel, pgp, s_sums, s_asc, s_mit, s_apache, s_x86, s_arm = sys.argv[1:]
kv = {}
for raw in pathlib.Path(srcinfo_path).read_text(encoding="utf-8").splitlines():
    line = raw.strip()
    if not line or line.startswith("#"):
        continue
    k, _, v = line.partition("=")
    kv.setdefault(k.strip(), []).append(v.strip())

def assert_eq(key, expected):
    got = kv.get(key, [])
    if got != expected:
        raise SystemExit(f"FAIL  .SRCINFO mismatch on {key}: expected {expected!r}, got {got!r}")

assert_eq("pkgbase", [pkgname])
assert_eq("pkgname", [pkgname])
assert_eq("pkgver", [pkgver])
assert_eq("pkgrel", [pkgrel])
assert_eq("arch", ["x86_64", "aarch64"])
assert_eq("depends", ["glibc>=2.34"])
assert_eq("license", ["MIT", "Apache-2.0"])
assert_eq("validpgpkeys", [pgp])
assert_eq("sha256sums", [s_sums, s_asc, s_mit, s_apache])
assert_eq("sha256sums_x86_64", [s_x86])
assert_eq("sha256sums_aarch64", [s_arm])
assert len(kv.get("source", [])) == 4, "expected 4 common sources"
assert len(kv.get("source_x86_64", [])) == 1, "expected 1 x86_64 source"
assert len(kv.get("source_aarch64", [])) == 1, "expected 1 aarch64 source"
PY
ok "PKGBUILD and .SRCINFO are 100% consistent across all metadata, arches, keys, and SHA-256 sums"
echo "verify-aur-package: PASS (${PKG_NAME} ${PKG_VER}-${PKG_REL})"
