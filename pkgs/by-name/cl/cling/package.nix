{
  apple-sdk,
  cmake,
  fetchFromGitHub,
  git,
  lib,
  libffi,
  llvmPackages_20,
  makeWrapper,
  ncurses,
  python3,
  zlib,

  # The compiler used to *compile* Cling, independent of the LLVM/Clang that
  # Cling is built against (the root-project/llvm-project fork checked out below)
  # and of llvmPackages_20 (used only for the runtime wrapper flags). The compiler
  # can affect the runtime include and lib directories Cling expects, and since
  # Cling builds against a fork of Clang we use Clang as the compiler too for
  # consistency.
  # NOTE: LLVM 22 changed how C2y extension warnings are handled which triggers
  # errors, thus we pin our LLVM toolchain to version 21
  # https://releases.llvm.org/22.1.0/tools/clang/docs/ReleaseNotes.html#c2y-feature-support
  llvmPackages_21,

  # For runtime C++ standard library
  gcc-unwrapped,

  # Build with debug symbols
  debug ? false,

  # Build with libc++ (LLVM) rather than stdlibc++ (GCC).
  # This is experimental and not all features work.
  useLLVMLibcxx ? llvmPackages_21.stdenv.hostPlatform.isDarwin,
}:

let
  stdenv = llvmPackages_21.stdenv;

  version = "1.3";

  clingSrc = fetchFromGitHub {
    owner = "root-project";
    repo = "cling";
    rev = "v${version}";
    sha256 = "sha256-/qCHd9KfPW4dMjktaSdnJG+VDD1lLSI4ZFllTcxWsmc=";
  };

  unwrapped = stdenv.mkDerivation {
    pname = "cling-unwrapped";
    inherit version;

    src = fetchFromGitHub {
      owner = "root-project";
      repo = "llvm-project";
      rev = "cling-llvm20-20260119-01";
      sha256 = "sha256-fv7nrpZ5Dhbf+nW0ED0pkc8NDBXeaBs9MV2TW6o7FGU=";
    };

    preConfigure = ''
      cp -r ${clingSrc} cling-source

      # cling 1.3 only builds the clingUserInterface library (which the cling
      # driver always links) when CLING_INCLUDE_TESTS is on. Always build it.
      chmod -R u+w cling-source
      pushd cling-source
      patch -p1 < ${./always-build-user-interface.patch}
      popd

      cd llvm
    '';

    nativeBuildInputs = [
      python3
      git
      cmake
    ];
    buildInputs = [
      libffi
      ncurses
      zlib
    ];

    strictDeps = true;

    cmakeBuildType = if debug then "Debug" else "Release";

    cmakeFlags = [
      "-DLLVM_EXTERNAL_PROJECTS=cling"
      "-DLLVM_EXTERNAL_CLING_SOURCE_DIR=../../cling-source"
      "-DLLVM_ENABLE_PROJECTS=clang"
      "-DLLVM_TARGETS_TO_BUILD=host;NVPTX"
      "-DLLVM_INCLUDE_TESTS=OFF"
      "-DLLVM_ENABLE_RTTI=ON"
    ]
    ++ lib.optionals useLLVMLibcxx [
      "-DLLVM_ENABLE_LIBCXX=ON"
      "-DLLVM_ENABLE_LIBCXXABI=ON"
    ];

    env.CPPFLAGS = lib.optionalString useLLVMLibcxx "-stdlib=libc++";

    postInstall = ''
      mkdir -p $out/share/Jupyter
      cp -r ../../cling-source/tools/Jupyter/kernel $out/share/Jupyter
    '';

    dontStrip = debug;

    meta = {
      description = "Interactive C++ Interpreter";
      mainProgram = "cling";
      homepage = "https://root.cern/cling/";
      license = with lib.licenses; [
        lgpl21
        ncsa
      ];
      maintainers = with lib.maintainers; [ thomasjm ];
      platforms = lib.platforms.unix;
    };
  };

  # The flags passed to the wrapped cling should
  # a) prevent it from searching for system include files and libs, and
  # b) provide it with the include files and libs it needs (C and C++ standard library plus
  # its own stuff)

  # These are also exposed as cling.flags because it's handy to be able to pass them to tools
  # that wrap Cling, particularly Jupyter kernels such as xeus-cling and the built-in
  # jupyter-cling-kernel, which use Cling as a library.
  # Thus, if you're packaging a Jupyter kernel, you either need to pass these flags as extra
  # args to xcpp (for xeus-cling) or put them in the environment variable CLING_OPTS
  # (for jupyter-cling-kernel).
  flags = [
    "-nostdinc"
    "-nostdinc++"

    "-resource-dir"
    "${llvmPackages_20.llvm.lib}/lib"

    "-isystem"
    "${lib.getLib unwrapped}/lib/clang/20/include"
  ]
  ++ lib.optionals useLLVMLibcxx [
    "-I"
    "${lib.getDev llvmPackages_20.libcxx}/include/c++/v1"
    "-L"
    "${llvmPackages_20.libcxx}/lib"
    "-l"
    "${llvmPackages_20.libcxx}/lib/libc++${stdenv.hostPlatform.extensions.sharedLibrary}"
  ]
  ++ lib.optionals (!useLLVMLibcxx) [
    "-I"
    "${gcc-unwrapped}/include/c++/${gcc-unwrapped.version}"
    "-I"
    "${gcc-unwrapped}/include/c++/${gcc-unwrapped.version}/${stdenv.hostPlatform.config}"
  ]
  ++ [
    # System libc on Linux
    # On Darwin, this is an empty directory, so we need a separate include with
    # apple-sdk (see below)
    "-isystem"
    "${lib.getDev stdenv.cc.libc}/include"

    # cling includes
    "-isystem"
    "${lib.getDev unwrapped}/include"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # On Darwin, we need the system includes
    "-isystem"
    "${apple-sdk}/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/usr/include"
  ];

in

stdenv.mkDerivation {
  pname = "cling";
  version = unwrapped.version;

  nativeBuildInputs = [ makeWrapper ];
  inherit unwrapped flags;
  inherit (unwrapped) meta;

  dontUnpack = true;
  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    makeWrapper $unwrapped/bin/cling $out/bin/cling \
      --add-flags "$flags"

    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck

    output=$($out/bin/cling <<EOF
    #include <iostream>
    std::cout << "hello world" << std::endl
    EOF
    )

    echo "$output" | grep -q "Type C++ code and press enter to run it"
    echo "$output" | grep -q "hello world"

    runHook postCheck
  '';

  dontInstall = true;
}
