{
  autoreconfHook,
  classpath-devel,
  ecj-javac-wrapper,
  fetchurl,
  fetchGuixPatch,
  jamvm-1-bootstrap,
  lib,
  libffi,
  stdenv,
  strip-nondeterminism,
  zip,
  zlib,
}:
jamvm-1-bootstrap.overrideAttrs (
  finalAttrs: _: {
    version = "2.0.0";

    src = fetchurl {
      url = "mirror://sourceforge/jamvm/jamvm/JamVM%20${finalAttrs.version}/jamvm-${finalAttrs.version}.tar.gz";
      sha256 = "1nl0zxz8y5x8gwsrm7n32bry4dx8x70p8z3s9jbdvs8avyb8whkn";
    };

    patches = [
      (fetchGuixPatch "jamvm-2.0.0-disable-branch-patching.patch" "sha256-FWlBu1GccA2DGAhXfGesc63DQaF33bACBHeUr3ww5/Q=")
      (fetchGuixPatch "jamvm-2.0.0-opcode-guard.patch" "sha256-1QEYxmX85d2xqz+60Ys0C91B9vpiyVceD5lIe0Qe4Ms=")
      (fetchGuixPatch "jamvm-2.0.0-aarch64-support.patch" "sha256-nrad4KuP9zMSya6FX5SdxqThS4xMFKWDf2N0R/0R3mM=")
    ];

    postPatch = ''
      # Opaque classes
      rm -v src/classlib/gnuclasspath/lib/classes.zip
    '';

    nativeBuildInputs = [
      ecj-javac-wrapper
      strip-nondeterminism
      zip
    ]
    ++ lib.optional stdenv.hostPlatform.isAarch64 autoreconfHook;
    buildInputs = [
      classpath-devel
      libffi
      zlib
    ];

    configureFlags = [
      "--with-classpath-install-dir=${classpath-devel}"
      "--disable-int-caching"
      "--enable-runtime-reloc-checks"
      "--enable-ffi"
    ];
  }
)
