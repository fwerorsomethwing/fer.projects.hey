export THEOS_DEVICE_IP ?= 127.0.0.1
export THEOS_DEVICE_PORT ?= 22
ARCHS = armv7 arm64
TARGET := iphone:clang:10.3:7.0

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = CoolBooterApp

CoolBooterApp_FILES = $(wildcard Sources/CoolBooterApp/*.m)
CoolBooterApp_CFLAGS = -fobjc-arc
CoolBooterApp_FRAMEWORKS = UIKit CoreGraphics Foundation
CoolBooterApp_PRIVATE_FRAMEWORKS =
CoolBooterApp_LDFLAGS = -Lscripts -lkloader
# kloader debe compilarse por separado desde ios-kexec-utils
# (https://github.com/coolstar/ios-kexec-utils) y colocarse en scripts/

include $(THEOS_MAKE_PATH)/application.mk

after-install::
	install.exec "killall -9 SpringBoard"
