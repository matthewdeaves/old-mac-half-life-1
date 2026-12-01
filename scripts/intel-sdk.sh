#!/bin/bash
# intel-sdk.sh - sourced by the Intel build scripts. Picks the x86_64 SDK.
#
# Default: the SDK each script always used (Xcode's MacOSX10.7.sdk). Nothing
# changes unless OLDMAC_INTEL_SDK is set.
#
# OLDMAC_INTEL_SDK=/path/to/MacOSX10.10.sdk builds the x86_64 slices against a
# newer SDK, which is what Apple's notarisation wants (SDK 10.9 or later). The
# floor stays -mmacosx-version-min (10.6); the SDK is not the floor.
#
# Xcode 4.6.3's clang (the newest on a Lion mini) cannot parse the 10.10
# Foundation headers: NS_RETURNS_INNER_POINTER on an @property is rejected
# ("'objc_returns_inner_pointer' attribute only applies to methods"). For ObjC
# targets ONLY, intel_sdk_objc_flags prints an -I option for a private copy of
# Foundation/NSObjCRuntime.h with exactly that one macro defined empty. The SDK
# itself is never touched. The macro only informs ARC about the lifetime of an
# inner pointer, and none of these targets is built with ARC (checked by
# scripts/verify-x86-sdk.sh, which fails on any ARC runtime symbol).
#
# intel_sdk_describe prints the line the release MANIFEST records.

# intel_sdk_pick DEFAULT_SDK : sets INTEL_SDK and INTEL_SDK_OVERRIDDEN (0/1).
intel_sdk_pick() {
	if [ -n "${OLDMAC_INTEL_SDK:-}" ]; then
		[ -d "$OLDMAC_INTEL_SDK/usr/include" ] || {
			echo "!! OLDMAC_INTEL_SDK=$OLDMAC_INTEL_SDK is not an SDK" >&2; return 1; }
		INTEL_SDK="$OLDMAC_INTEL_SDK"; INTEL_SDK_OVERRIDDEN=1
	else
		INTEL_SDK="$1"; INTEL_SDK_OVERRIDDEN=0
	fi
}

# intel_sdk_objc_flags : prints the -I option for ObjC targets, or nothing when
# the SDK is not overridden.
intel_sdk_objc_flags() {
	[ "${INTEL_SDK_OVERRIDDEN:-0}" = 1 ] || return 0
	local src dir
	src="$INTEL_SDK/System/Library/Frameworks/Foundation.framework/Headers/NSObjCRuntime.h"
	dir="${TMPDIR:-/tmp}/hl-sdk-shadow.$(id -u)"
	[ -r "$src" ] || { echo "!! no $src" >&2; return 1; }
	mkdir -p "$dir/Foundation"
	sed 's/^#define NS_RETURNS_INNER_POINTER.*/#define NS_RETURNS_INNER_POINTER/' "$src" > "$dir/Foundation/NSObjCRuntime.h"
	printf -- '-I%s' "$dir"
}

intel_sdk_describe() {
	if [ "${INTEL_SDK_OVERRIDDEN:-0}" = 1 ]; then
		echo "x86_64 SDK: $INTEL_SDK (override); ObjC shadow: private Foundation/NSObjCRuntime.h with NS_RETURNS_INNER_POINTER blanked"
	else
		echo "x86_64 SDK: $INTEL_SDK (default)"
	fi
}
