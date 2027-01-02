# A registerised compiler with the native code generator, without GHCi,
# profiling or documentation.  Stage 1 is compiled by the unregisterised boot
# compiler via C, and everything stage 1 compiles is native code.
GhcUnregisterised = NO
GhcWithNativeCodeGen = YES
GhcWithInterpreter = NO
GhcWithSMP = NO
GhcLibWays = v
GhcRTSWays =
SplitObjs = NO
HADDOCK_DOCS = NO
HSCOLOUR_SRCS = NO
BUILD_DOCBOOK_HTML = NO
BUILD_DOCBOOK_PS = NO
BUILD_DOCBOOK_PDF = NO
LATEX_DOCS = NO
GhcStage1HcOpts = -O
GhcStage2HcOpts = -O -fasm
GhcLibHcOpts = -O -fasm

# C flags for 2010 C, and -fwrapv for the C the unregisterised boot compiler
# generates
SRC_HC_OPTS = -H64m -O -optc-std=gnu89 -optc-fpermissive -optc-w -optc-fwrapv
SRC_CC_OPTS += -std=gnu89 -fpermissive -w -fwrapv
SRC_HSC2HS_OPTS += --cflag=-std=gnu89 --cflag=-fpermissive --cflag=-w
