PKG_CODE="SSTamake"
VERSION="1.18.1"
URL="https://ftpmirror.gnu.org/gnu/automake/automake-1.18.1.tar.xz"
SHA256="168aa363278351b89af56684448f525a5bce5079d0b6842bd910fdd3f1646887"

build_automake() {
    banner "Building: automake ${VERSION}"
    local dest="${STAGING}/automake"
    rm -rf "$dest" "${WORK}/automake-${VERSION}"

    download "${URL}" "${SOURCES}/automake-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/automake-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/automake-${VERSION}.tar.xz"

    # automake is pure Perl/shell -- host configure, target prefix
    cd "${WORK}/automake-${VERSION}"
    log "  Configuring automake..."
    ./configure --prefix="${PREFIX}" \
        > "${LOGS}/automake-configure.log" 2>&1

    log "  Installing automake..."
    logged_make "${LOGS}/automake-install.log" install DESTDIR="${dest}" || return 1

    # Point installed scripts at the packaged Solaris interpreters.
    local program
    for program in aclocal aclocal-1.18 automake automake-1.18; do
        sed -i "s|/usr/bin/perl|${PREFIX}/bin/perl|g; s|/usr/bin/m4|${PREFIX}/bin/m4|g" \
            "${dest}${PREFIX}/bin/${program}" || return 1
    done

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/automake"
}
