# A registerised compiler with the native code generator, GHCi and the
# threaded runtime system, statically linked, without profiling or
# documentation.  8.8.4's DynFlags.hs does not compile without GHCi, and the
# Hadrian of later releases runs with -qg, which a runtime system without SMP
# rejects.
GhcUnregisterised = NO
GhcWithNativeCodeGen = YES
GhcWithInterpreter = YES
GhcWithSMP = YES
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
