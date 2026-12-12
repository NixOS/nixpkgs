# A registerised compiler with the native code generator, without GHCi,
# profiling or documentation
GhcUnregisterised = NO
GhcWithNativeCodeGen = YES
GhcWithInterpreter = NO
GhcWithSMP = NO
GhcLibWays = v
GhcRTSWays =
# Static only, as the GHCs before 7.8
DYNAMIC_BY_DEFAULT = NO
DYNAMIC_GHC_PROGRAMS = NO
DYNAMIC_TOO = NO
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

# C flags for 2014 C, and -fwrapv for any C the compilers generate
SRC_HC_OPTS = -H64m -O -optc-std=gnu89 -optc-fpermissive -optc-w -optc-fwrapv
SRC_CC_OPTS += -std=gnu89 -fpermissive -w -fwrapv
SRC_HSC2HS_OPTS += --cflag=-std=gnu89 --cflag=-fpermissive --cflag=-w
