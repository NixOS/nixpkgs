{
  lib,
  stdenv,
  cacert,
  cargo,
  clippy,
  cmake,
  envoy,
  fetchFromGitHub,
  fetchpatch,
  fetchurl,
  git,
  gnumake,
  gnugrep,
  gnused,
  jdk21_headless,
  jq,
  libiconv,
  linkFarm,
  linuxHeaders,
  llvmPackages,
  lndir,
  ninja,
  nix-update-script,
  nixosTests,
  perl,
  pkg-config,
  protoc-gen-validate,
  python3,
  runCommand,
  rustPlatform,
  rustc,
  rustfmt,
  stdenvAdapters,
  which,
  writeShellScript,
  yq-go,
  bazel_8,

  # v8, wamr, wasmtime, disabled
  wasmRuntime ? "wasmtime",
}:

let
  version = "1.40.2";
  rustTriple = stdenv.buildPlatform.rust.rustcTargetSpec;
  bazelCcCompiler =
    if stdenv.buildPlatform.isDarwin then
      if stdenv.buildPlatform.isAarch64 then "cc-compiler-darwin_arm64" else "cc-compiler-darwin_x86_64"
    else if stdenv.buildPlatform.isAarch64 then
      "cc-compiler-aarch64"
    else
      "cc-compiler-k8";
  # Include jinja2 for V8's source build (wasmRuntime = "v8"), avoiding @v8_python_deps pip fetches.
  python3Env = python3.withPackages (ps: [ ps.jinja2 ]);

  # Include <iterator> for std::back_inserter with libc++ 23.
  ddTraceCppIteratorPatch = fetchpatch {
    url = "https://github.com/DataDog/dd-trace-cpp/commit/b225425c14aef023f1a6597366069381666a7378.patch";
    hash = "sha256-t5S56MKmVn+mUUPNaDh5vwNonnS+pY8PCyAmGeRSxX8=";
  };

  cargoBazel = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "cargo-bazel";
    version = "0.74.0";

    src = fetchurl {
      url = "https://github.com/bazelbuild/rules_rust/releases/download/${finalAttrs.version}/rules_rust-${finalAttrs.version}.tar.gz";
      hash = "sha256-2LzB4RHpgnDcAxcuIu96+cL5TzJpgBYYorg9IIkPjfU=";
    };

    unpackPhase = ''
      runHook preUnpack
      mkdir -p source
      tar -xzf "$src" -C source
      sourceRoot=source/crate_universe
      runHook postUnpack
    '';

    cargoHash = "sha256-H4u1Pm6zLYoa7ShvUA+Rk6QmfWEgRhfyflzECFQ4vTY=";
    cargoBuildFlags = [
      "--bin"
      "cargo-bazel"
    ];
    doCheck = false;
  });

  stdenv' =
    if stdenv.hostPlatform.isLinux then
      stdenvAdapters.useMoldLinker llvmPackages.libcxxStdenv
    else
      llvmPackages.libcxxStdenv;

  mkRepoCache =
    {
      name ? "bazel-repo-cache",
      depsFile,
    }:
    runCommand name
      {
        outputHashMode = "recursive";
        outputHashAlgo = null;
        outputHash = (lib.importJSON depsFile).hash;
        nativeBuildInputs = [
          cacert
          python3
        ];
        env.SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
      }
      ''
        ${python3.interpreter} ${./fetch-repo-cache.py} \
          --deps-file ${depsFile} \
          --out "$out"
      '';

  mkBazelRegistries =
    repoCache:
    let
      entries = (lib.importJSON ./deps.json).entries;
      mkRegLinks =
        entry:
        let
          fetched = "${repoCache}/repo_cache/content_addressable/sha256/${entry.sha256}/file";
          urlToLink =
            url:
            let
              bcrPrefix = "https://bcr.bazel.build/";
              envoyMatch = builtins.match "https://raw\\.githubusercontent\\.com/envoyproxy/bazel-registry/[^/]+/(.*)" url;
            in
            if lib.hasPrefix bcrPrefix url then
              [
                {
                  name = "bcr/${lib.removePrefix bcrPrefix url}";
                  path = fetched;
                }
              ]
            else if envoyMatch != null then
              [
                {
                  name = "envoy/${builtins.head envoyMatch}";
                  path = fetched;
                }
              ]
            else
              [ ];
        in
        lib.concatMap urlToLink entry.urls;
    in
    linkFarm "envoy-bazel-registries" (
      [
        {
          name = "bcr/bazel_registry.json";
          path = ./bcr-bazel_registry.json;
        }
      ]
      ++ lib.concatMap mkRegLinks entries
    );

  extraToolchains = [
    "//bazel/nix:local_sh_toolchain"
    "//bazel/nix:local_py_toolchain"
    "//bazel/nix:local_py_exec_tools_toolchain"
    "//bazel/nix:local_jdk_runtime_toolchain"
    "//bazel/nix:local_jdk_bootstrap_runtime_toolchain"
    "@local_config_cc_toolchains//:all"
    "@rules_foreign_cc//toolchains:preinstalled_cmake_toolchain"
    "@rules_foreign_cc//toolchains:preinstalled_ninja_toolchain"
    "//bazel/nix/rust:rust_nix_toolchain"
  ];

  commonCommandArgs = [
    "--repository_disable_download"
    "--repo_env=BAZEL_HTTP_RULES_URLS_AS_DEFAULT_CANONICAL_ID=0"
    "--curses=no"
    "-c"
    "opt"
    "--spawn_strategy=standalone"
    "--noincompatible_strict_action_env"
    "--action_env=CMAKE_POLICY_VERSION_MINIMUM=3.5"
    "--cxxopt=-std=c++20"
    "--host_cxxopt=-std=c++20"
    "--per_file_copt=.*@-Wno-error"
    "--@proxy-wasm-cpp-host//bazel:engine=${wasmRuntime}"
    "--@protobuf//bazel/toolchains:prefer_prebuilt_protoc=false"
    "--@rules_python//python/config_settings:bootstrap_impl=system_python"
    "--extra_toolchains=${lib.concatStringsSep "," extraToolchains}"
    "--java_runtime_version=local_jdk"
    "--tool_java_runtime_version=local_jdk"
    "--verbose_failures"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--action_env=BAZEL_LINKLIBS=-lc++:-lc++abi"
    "--action_env=BAZEL_LINKOPTS=-lm:-pthread"
    "--linkopt=-Wl,-z,noexecstack"
    "--linkopt=-Wl,--unresolved-symbols=ignore-in-object-files"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--repo_env=CC=${stdenv'.cc}/bin/clang"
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
    "--action_env=NIX_CFLAGS_COMPILE_${stdenv'.cc.suffixSalt}"
    "--host_action_env=NIX_CFLAGS_COMPILE_${stdenv'.cc.suffixSalt}"
    "--action_env=NIX_CXXSTDLIB_COMPILE_${stdenv'.cc.suffixSalt}"
    "--host_action_env=NIX_CXXSTDLIB_COMPILE_${stdenv'.cc.suffixSalt}"
    "--action_env=NIX_LDFLAGS"
    "--host_action_env=NIX_LDFLAGS"
    "--action_env=NIX_LDFLAGS_${stdenv'.cc.suffixSalt}"
    "--host_action_env=NIX_LDFLAGS_${stdenv'.cc.suffixSalt}"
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
    cmake
    git
    gnumake
    gnugrep
    gnused
    jdk21_headless
    jq
    ninja
    perl
    pkg-config
    python3Env
    which
    yq-go
    cargo
    clippy
    rustc
    rustfmt
  ];

  discoverDeps = writeShellScript "discover-deps-envoy" ''
    set -euo pipefail
    export PATH="${
      lib.makeBinPath (
        [
          bazel_8
          stdenv'.cc
        ]
        ++ nativeBuildInputs
      )
    }:$PATH"
    export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
    export JAVA_HOME="${jdk21_headless.home}"
    export BZLMOD_ALLOW_YANKED_VERSIONS=all
    export CC="${stdenv'.cc}/bin/cc"
    export CXX="${stdenv'.cc}/bin/c++"
    exec ${python3.interpreter} ${./discover-deps.py} \
      --bazel-target //source/exe:envoy-static \
      ${
        lib.escapeShellArgs (
          map (f: "--bazel-flag=${f}") (
            lib.filter (f: f != "--repository_disable_download") commonCommandArgs
          )
          ++ map (r: "--variant-flag=--@proxy-wasm-cpp-host//bazel:engine=${r}") [
            "wasmtime"
            "wamr"
            "v8"
            "disabled"
          ]
          ++ [
            "--variant-flag=--platforms=//bazel/nix:darwin_arm64 --extra_toolchains=//bazel/nix:darwin_arm64_cc_toolchain"
          ]
        )
      } \
      "$@"
  '';
