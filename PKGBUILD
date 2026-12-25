pkgname=lnx-printer
pkgver=1.0.0
pkgrel=1
pkgdesc="Focused printer diagnostics and one-shot driver fixes for Arch-based Linux"
arch=('any')
url="https://github.com/thelnxx/lnx-printer"
license=('MIT')
depends=('python' 'pacman')
optdepends=(
    'paru: install optional AUR apps such as pritingo'
    'yay: install optional AUR apps such as pritingo'
    'sane: flatbed scanning support'
)
source=('lnx-printer' 'LICENSE' 'README.md')
# Replace SKIP with real SHA-256 sums via `updpkgsums` when publishing a release tag.
sha256sums=('SKIP' 'SKIP' 'SKIP')

package() {
    install -Dm755 "${srcdir}/lnx-printer" "${pkgdir}/usr/bin/lnx-printer"
    install -Dm644 "${srcdir}/LICENSE" "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
    install -Dm644 "${srcdir}/README.md" "${pkgdir}/usr/share/doc/${pkgname}/README.md"
}