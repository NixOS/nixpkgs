{
  lib,
  bazel_7,
  bazel-buildtools,
  cacert,
  cmake,
  envoy,
  fetchFromGitHub,
  gn,
  jdk21_headless,
  jq,
  libxcrypt,
  linuxHeaders,
  llvmPackages,
  lndir,
  ninja,
  protoc-gen-validate,
  python312,
  stdenvAdapters,
  writeShellScript,
  yq-go,
}:

let
  stdenv =
    if llvmPackages.libcxxStdenv.hostPlatform.isLinux then
      stdenvAdapters.useMoldLinker llvmPackages.libcxxStdenv
    else
      llvmPackages.libcxxStdenv;
  version = "1.37.0-rc3-unstable-2026-11-02";
  bazelCcCompiler =
    if stdenv.buildPlatform.isDarwin then
      if stdenv.buildPlatform.isAarch64 then "cc-compiler-darwin_arm64" else "cc-compiler-darwin_x86_64"
    else if stdenv.buildPlatform.isAarch64 then
      "cc-compiler-aarch64"
    else
      "cc-compiler-k8";

  src = fetchFromGitHub {
    owner = "pomerium";
    repo = "envoy-custom";
    rev = "e7b75c3a606de275146897f0f787fe3cf80ead22";
    hash = "sha256-zL68YIgBuFQujtnbKVLU9lRlZ6B0FAeeMxk+IoIkzGY=";
  };

  patchEnvoyTree = writeShellScript "patch-envoy-tree" ''
    exec ${python312.interpreter} ${./patch-envoy-tree.py} \
      --python "${python312}/bin/python" \
      --bash "${stdenv.shell}" \
      --pgv-build "${./envoy-pgv.BUILD.bazel}" \
      "$@"
  '';

  extraToolchains = [
    "//bazel/nix:local_sh"
    "//bazel/nix:jq_nix"
    "@rules_foreign_cc//toolchains:preinstalled_cmake_toolchain"
    "@rules_foreign_cc//toolchains:preinstalled_ninja_toolchain"
    "@rules_foreign_cc//toolchains:preinstalled_make_toolchain"
    "@rules_foreign_cc//toolchains:preinstalled_autoconf_toolchain"
    "@rules_foreign_cc//toolchains:preinstalled_automake_toolchain"
    "@rules_foreign_cc//toolchains:preinstalled_m4_toolchain"
    "@rules_foreign_cc//toolchains:preinstalled_pkgconfig_toolchain"
    "@local_config_cc_toolchains//:all"
  ];

  commonCommandArgs = [
    "--repository_disable_download"
    "--repo_env=BAZEL_HTTP_RULES_URLS_AS_DEFAULT_CANONICAL_ID=0"
    "--curses=no"
    "-c"
    "opt"
    "--spawn_strategy=standalone"
    "--noincompatible_strict_action_env"
    "--repo_env=CC=${stdenv.cc}/bin/clang"
    "--action_env=CMAKE_POLICY_VERSION_MINIMUM=3.5"
    "--cxxopt=-Wno-error"
    "--cxxopt=-include"
    "--cxxopt=cstdint"
    "--per_file_copt=external/com_github_google_tcmalloc/.*@-Wno-changes-meaning"
    "--verbose_failures"
    "--define=force_libcpp=enabled"
    "--@envoy//bazel:libc++=true"
    "--incompatible_enable_cc_toolchain_resolution=true"
    "--extra_toolchains=${lib.concatStringsSep "," extraToolchains}"
    "--java_runtime_version=local_jdk"
    "--tool_java_runtime_version=local_jdk"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--linkopt=-Wl,-z,noexecstack"
    "--linkopt=-Wl,--build-id=sha1"
    "--action_env=BAZEL_LINKLIBS=-lc++:-lc++abi"
    "--action_env=BAZEL_LINKOPTS=-lm:-pthread"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--action_env=PATH"
    "--host_action_env=PATH"
    "--action_env=BAZEL_LINKLIBS=-lc++"
    "--action_env=BAZEL_LINKOPTS=-lm"
    "--action_env=SDKROOT"
    "--host_action_env=SDKROOT"
    "--action_env=DEVELOPER_DIR"
    "--host_action_env=DEVELOPER_DIR"
    "--action_env=NIX_CFLAGS_COMPILE"
    "--host_action_env=NIX_CFLAGS_COMPILE"
    "--action_env=NIX_CFLAGS_COMPILE_${stdenv.cc.suffixSalt}"
    "--host_action_env=NIX_CFLAGS_COMPILE_${stdenv.cc.suffixSalt}"
    "--action_env=NIX_CXXSTDLIB_COMPILE_${stdenv.cc.suffixSalt}"
    "--host_action_env=NIX_CXXSTDLIB_COMPILE_${stdenv.cc.suffixSalt}"
    "--action_env=NIX_LDFLAGS"
    "--host_action_env=NIX_LDFLAGS"
    "--action_env=NIX_LDFLAGS_${stdenv.cc.suffixSalt}"
    "--host_action_env=NIX_LDFLAGS_${stdenv.cc.suffixSalt}"
    "--macos_minimum_os=14.0"
    "--host_macos_minimum_os=14.0"
    "--host_copt=-mmacosx-version-min=14.0"
    "--features=-layering_check"
    "--host_features=-layering_check"
  ]
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [
    "--define=tcmalloc=disabled"
  ];

  nativeBuildInputs = [
    bazel-buildtools
    cmake
    gn
    jdk21_headless
    ninja
    python312
  ];

  discoverDeps = writeShellScript "discover-deps-pomerium-envoy" ''
    set -euo pipefail
    export PATH="${
      lib.makeBinPath (
        [
          bazel_7
          stdenv.cc
        ]
        ++ nativeBuildInputs
      )
    }:$PATH"
    export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
    export JAVA_HOME="${jdk21_headless.home}"
    export CC="${stdenv.cc}/bin/cc"
    export CXX="${stdenv.cc}/bin/c++"
    exec ${python312.interpreter} ${envoy.discoverDepsScript} \
      --bazel-target //:envoy \
      ${
        lib.escapeShellArgs (
          map (f: "--bazel-flag=${f}") (
            lib.filter (f: f != "--repository_disable_download") commonCommandArgs
          )
          ++ [
            "--variant-flag="
            "--variant-flag=--platforms=//bazel/nix:darwin_arm64 --extra_toolchains=//bazel/nix:darwin_arm64_cc_toolchain"
          ]
        )
      } \
      "$@"
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "pomerium-envoy";
  inherit version src;

  strictDeps = true;
  __structuredAttrs = true;

  patches = [
    ./0001-envoy-use-system-toolchains.patch
  ];

  bazelRepoCache = envoy.mkRepoCache {
    name = "pomerium-envoy-${version}-repo-cache";
    depsFile = ./envoy-deps.json;
  };

  inherit nativeBuildInputs;
  buildInputs = [
    libxcrypt
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux linuxHeaders;

  dontUseCmakeConfigure = true;
  dontUseGnConfigure = true;
  dontUseNinjaInstall = true;

  requiredSystemFeatures = [ "big-parallel" ];

  env = {
    JAVA_HOME = jdk21_headless.home;
  };

  prePatch = ''
    # Drop OCI image and compile_commands targets from BUILD (not needed for the envoy binary).
    buildozer 'delete' \
      //:%image \
      //:%refresh_compile_commands
    buildozer 'fix unusedLoads' //:__pkg__

    # Drop hermetic LLVM/sysroot toolchains, OCI rules, and compile_commands from WORKSPACE.
    buildozer 'delete' \
      //WORKSPACE:hedron_compile_commands \
      //WORKSPACE:toolchains_llvm \
      //WORKSPACE:rules_oci \
      //WORKSPACE:oci \
      //WORKSPACE:%rules_oci_dependencies \
      //WORKSPACE:%pomerium_envoy_toolchains \
      //WORKSPACE:%load_sysroots \
      //WORKSPACE:%load_cxx_cross_libs \
      //WORKSPACE:%load_llvm_extras \
      //WORKSPACE:%llvm_register_toolchains
    buildozer 'print kind' //WORKSPACE:all \
      | sed -n 's/^hedron_.*/\/\/WORKSPACE:%&/p' \
      | xargs buildozer 'delete'
    buildozer 'fix unusedLoads' //WORKSPACE:__pkg__

    # Patch the upstream @envoy archive during Bazel fetch and drop the incompatible luajit patch.
    buildozer 'add patch_cmds ${patchEnvoyTree}' //WORKSPACE:envoy
    buildozer 'remove patches //patches/luajit:0001-libunwind-fde-offset.patch' //WORKSPACE:luajit
  '';

  postPatch = ''
    rm -f .bazelversion
    echo "${src.rev}" > SOURCE_VERSION

    mkdir -p bazel/nix
    substitute ${./envoy-bazel-nix.BUILD.bazel} bazel/nix/BUILD.bazel \
      --subst-var-by bash "${stdenv.shell}" \
      --subst-var-by cc_compiler "${bazelCcCompiler}"
    ln -sf "${protoc-gen-validate}/bin/protoc-gen-validate" bazel/nix/protoc-gen-validate
    ln -sf "${yq-go}/bin/yq" bazel/nix/yq
    ln -sf "${jq}/bin/jq" bazel/nix/jq
  '';

  preBuildPhases = [ "preBuildPhase" ];

  preBuildPhase =
    lib.optionalString (finalAttrs.bazelRepoCache != null) ''
      # repo_cache needs to be writable even in air-gapped builds
      mkdir repo_cache
      ${lndir}/bin/lndir -silent ${finalAttrs.bazelRepoCache}/repo_cache repo_cache
    ''
    + ''
      true
    '';

  buildPhase = ''
    runHook preBuild

    export HOME=$(mktemp -d)
    export BAZEL_USE_CPP_ONLY_TOOLCHAIN=1
    export USER=homeless-shelter
    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      export NIX_CFLAGS_COMPILE_${stdenv.cc.suffixSalt}="''${NIX_CFLAGS_COMPILE:-}"
      export NIX_CXXSTDLIB_COMPILE_${stdenv.cc.suffixSalt}="''${NIX_CXXSTDLIB_COMPILE:-}"
      export NIX_LDFLAGS_${stdenv.cc.suffixSalt}="''${NIX_LDFLAGS:-}"
    ''}
    echo repo_cache >> .bazelignore

    {
      echo "build --jobs=$NIX_BUILD_CORES"
      ${lib.optionalString stdenv.hostPlatform.isLinux ''
        for flag in $NIX_CFLAGS_COMPILE $NIX_CXXSTDLIB_COMPILE; do
          echo "build --copt=$flag"
          echo "build --host_copt=$flag"
        done
        for flag in $NIX_LDFLAGS; do
          echo "build --linkopt=-Wl,$flag"
          echo "build --host_linkopt=-Wl,$flag"
        done
      ''}
    } >> user.bazelrc

    ${bazel_7}/bin/bazel \
      --server_javabase=${jdk21_headless.home} \
      --batch \
      build \
      --repository_cache=repo_cache \
      ${lib.escapeShellArgs commonCommandArgs} \
      //:envoy

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm0755 bazel-bin/envoy "$out/bin/envoy"
    runHook postInstall
  '';

  passthru = {
    inherit discoverDeps patchEnvoyTree;
    updateScript = writeShellScript "update-pomerium-envoy" ''
      set -euo pipefail
      export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
      exec ${python312.interpreter} ${./update-envoy.py} \
        --discover-deps ${discoverDeps} \
        "$@"
    '';
  };

  meta = {
    homepage = "https://github.com/pomerium/envoy-custom";
    description = "Custom Envoy build with Pomerium extensions";
    mainProgram = "envoy";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ lukegb ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