in
stdenv'.mkDerivation (finalAttrs: {
  pname = "envoy";
  inherit version;

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "envoyproxy";
    repo = "envoy";
    tag = "v${version}";
    hash = "sha256-Ni+vX3rqo8s7000IPjzg2B7smtFm3SQF501tdRZAv4M=";
  };

  bazelRepoCache = mkRepoCache {
    name = "envoy-${version}-repo-cache";
    depsFile = ./deps.json;
  };

  inherit nativeBuildInputs;
  buildInputs =
    lib.optional stdenv.hostPlatform.isLinux linuxHeaders
    ++ lib.optional stdenv.hostPlatform.isDarwin libiconv;

  dontUseCmakeConfigure = true;
  dontUseNinjaInstall = true;

  requiredSystemFeatures = [ "big-parallel" ];

  env = {
    JAVA_HOME = jdk21_headless.home;
    BZLMOD_ALLOW_YANKED_VERSIONS = "all";
  };

  postPatch = ''
    rm -f ./.bazelversion
    echo "v${version}" > ./SOURCE_VERSION

    # Verify cargoBazel matches the rules_rust version pinned in MODULE.bazel.
    rulesRustVersion=$(sed -n 's/^bazel_dep(name = "rules_rust", version = "\([^"]*\)")/\1/p' MODULE.bazel)
    if [[ "$rulesRustVersion" != "${cargoBazel.version}" && "$rulesRustVersion" != "${cargoBazel.version}."* ]]; then
      echo "ERROR: MODULE.bazel uses rules_rust '$rulesRustVersion', but cargoBazel is '${cargoBazel.version}'; update cargoBazel in package.nix" >&2
      exit 1
    fi

    # Expose @local_jdk from rules_java so //bazel/nix can register Nix's JDK,
    # and drop unused prebuilt toolchain registrations (Go queries mutable go.dev/dl/?mode=json;
    # LLVM and Rust prebuilt tarballs are replaced by Nix's toolchains via --extra_toolchains).
    substituteInPlace MODULE.bazel \
      --replace-fail '"remotejdk25_linux",' '"local_jdk", "remotejdk25_linux",' \
      --replace-fail '"@go_toolchains//:all",' "" \
      --replace-fail 'register_toolchains("@llvm_toolchain//:all")' "" \
      --replace-fail 'register_toolchains("@rust_toolchains//:all")' ""

    # Use NONPREBUILT_TOOLCHAIN_CONFIGURATION (builds ijar/singlejar from source) and Nix's local_jdk.
    # Also use --build-id=sha1 instead of --build-id=0x<SOURCE_VERSION> since SOURCE_VERSION is a tag (v${version}), not hex,
    # and build wee8 (V8) from source rather than fetching envoy_toolshed prebuilt binaries.
    substituteInPlace bazel/BUILD \
      --replace-fail 'load("@rules_java//toolchains:default_java_toolchain.bzl", "default_java_toolchain")' 'load("@rules_java//toolchains:default_java_toolchain.bzl", "NONPREBUILT_TOOLCHAIN_CONFIGURATION", "default_java_toolchain")' \
      --replace-fail 'java_runtime = "@rules_java//toolchains:remotejdk_25",' 'configuration = NONPREBUILT_TOOLCHAIN_CONFIGURATION, java_runtime = "@local_jdk//:jdk",' \
      --replace-fail 'javabuilder_jvm_opts = ["--sun-misc-unsafe-memory-access=allow"],' "" \
      --replace-fail 'echo --build-id=0x$$(' 'echo --build-id=sha1 > $@ && exit 0; echo $$(' \
      --replace-fail '"//conditions:default": "@envoy_toolshed//v8:wee8",' '"//conditions:default": "@proxy-wasm-cpp-host//bazel:wee8_no_pointer_compression",'

    cat ${./module-overrides.bazel} >> MODULE.bazel

    mkdir -p bazel/nix
    substitute ${./bazel-nix.BUILD.bazel} bazel/nix/BUILD.bazel \
      --subst-var-by bash "${stdenv'.shell}" \
      --subst-var-by cc_compiler "${bazelCcCompiler}" \
      --subst-var-by python3 "${python3Env.interpreter}"
    substitute ${./pgv.patch} bazel/nix/pgv.patch \
      --subst-var-by protoc_gen_validate "${lib.getExe' protoc-gen-validate "protoc-gen-validate"}"
    substitute ${./rules_cc_shebang.patch} bazel/nix/rules_cc_shebang.patch \
      --subst-var-by bash "${stdenv'.shell}"
    substitute ${./rules_java_shebang.patch} bazel/nix/rules_java_shebang.patch \
      --subst-var-by bash "${stdenv'.shell}"
    cp ${./cel_cpp_antlr.patch} bazel/nix/cel_cpp_antlr.patch
    cp ${ddTraceCppIteratorPatch} bazel/nix/dd_trace_cpp_iterator.patch
    cp ${./rules_buf_no_download.patch} bazel/nix/rules_buf_no_download.patch
    substitute ${./rules_rust_skip_repin.patch} bazel/nix/rules_rust_skip_repin.patch \
      --subst-var-by cargo "${cargo}/bin/cargo" \
      --subst-var-by cargo_bazel "${cargoBazel}/bin/cargo-bazel" \
      --subst-var-by rustc "${rustc}/bin/rustc"
    cp ${./v8_no_pip.patch} bazel/nix/v8_no_pip.patch
    cp ${./wasmtime_conf.patch} bazel/nix/wasmtime_conf.patch

    substituteInPlace source/extensions/dynamic_modules/dynamic_modules.bzl \
      --replace-fail '"$(location @llvm_toolchain_llvm//:objcopy) "' '"objcopy "' \
      --replace-fail 'tools = ["@llvm_toolchain_llvm//:objcopy"],' 'tools = [],'

    # Use Nix's libclang and glibc headers for bindgen instead of downloaded sysroot/LLVM tarballs.
    substituteInPlace source/extensions/dynamic_modules/sdk/rust/BUILD \
      --replace-fail 'load("//bazel:toolchains.bzl", "LLVM_MAJOR")' "" \
      --replace-fail '"LIBCLANG_PATH": "$(location @llvm_toolchain_llvm//:lib/libclang.so)",' '"LIBCLANG_PATH": "${llvmPackages.libclang.lib}/lib",' \
      --replace-fail '"ENVOY_LLVM_ANCHOR": "$(location @llvm_toolchain_llvm//:lib/libclang.so)",' "\"BINDGEN_EXTRA_CLANG_ARGS\": \"-isystem ${llvmPackages.libclang.lib}/lib/clang/${lib.versions.major llvmPackages.libclang.version}/include${lib.optionalString stdenv.hostPlatform.isLinux " -isystem ${stdenv.cc.libc_dev}/include"}${lib.optionalString stdenv.hostPlatform.isDarwin " -isysroot $SDKROOT"}\"," \
      --replace-fail '"ENVOY_LLVM_MAJOR": LLVM_MAJOR,' "" \
      --replace-fail '"ENVOY_SYSROOT_AMD64_ANCHOR": "$(location @sysroot_linux_amd64//:usr/include/stdio.h)",' "" \
      --replace-fail '"ENVOY_SYSROOT_ARM64_ANCHOR": "$(location @sysroot_linux_arm64//:usr/include/stdio.h)",' "" \
      --replace-fail '"@llvm_toolchain_llvm//:include",' "" \
      --replace-fail '"@llvm_toolchain_llvm//:lib/libclang.so",' "" \
      --replace-fail '"@llvm_toolchain_llvm//:lib_legacy",' "" \
      --replace-fail '"@sysroot_linux_amd64//:usr/include/stdio.h",' "" \
      --replace-fail '"@sysroot_linux_arm64//:usr/include/stdio.h",' "" \
      --replace-fail '"@platforms//cpu:x86_64": ["@sysroot_linux_amd64//:headers"],' "" \
      --replace-fail '"@platforms//cpu:aarch64": ["@sysroot_linux_arm64//:headers"],' ""

    mkdir -p bazel/nix/rust/bin bazel/nix/rust/rust_lib
    substitute ${./bazel-nix-rust.BUILD.bazel} bazel/nix/rust/BUILD.bazel \
      --subst-var-by dylib_ext "${stdenv'.hostPlatform.extensions.sharedLibrary}" \
      --subst-var-by rust_triple "${rustTriple}"
    ln -s "${rustc}/bin/rustc" bazel/nix/rust/bin/rustc
    ln -s "${rustc}/bin/rustdoc" bazel/nix/rust/bin/rustdoc
    ln -s "${cargo}/bin/cargo" bazel/nix/rust/bin/cargo
    ln -s "${clippy}/bin/clippy-driver" bazel/nix/rust/bin/clippy-driver
    cp -rs "$(${rustc}/bin/rustc --print sysroot)/lib/rustlib/${rustTriple}/lib/." bazel/nix/rust/rust_lib/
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
      export NIX_CFLAGS_COMPILE_${stdenv'.cc.suffixSalt}="''${NIX_CFLAGS_COMPILE:-}"
      export NIX_CXXSTDLIB_COMPILE_${stdenv'.cc.suffixSalt}="''${NIX_CXXSTDLIB_COMPILE:-}"
      export NIX_LDFLAGS_${stdenv'.cc.suffixSalt}="''${NIX_LDFLAGS:-}"
    ''}
    echo repo_cache >> .bazelignore

    ${lib.optionalString (finalAttrs.bazelRepoCache != null) ''
      sed -i.bak "s|https://bcr.bazel.build/|file://${mkBazelRegistries finalAttrs.bazelRepoCache}/bcr|g" .bazelrc
      sed -i.bak "s|https://raw.githubusercontent.com/envoyproxy/bazel-registry/[^ ]*|file://${mkBazelRegistries finalAttrs.bazelRepoCache}/envoy|g" .bazelrc
      rm -f .bazelrc.bak
    ''}

    {
      echo "common --lockfile_mode=off"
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
      ${lib.optionalString stdenv.hostPlatform.isDarwin ''
        echo "build --linkopt=-isysroot"
        echo "build --linkopt=$SDKROOT"
        echo "build --linkopt=-L${lib.getLib libiconv}/lib"
        echo "build --host_linkopt=-isysroot"
        echo "build --host_linkopt=$SDKROOT"
        echo "build --host_linkopt=-L${lib.getLib libiconv}/lib"
      ''}
    } >> user.bazelrc

    ${bazel_8}/bin/bazel \
      --server_javabase=${jdk21_headless.home} \
      --batch \
      build \
      --repository_cache=repo_cache \
      ${lib.escapeShellArgs commonCommandArgs} \
      //source/exe:envoy-static

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 bazel-bin/source/exe/envoy-static "$out/bin/envoy"
    runHook postInstall
  '';

  passthru = {
    inherit cargoBazel mkRepoCache discoverDeps;
    discoverDepsScript = ./discover-deps.py;
    updateScript = writeShellScript "update-envoy" ''
      set -euo pipefail
      ${
        lib.escapeShellArgs (nix-update-script {
          attrPath = "envoy";
          extraArgs = [ "--use-github-releases" ];
        })
      } "$@"
      exec ${envoy.discoverDeps} --attr envoy --pkg-dir pkgs/by-name/en/envoy
    '';
    tests = {
      envoy = nixosTests.envoy;
    };
  };

  meta = {
    homepage = "https://envoyproxy.io";
    changelog = "https://github.com/envoyproxy/envoy/releases/tag/v${version}";
    description = "Cloud-native edge and service proxy";
    mainProgram = "envoy";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ lukegb ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
