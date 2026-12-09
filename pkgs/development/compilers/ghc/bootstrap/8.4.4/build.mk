# A registerised compiler with the native code generator, statically linked,
# without GHCi, profiling or documentation.  The threaded runtime system is
# built for iserv, which links against it.
GhcUnregisterised = NO
GhcWithNativeCodeGen = YES
GhcWithInterpreter = NO
GhcWithSMP = NO
GhcLibWays = v
GhcRTSWays = thr
DYNAMIC_BY_DEFAULT = NO
DYNAMIC_GHC_PROGRAMS = NO
DYNAMIC_TOO = NO
BUILD_PROF_LIBS = NO
SplitObjs = NO
SplitSections = NO
HADDOCK_DOCS = NO
HSCOLOUR_SRCS = NO
BUILD_SPHINX_HTML = NO
BUILD_SPHINX_PDF = NO
BUILD_MAN = NO
GhcStage1HcOpts = -O
GhcStage2HcOpts = -O -fasm
GhcLibHcOpts = -O -fasm

# C flags for C99, which integer-gmp needs
SRC_HC_OPTS = -H64m -O -optc-std=gnu11 -optc-w
SRC_CC_OPTS += -std=gnu11 -w
SRC_HSC2HS_OPTS += --cflag=-std=gnu11 --cflag=-w
