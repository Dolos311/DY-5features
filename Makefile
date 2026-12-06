#
#  DYEma —— 以 DYYY 为底座；DYYY 有的按需保留/关闭，DYYY 没有的（本地礼物/伪装/续火花+自动触发/防误触）从 DAI 接进来
#  构建：macOS + Theos（rootless），iOS 14+
#
ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:14.0
THEOS ?= $(HOME)/theos
export THEOS_PACKAGE_SCHEME = rootless
export DEBUG = 0
FINALPACKAGE = 1
PACKAGE_VERSION = 1.0.0
INSTALL_TARGET_PROCESSES = Aweme

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = DYEma

# 只做这 6 个功能的独立小插件（不含 DYYY）
DYEma_FILES = $(wildcard Sources/Extra/*.m) $(wildcard Sources/Extra/*.xm) Sources/DYEmaEntry.m

DYEma_CFLAGS = -fobjc-arc -w -ISources/Extra
DYEma_FRAMEWORKS = UIKit Foundation QuartzCore AVFoundation AVFAudio Photos CoreAudio CoreMedia MobileCoreServices ImageIO UserNotifications
DYEma_LIBRARIES = sqlite3
DYEma_LDFLAGS = -lobjc -weak_framework AVFAudio
DYEma_LOGOS_DEFAULT_GENERATOR = internal

export THEOS_STRICT_LOGOS = 0
export ERROR_ON_WARNINGS = 0
export LOGOS_DEFAULT_GENERATOR = internal

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 Aweme 2>/dev/null || true"
