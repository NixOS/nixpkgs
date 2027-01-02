{
  lib,
  stdenv,
  fetchpatch,
  fetchurl,
  pcre2,
  pkg-config,
  libsepol,
  enablePython ? false,
  swig ? null,
  python3 ? null,
  python3Packages ? null,
  fts,
  gitUpdater,
  testers,
}:

assert enablePython -> swig != null && python3 != null && !stdenv.hostPlatform.isStatic;

stdenv.mkDerivation (finalAttrs: {
  pname = "libselinux";
  version = "3.11";
  inherit (libsepol) se_url;

  outputs = [
    "bin"
    "out"
    "dev"
    "man"
  ]
  ++ lib.optional enablePython "py";

  src = fetchurl {
    url = "${finalAttrs.se_url}/${finalAttrs.version}/libselinux-${finalAttrs.version}.tar.gz";
    hash = "sha256-c9QZxuIOh0rapAGTcsvQl+7PTSduE/J+xeZ9NcC9IDw=";
  };

  patches = [
    # Python bindings build with SWIG 4.5.0
    (fetchpatch {
      name = "pyunicode.patch";
      url = "https://github.com/SELinuxProject/selinux/commit/fb518ff492cd6a286f35b415cbd7fd0f6e3faedb.patch";
      stripLen = 1;
      hash = "sha256-Y/I7DZ6YXL+YvakVgXkOPJILNxBEn0coacwSQwFRFxY=";
    })
  ];

  nativeBuildInputs = [
    pkg-config
    python3
  ]
  ++ lib.optionals enablePython [
    python3Packages.build
    python3Packages.pip
    python3Packages.setuptools
    python3Packages.wheel
    swig
  ];
  buildInputs = [
    libsepol
    pcre2
    fts
  ]
  ++ lib.optionals enablePython [ python3 ];

  strictDeps = true;

  # drop fortify here since package uses it by default, leading to compile error:
  # command-line>:0:0: error: "_FORTIFY_SOURCE" redefined [-Werror]
  hardeningDisable = [ "fortify" ];

  env = {
    NIX_CFLAGS_COMPILE = "-Wno-error -D_FILE_OFFSET_BITS=64";
  }
  //
    lib.optionalAttrs (stdenv.cc.bintools.isLLVM && lib.versionAtLeast stdenv.cc.bintools.version "17")
      {
        NIX_LDFLAGS = "--undefined-version";
      };

  makeFlags = [
    "PREFIX=$(out)"
    "INCDIR=$(dev)/include/selinux"
    "INCLUDEDIR=$(dev)/include"
    "MAN3DIR=$(man)/share/man/man3"
    "MAN5DIR=$(man)/share/man/man5"
    "MAN8DIR=$(man)/share/man/man8"
    "SBINDIR=$(bin)/sbin"
    "SHLIBDIR=$(out)/lib"

    "LIBSEPOLA=${lib.getLib libsepol}/lib/libsepol.a"
    "ARCH=${stdenv.hostPlatform.linuxArch}"
  ]
  ++ lib.optionals (fts != null) [
    "FTS_LDLIBS=-lfts"
  ]
  ++ lib.optionals stdenv.hostPlatform.isStatic [
    "DISABLE_SHARED=y"
  ]
  ++ lib.optionals enablePython [
    "PYTHON=${python3.pythonOnBuildForHost.interpreter}"
    "PYTHONLIBDIR=$(py)/${python3.sitePackages}"
    "PYTHON_SETUP_ARGS=--no-build-isolation"
  ]
  ++
    lib.optionals (stdenv.buildPlatform.parsed.kernel.name != stdenv.hostPlatform.parsed.kernel.name)
      [
        "OS=${if stdenv.hostPlatform.isDarwin then "Darwin" else "Linux"}"
      ];

  preInstall = lib.optionalString enablePython ''
    mkdir -p $py/${python3.sitePackages}/selinux
  '';

  installTargets = [ "install" ] ++ lib.optional enablePython "install-pywrap";

  preFixup = lib.optionalString enablePython ''
    mv $out/${python3.sitePackages}/selinux/* $py/${python3.sitePackages}/selinux/
    rm -rf $out/lib/python*

    # We need to fix this symlink so it's named correctly for cross compiles.
    # e.g. the Makefile would put _selinux.cpython-313-x86_64-linux-gnu.so -> selinux/_selinux.cpython-313-x86_64-linux-gnu.so
    # here on a cross compile for aarch64, but put the aarch64 file in the selinux directory
    pushd .
    cd $py/${python3.sitePackages}
    [ -f "$(ls selinux/_selinux.*${stdenv.hostPlatform.extensions.sharedLibrary})" ] || {
      echo "selinux shared library not found!" >&2
      exit 1
    }
    rm -vf _selinux.*${stdenv.hostPlatform.extensions.sharedLibrary}
    ln -vsf selinux/_selinux.*${stdenv.hostPlatform.extensions.sharedLibrary}
    popd
  '';

  __structuredAttrs = true;

  passthru = {
    updateScript = gitUpdater {
      url = "https://github.com/SELinuxProject/selinux";
      # Skips release candidates and the date tags of old releases
      allowedVersions = "^[0-9]+\\.[0-9]+(\\.[0-9]+)?$";
    };
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  meta = removeAttrs libsepol.meta [ "outputsToInstall" ] // {
    description = "SELinux core library";
    pkgConfigModules = [ "libselinux" ];
  };
})
