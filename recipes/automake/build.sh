PKG_CODE="SSTamake"
VERSION="1.18.1"
URL="https://ftpmirror.gnu.org/gnu/automake/automake-1.18.1.tar.xz"
SHA256=""

build_automake() {
    banner "Building: automake ${VERSION}"
    local dest="${STAGING}/automake"
    rm -rf "$dest" "${WORK}/automake-${VERSION}"

    download "${URL}" "${SOURCES}/automake-${VERSION}.tar.xz"
    cd "$WORK" && tar xf "${SOURCES}/automake-${VERSION}.tar.xz"

    # automake is pure Perl/shell -- host configure, target prefix
    cd "${WORK}/automake-${VERSION}"
    log "  Configuring automake..."
    ./configure --prefix="${PREFIX}" \
        > "${LOGS}/automake-configure.log" 2>&1

    log "  Installing automake..."
    logged_make "${LOGS}/automake-install.log" install DESTDIR="${dest}"

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/automake"
}
