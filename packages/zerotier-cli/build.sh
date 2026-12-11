TERMUX_PKG_HOMEPAGE=https://github.com/rebroad/ZeroTierOne
TERMUX_PKG_DESCRIPTION="Command-line client for the local ZeroTier One service"
TERMUX_PKG_LICENSE="MPL-2.0"
TERMUX_PKG_MAINTAINER="@rebroad"
TERMUX_PKG_VERSION="1.16.2+rebroad1.20261206172937.gccaf007d"
TERMUX_PKG_SRCURL=git+https://github.com/rebroad/ZeroTierOne.git
TERMUX_PKG_GIT_BRANCH=exp3
TERMUX_PKG_SHA256=SKIP_CHECKSUM
TERMUX_PKG_DEPENDS="libc++, libmaxminddb"
TERMUX_PKG_RECOMMENDS="geoip2-database"
TERMUX_PKG_BUILD_IN_SRC=true

# Keep the package on the exp3 source revision recorded in the ReBroad
# manifest. The scheduled updater advances this pin and package version.
termux_step_post_get_source() {
	local actual
	actual=$(git -C "$TERMUX_PKG_SRCDIR" rev-parse HEAD)
	if [[ "$actual" != "ccaf007d209f6d59f54f3a2974973c7c06a5bffa" ]]; then
		termux_error_exit "ReBroad ZeroTierOne source changed: expected ccaf007d209f6d59f54f3a2974973c7c06a5bffa, got $actual"
	fi
}

# ZeroTierOne's platform Makefile is the supported build path here. Its
# CMakeLists.txt has an obsolete minimum-version declaration and is not used.
termux_step_configure() {
	:
}

termux_step_make() {
	ZEROTIER_CLI_BUILD_MODE=termux \
		ZEROTIER_SOURCE_DIR="$TERMUX_PKG_SRCDIR" \
		TERMUX_PKG_MAKE_PROCESSES="$TERMUX_PKG_MAKE_PROCESSES" \
		bash "$TERMUX_PKG_SRCDIR/tools/build-android-cli.sh"
}

termux_step_make_install() {
	install -Dm755 zerotier-one "$TERMUX_PREFIX/bin/zerotier-cli"
	install -Dm644 doc/zerotier-cli.1 "$TERMUX_PREFIX/share/man/man1/zerotier-cli.1"
	install -Dm644 doc/zerotier-cli.1.md "$TERMUX_PREFIX/share/doc/zerotier-cli/zerotier-cli.1.md"
}
