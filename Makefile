export THEOS_PACKAGE_SCHEME = roothide

TARGET = iphone:latest:15.0
ARCHS = arm64 arm64e

# Restart the daemon on install. Killing locationd is disruptive but it
# relaunches immediately; fine for iterate-install-check.
INSTALL_TARGET_PROCESSES = locationd

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = GeoShim
GeoShim_FILES = Tweak.x GSConfig.m GSLocationFactory.m
GeoShim_CFLAGS = -fobjc-arc -Wall
GeoShim_FRAMEWORKS = CoreLocation Foundation
# libSandy (roothide fork): the app-side fallback applies a sandbox profile so
# it can read the prefs plist from inside a sandboxed app. Only the app branch
# calls it; locationd never does.
GeoShim_LIBRARIES = sandy

# The identifier lives in one place. Paths are resolved at runtime from the
# binary's own location (GSPaths.m), so there is no compile-time prefix and no
# libroothide dependency.
GeoShim_CFLAGS += -DGS_IDENTIFIER='@"xyz.regulad.geoshim"'

# Debug logging is on for development builds and stripped only from a release
# build (make package FINALPACKAGE=1), matching the theos ecosystem convention.
ifneq ($(FINALPACKAGE),1)
GeoShim_CFLAGS += -DGEOSHIM_DEBUG=1
endif

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += cli
SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
