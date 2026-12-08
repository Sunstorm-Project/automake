#!/bin/sh
# automake/test.sh — runs on the Solaris 7 VM after pkgadd of SSTamake.
# Exit 0 = pass; non-zero = fail.
#
# automake is pure Perl (no compiled code).  Test verifies the script
# installation and round-trips a minimal Makefile.am.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
AUTOMAKE=${SST_PREFIX}/bin/automake
ACLOCAL=${SST_PREFIX}/bin/aclocal

[ -x "$AUTOMAKE" ] || { echo "FAIL: $AUTOMAKE not executable"; exit 1; }
[ -x "$ACLOCAL"  ] || { echo "FAIL: $ACLOCAL not executable"; exit 1; }

file "$AUTOMAKE" | grep -qi "perl\|script\|text" \
    || { echo "FAIL: $AUTOMAKE is not a script"; exit 1; }

$AUTOMAKE --version | head -1

tmp=/tmp/sst-automake-test.$$
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"
cd "$tmp"

cat > configure.ac <<'AC'
AC_INIT([ssttest], [1.0])
AM_INIT_AUTOMAKE([foreign])
AC_CONFIG_SRCDIR([Makefile.am])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
AC

cat > Makefile.am <<'AM'
bin_PROGRAMS = hello
hello_SOURCES = hello.c
AM

cat > hello.c <<'C'
int main(void) { return 0; }
C

$ACLOCAL 2>&1 \
    || { echo "FAIL: aclocal failed"; exit 1; }
$AUTOMAKE --add-missing --foreign 2>&1 \
    || { echo "FAIL: automake generation failed"; exit 1; }

[ -f Makefile.in ] \
    || { echo "FAIL: automake did not produce Makefile.in"; exit 1; }

echo "PASS: automake Makefile.am → Makefile.in round-trip"
