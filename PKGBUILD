# Maintainer: Your Name <your.email@example.com>
pkgname=brightness-control
pkgver=1.0.0
pkgrel=1
pkgdesc="Command-line tool to control external monitor brightness via DDC/CI"
arch=('any')
url="https://github.com/MTzuu/brightness_control"
license=('MIT')
depends=('ddcutil' 'sh')
source=("brightness.sh")
sha256sums=('SKIP')

package() {
    # Install brightness control script
    install -Dm755 "$srcdir/brightness.sh" "$pkgdir/usr/bin/brightness"
}
