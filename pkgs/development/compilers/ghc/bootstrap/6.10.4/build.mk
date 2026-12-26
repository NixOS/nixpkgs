# An unregisterised compiler via C, without GHCi, the native code generator,
# profiling or documentation
GhcUnregisterised = YES
GhcWithNativeCodeGen = NO
GhcWithInterpreter = NO
GhcWithSMP = NO
GhcLibWays =
GhcRTSWays =
SplitObjs = NO
HADDOCK_DOCS = NO
BUILD_DOCBOOK_HTML = NO
BUILD_DOCBOOK_PS = NO
BUILD_DOCBOOK_PDF = NO
XMLDocWays =

# C flags for 2009 C, and -fwrapv for the generated C
SRC_CC_OPTS += -std=gnu89 -fpermissive -w -fwrapv
SRC_HC_OPTS += -optc-std=gnu89 -optc-fpermissive -optc-w -optc-fwrapv
SRC_HSC2HS_OPTS += --cflag=-std=gnu89 --cflag=-fpermissive --cflag=-w
