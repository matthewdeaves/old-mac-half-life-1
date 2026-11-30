/*
 * hl-untranslocate: print where a Gatekeeper-translocated .app really lives.
 *
 * App Translocation (macOS 10.12+) runs a quarantined .app that Finder has not
 * moved on its own from a random read-only mount,
 * /private/var/folders/.../AppTranslocation/<uuid>/d/Half-Life.app, which holds
 * the .app and nothing else. The game launcher (scripts/make-app.sh) is a shell
 * script that derives XASH3D_BASEDIR from its own location, so a translocated
 * launch saw no valve folder and a read-only parent and said "cannot run from
 * the disk image". The shell has no way to ask Security.framework where the
 * app came from, so the launcher runs this, only when its path contains
 * /AppTranslocation/.
 *
 * usage: hl-untranslocate <path-to-.app>
 * Prints the original path and exits 0, or exits 1 if the path is not
 * translocated or cannot be resolved.
 *
 * SecTranslocateIsTranslocatedURL / SecTranslocateCreateOriginalPathForURL are
 * looked up with dlsym, never linked, so this builds on the 10.4u/10.5 SDKs
 * used for the Intel slices, which predate them. On an OS without them
 * dlsym returns NULL; nothing is translocated there anyway. CFErrorRef is
 * spelled void* for the same reason. Built by scripts/build-sysreport.sh (and
 * -arm64.sh) next to the System Report binary and copied into
 * Half-Life.app/Contents/MacOS by scripts/make-app.sh.
 */
#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <sys/param.h>

int main( int argc, char **argv )
{
	typedef Boolean (*is_t)( CFURLRef, Boolean *, void * );
	typedef CFURLRef (*orig_t)( CFURLRef, void * );
	char out[MAXPATHLEN];
	void *sec;
	is_t is_translocated;
	orig_t create_original;
	CFURLRef url, original = NULL;
	Boolean translocated = false;

	if( argc != 2 || !strstr( argv[1], "/AppTranslocation/" ))
		return 1;
	sec = dlopen( "/System/Library/Frameworks/Security.framework/Security", RTLD_LAZY );
	if( !sec )
		return 1;
	is_translocated = (is_t)dlsym( sec, "SecTranslocateIsTranslocatedURL" );
	create_original = (orig_t)dlsym( sec, "SecTranslocateCreateOriginalPathForURL" );
	url = CFURLCreateFromFileSystemRepresentation( NULL, (const UInt8 *)argv[1], strlen( argv[1] ), true );
	if( url && is_translocated && create_original &&
	    is_translocated( url, &translocated, NULL ) && translocated )
		original = create_original( url, NULL );
	if( url )
		CFRelease( url );
	if( !original )
		return 1;
	if( !CFURLGetFileSystemRepresentation( original, true, (UInt8 *)out, sizeof( out )))
	{
		CFRelease( original );
		return 1;
	}
	CFRelease( original );
	printf( "%s\n", out );
	return 0;
}
