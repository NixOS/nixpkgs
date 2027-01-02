{
  lib,
  stdenv,
  boost-build,
  boost186,
  fetchFromGitHub,
  cctools,
  cmake,
  libiconv,
  openssl,
  python3,
  zlib,
}:

let
  # nixpkgs-update: no auto update
  version = "1.2.20";

  # Make sure we override python, so the correct version is chosen
  # for the bindings, if overridden
  boostPython = boost186.override {
    enablePython = true;
    python = python3;
  };
in

stdenv.mkDerivation (finalAttrs: {
  pname = "libtorrent-rasterbar";
  inherit version;

  src = fetchFromGitHub {
    owner = "arvidn";
    repo = "libtorrent";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ImiCxOXIBXJ0L2NdPCVUUd73y6/OekwQZcjChVANc1M=";
  };

  nativeBuildInputs = [
    boost-build
    cmake
    python3
    python3.pkgs.setuptools
  ];

  buildInputs = [
    boostPython
    libiconv
    openssl
    python3
    zlib
  ];

  strictDeps = true;
  __structuredAttrs = true;

  patches = [
    ./python-destdir.patch
  ];

  postPatch = ''
    # https://github.com/arvidn/libtorrent/issues/6865
    substituteInPlace cmake/Modules/GeneratePkgConfig/target-compile-settings.cmake.in \
      --replace-fail \
        'set(_INSTALL_LIBDIR "@CMAKE_INSTALL_LIBDIR@")' \
        'set(_INSTALL_LIBDIR "@CMAKE_INSTALL_LIBDIR@")
         set(_INSTALL_FULL_LIBDIR "@CMAKE_INSTALL_FULL_LIBDIR@")'

    # a: libdir=''${prefix}//nix/store/...
    # b: libdir=/nix/store/...
    # https://github.com/NixOS/nixpkgs/issues/144170
    substituteInPlace cmake/Modules/GeneratePkgConfig/pkg-config.cmake.in \
      --replace-fail '$'{prefix}/@_INSTALL_LIBDIR@ @_INSTALL_FULL_LIBDIR@

    # egg_info's -b is --tag-build, not --build-base: it appends the source
    # directory to the version string, which setuptools rejects as not PEP 440
    substituteInPlace bindings/python/CMakeLists.txt \
      --replace-fail 'egg_info -b "''${CMAKE_CURRENT_SOURCE_DIR}"' 'egg_info'

    # _PYTHON3_SITE_ARCH is probed with distutils.sysconfig, which no longer
    # exists in Python > 3.11 (and setuptools 81+ dropped the shim)
    substituteInPlace bindings/python/CMakeLists.txt \
      --replace-fail '"''${_PYTHON3_SITE_ARCH}"' '"${python3.sitePackages}"'
  ''
  # the python bindings build with b2's darwin toolset, which defaults to g++
  # and to the GNU libtool that happens to be on PATH;
  # boostPython is built untagged, the -mt name is MacPorts'
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace Jamfile \
      --replace-fail '<name>boost_system-mt' '<name>boost_system'
    echo "using darwin : : ${stdenv.cc.targetPrefix}c++ : <archiver>${lib.getExe' cctools "libtool"} ;" > "$NIX_BUILD_TOP/user-config.jam"
    export BOOST_BUILD_USER_CONFIG="$NIX_BUILD_TOP/user-config.jam"
  '';

  postInstall = ''
    pyDir="$python/${python3.sitePackages}"
    install -d "$pyDir"

    finalPrefix=''${prefix}

    mapfile -t pyFiles < <(find "$out" \
      \( -type f -name 'libtorrent*.so' \) \
      -o -type d -name 'libtorrent*.egg-info' \
      -o -type d -name 'libtorrent*.dist-info')
    (( ''${#pyFiles[@]} )) || die "python bindings not found in $out"

    mv -t "$pyDir" -- "''${pyFiles[@]}"

    while IFS= read -r pcFile; do
      substituteInPlace "$pcFile" --replace-fail "$out" "$finalPrefix"

      if grep -qF -- "$dev" "$pcFile"; then
        substituteInPlace "$pcFile" --replace-fail "$dev" "$finalPrefix"
      fi

      moveToOutput "$pcFile" "$dev"
    done < <(find "$out" -type f -name '*.pc')
  '';

  outputs = [
    "out"
    "dev"
    "python"
  ];

  cmakeFlags = [
    (lib.cmakeBool "python-bindings" true)
    (lib.cmakeBool "python-install-system-dir" false)
    (lib.cmakeBool "python-egg-info" true)
  ];

  meta = {
    homepage = "https://libtorrent.org/";
    description = "C++ BitTorrent implementation focusing on efficiency and scalability";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
