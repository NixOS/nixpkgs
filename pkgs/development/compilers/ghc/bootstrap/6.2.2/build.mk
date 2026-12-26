# An unregisterised compiler via C, without GHCi, the native code generator,
# profiling or documentation
GhcUnregisterised = YES
GhcWithNativeCodeGen = NO
GhcWithInterpreter = NO
GhcLibWays =
GhcRTSWays =
SplitObjs = NO
GhcLibsWithReadline = NO
SGMLDocWays =
XMLDocWays =

# C flags for 2004 C, and -D_GNU_SOURCE for struct ucred
SRC_CC_OPTS += -std=gnu89 -fpermissive -w -fwrapv -D_GNU_SOURCE
SRC_HC_OPTS += -optc-std=gnu89 -optc-fpermissive -optc-w -optc-fwrapv
SRC_HSC2HS_OPTS += --cflag=-std=gnu89 --cflag=-fpermissive --cflag=-w --cflag=-D_GNU_SOURCE
