{
  clangStdenv,
  lib,
  runCommandWith,
  writeShellScript,
  fetchFromGitHub,
  fetchpatch,
  nixosTests,

  freetype,
  libjpeg,
  libpng,
  libtiff,
  giflib,
  libx11,
  libxext,
  libxrandr,
  libxcursor,
  libxkbfile,
  cairo,
  libglvnd,
  fontconfig,
  dbus,
  libGLU,
  fuse3,
  ffmpeg,
  pulseaudio,

  makeWrapper,
  python3,
  cmake,
  ninja,
  pkg-config,
  bison,
  flex,
  # Provides setcap, which the build looks for with find_package(Setcap REQUIRED)
  libcap,

  libbsd,
  openssl,

  xdg-user-dirs,

  addDriverRunpath,
}:
let
  stdenv = clangStdenv;

  # The build system invokes clang to compile Darwin executables.
  # In this case, our cc-wrapper must not be used.
  ccWrapperBypass =
    runCommandWith
      {
        inherit stdenv;
        name = "cc-wrapper-bypass";
        runLocal = false;
        derivationArgs = {
          template = writeShellScript "template" ''
            for (( i=1; i<=$#; i++)); do
              j=$((i+1))
              if [[ "''${!i}" == "-target" && "''${!j}" == *"darwin"* ]]; then
                # their flags must take precedence
                exec @unwrapped@ "$@" $NIX_CFLAGS_COMPILE
              fi
            done
            exec @wrapped@ "$@"
          '';
        };
      }
      ''
        unwrapped_bin=${stdenv.cc.cc}/bin
        wrapped_bin=${stdenv.cc}/bin

        mkdir -p $out/bin

        unwrapped=$unwrapped_bin/$CC wrapped=$wrapped_bin/$CC \
          substituteAll $template $out/bin/$CC
        unwrapped=$unwrapped_bin/$CXX wrapped=$wrapped_bin/$CXX \
          substituteAll $template $out/bin/$CXX

        chmod +x $out/bin/$CC $out/bin/$CXX
      '';

  wrappedLibs = [
    # To find all of them: rg -w wrap_elf

    # src/native/CMakeLists.txt
    freetype
    libjpeg
    libpng
    libtiff
    giflib
    libx11
    libxext
    libxrandr
    libxcursor
    libxkbfile
    cairo
    libglvnd
    fontconfig
    dbus
    libGLU

    # src/external/darling-dmg/CMakeLists.txt
    fuse3

    # src/CoreAudio/CMakeLists.txt
    ffmpeg
    pulseaudio
  ];
in
stdenv.mkDerivation {
  pname = "darling";
  version = "unstable-2026-06-09";

  src = fetchFromGitHub {
    owner = "darlinghq";
    repo = "darling";
    rev = "e947f0d5a3c6bba27e3631d9bf0da2a9840e6894";
    fetchSubmodules = true;
    hash = "sha256-ZPq433Bg3H6OJnMTcLOqZJ2vpSYdGyo/q6qGMbXKuYk=";
    # Remove 500MB of dependency test files to get under Hydra output limit
    postFetch = ''
      rm -r $out/src/external/openjdk/test
      rm -r $out/src/external/libmalloc/tests
      rm -r $out/src/external/libarchive/libarchive/tar/test
    '';
  };

  patches = [
    # fuse2 was removed from nixpkgs; port darling-dmg (hdiutil) to fuse3
    # https://github.com/darlinghq/darling-dmg/pull/108
    (fetchpatch {
      name = "darling-dmg-fuse3.patch";
      url = "https://github.com/darlinghq/darling-dmg/commit/bce2b6fc76cd43446b41e6fb0cb2935721b49105.patch";
      stripLen = 1;
      extraPrefix = "src/external/darling-dmg/";
      hash = "sha256-welyn9Uvfmq7DNz1MMuc7pHEJnXqAc9IHl5PDnlQ8mE=";
    })
  ];

  outputs = [
    "out"
    "sdk"
  ];

  postPatch = ''
    # We have to be careful - Patching everything indiscriminately
    # would affect Darwin scripts as well
    chmod +x src/external/bootstrap_cmds/migcom.tproj/mig.sh
    patchShebangs \
      src/external/bootstrap_cmds/migcom.tproj/mig.sh \
      src/external/darlingserver/scripts \
      src/external/openssl_certificates/scripts

    substituteInPlace src/startup/CMakeLists.txt --replace-fail SETUID ""
    substituteInPlace src/external/basic_cmds/CMakeLists.txt --replace-fail SETGID ""

    # Darling-specific parts of the fuse3 port, not covered by the upstream patch
    substituteInPlace src/external/darling-dmg/CMakeLists.txt \
      --replace-fail "pkg_check_modules(FUSE REQUIRED fuse)" "pkg_check_modules(FUSE REQUIRED fuse3)" \
      --replace-fail "wrap_elf(fuse libfuse.so)" "wrap_elf(fuse libfuse3.so)"
    substituteInPlace src/external/darling-dmg/src/main-fuse.h \
      --replace-fail "#include <fuse3/fuse.h>" "#include <fuse.h>"
    substituteInPlace src/external/darling-dmg/src/main-hdiutil.cpp \
      --replace-fail '"fusermount"' '"fusermount3"'

    # Fix compiler error: read of non-constexpr variable 'lastSlash' is not allowed in a constant expression (VLA error in templates)
    substituteInPlace src/external/cctools-port/cctools/ld64/src/ld/HeaderAndLoadCommands.hpp \
      --replace-fail "char frameworkName[strlen(lastSlash)+20];" "char* frameworkName = (char*)__builtin_alloca(strlen(lastSlash)+20);"

    # Fix compiler error: no member named 'clone' in 'Security::BlobCore'
    # The anchors avoid the tab-indented lines around them, as .nix files must not contain tabs
    substituteInPlace src/external/cctools-port/cctools/ld64/src/ld/code-sign-blobs/blob.h \
      --replace-fail "template <class BlobType>" "BlobCore *clone() const;

      template <class BlobType>"

    substituteInPlace src/external/cctools-port/cctools/ld64/src/ld/code-sign-blobs/blob.cpp \
      --replace-fail "BlobWrapper *BlobWrapper::alloc(const void *data, size_t length, Magic magic /* = _magic */)" "BlobCore *BlobCore::clone() const
      {
        size_t len = this->length();
        BlobCore *copy = (BlobCore *)malloc(len);
        if (copy) {
          memcpy(copy, this, len);
        }
        return copy;
      }

      BlobWrapper *BlobWrapper::alloc(const void *data, size_t length, Magic magic /* = _magic */)"
  '';

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    bison
    ccWrapperBypass
    cmake
    flex
    libcap
    makeWrapper
    ninja
    # Also a buildInput; the CA bundle is hashed with the openssl CLI at build time
    openssl
    pkg-config
    python3
  ];
  buildInputs = wrappedLibs ++ [
    libbsd
    openssl
    stdenv.cc.libc.linuxHeaders
  ];

  # Breaks valid paths like
  # Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/usr/include
  dontFixCmake = true;

  # src/external/objc4 forces OBJC_IS_DEBUG_BUILD=1, which conflicts with NDEBUG
  # TODO: Fix in a better way
  cmakeBuildType = " ";

  cmakeFlags = [
    "-DTARGET_i386=OFF"
    "-DCOMPILE_PY2_BYTECODE=OFF"
    "-DDARLINGSERVER_XDG_USER_DIR_CMD=${xdg-user-dirs}/bin/xdg-user-dir"
    "-DCMAKE_C_LINKER_DEPFILE_SUPPORTED=OFF"
    "-DCMAKE_CXX_LINKER_DEPFILE_SUPPORTED=OFF"
  ];

  env.NIX_CFLAGS_COMPILE = "-Wno-macro-redefined -Wno-unused-command-line-argument -fno-aligned-allocation";

  # Linux .so's are dlopen'd by wrapgen during the build
  env.LD_LIBRARY_PATH = lib.makeLibraryPath wrappedLibs;

  # Breaks shebangs of Darwin scripts
  dontPatchShebangs = true;

  # Disable broken symlink checks as Darling intentionally bundles dangling symlinks for its simulated macOS root prefix
  dontCheckForBrokenSymlinks = true;

  postInstall = ''
    # Install the SDK as a separate output
    mkdir -p $sdk

    sdkDir=$(readlink -f ../Developer)

    while read -r path; do
      dst="$sdk/Developer/''${path#$sdkDir}"

      if [[ -L "$path" ]]; then
        target=$(readlink -m "$path")
        if [[ -e "$target" && "$target" == "$NIX_BUILD_TOP"* && "$target" != "$sdkDir"* ]]; then
          # dereference
          cp -r -L "$path" "$dst"
        elif [[ -e "$target" ]]; then
          # preserve symlink
          cp -d "$path" "$dst"
        else
          # ignore symlink
          >&2 echo "Ignoring symlink $path -> $target"
        fi
      elif [[ -f $path ]]; then
        cp "$path" "$dst"
      elif [[ -d $path ]]; then
        mkdir -p "$dst"
      fi
    done < <(find $sdkDir)

    mkdir -p $sdk/bin
    cp src/external/cctools-port/cctools/ld64/src/*-ld $sdk/bin
    cp src/external/cctools-port/cctools/ar/*-{ar,ranlib} $sdk/bin
  '';

  postFixup = ''
    echo "Checking for references to $NIX_STORE in Darling root..."

    set +e
    grep -r --exclude=mldr "$NIX_STORE" $out/libexec/darling
    ret=$?
    set -e

    if [[ $ret == 0 ]]; then
      echo "Found references to $NIX_STORE in Darling root (see above)"
      exit 1
    fi

    patchelf --add-rpath "${lib.makeLibraryPath wrappedLibs}:${addDriverRunpath.driverLink}/lib" \
      $out/libexec/darling/usr/libexec/darling/mldr
  '';

  passthru.tests.nixos = nixosTests.darling;

  meta = with lib; {
    description = "Open-source Darwin/macOS emulation layer for Linux";
    homepage = "https://www.darlinghq.org";
    changelog = "https://github.com/darlinghq/darling/releases";
    license = licenses.gpl3Plus;
    maintainers = with maintainers; [ kirillrdy ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "darling";
  };
}
