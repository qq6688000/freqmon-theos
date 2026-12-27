ARCHS = arm64
TARGET = iphone:clang:16.0:16.0
INSTALL_TARGET_PROCESSES =

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = cheat_float
cheat_float_FILES = cheat_float.m
cheat_float_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore
cheat_float_INSTALL_PATH = /usr/lib

include $(THEOS_MAKE_PATH)/library.mk
