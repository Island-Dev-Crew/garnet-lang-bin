# Maintainer: Island Development Crew <hello@garnet-lang.org>
#
# Package name note:
#   AUR packages `garnet` and `garnet-bin` belong to Microsoft Research's cache-store,
#   which installs `/usr/bin/GarnetServer`. This package is named `garnet-lang-bin`
#   to avoid AUR namespace collision; there is zero binary conflict because Garnet lang
#   installs `/usr/bin/garnet`.

pkgname=garnet-lang-bin
pkgver=0.8.5
pkgrel=1
pkgdesc='Garnet lang — deterministic capability-checked language and evidence CLI (prebuilt binary)'
arch=('x86_64' 'aarch64')
url='https://garnet-lang.org'
license=('MIT' 'Apache-2.0')
depends=('glibc>=2.34')
provides=('garnet-lang')
conflicts=('garnet-lang')
options=('!strip' '!debug')
validpgpkeys=('7431F1BFAC2A395DE8975A3C3DB8CC713A6BCD50') # Garnet Release Signing <hello@garnet-lang.org>

_release_url="https://github.com/Island-Dev-Crew/garnet/releases/download/v${pkgver}"
_raw_url="https://raw.githubusercontent.com/Island-Dev-Crew/garnet/v${pkgver}"

source=(
  "SHA256SUMS-${pkgver}::${_release_url}/SHA256SUMS"
  "SHA256SUMS-${pkgver}.asc::${_release_url}/SHA256SUMS.asc"
  "LICENSE-MIT-${pkgver}::${_raw_url}/LICENSE-MIT"
  "LICENSE-APACHE-${pkgver}::${_raw_url}/LICENSE-APACHE"
)
source_x86_64=(
  "garnet-${pkgver}-x86_64-unknown-linux-gnu.tar.gz::${_release_url}/garnet-${pkgver}-x86_64-unknown-linux-gnu.tar.gz"
)
source_aarch64=(
  "garnet-${pkgver}-aarch64-unknown-linux-gnu.tar.gz::${_release_url}/garnet-${pkgver}-aarch64-unknown-linux-gnu.tar.gz"
)

sha256sums=(
  '386c4d3e81b4fbcfd6534339cd4421c0180a863b4cf512032d5b4713660fb6b3'
  '6c6e38266f549fe76563145784d5e3b300d2fb61e75040126b3d64ecdec49c06'
  '14b588d303e578e911cef9676cd08fc55f571f0c2ac4d3f43ca0801f990cce05'
  'cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30'
)
sha256sums_x86_64=(
  '873a6c2de49282af9f4cd7ac266926ac95690857dcd3478a003a3e040d2cd20d'
)
sha256sums_aarch64=(
  '2614230a4be3bd95184680b726beb913e900ae2da408c37ee9879a8f4ba86680'
)

check() {
  local _asset="garnet-${pkgver}-${CARCH}-unknown-linux-gnu.tar.gz"
  local _expected _actual
  _expected="$(awk -v f="$_asset" '$2 == f || $2 == ("*" f) { print $1; exit }' "${srcdir}/SHA256SUMS-${pkgver}")"
  if [[ -z "$_expected" ]]; then
    echo "garnet-lang-bin: ${_asset} missing from signed SHA256SUMS-${pkgver}" >&2
    return 1
  fi
  _actual="$(sha256sum "${srcdir}/${_asset}" | awk '{print $1}')"
  if [[ "$_actual" != "$_expected" ]]; then
    echo "garnet-lang-bin: SHA256SUMS mismatch for ${_asset}" >&2
    return 1
  fi
}

package() {
  install -Dm755 "${srcdir}/bin/garnet" "${pkgdir}/usr/bin/garnet"
  install -Dm644 "${srcdir}/LICENSE-MIT-${pkgver}" "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE-MIT"
  install -Dm644 "${srcdir}/LICENSE-APACHE-${pkgver}" "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE-APACHE"
}
