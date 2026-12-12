{
  lib,
  stdenv,
  nixosTests,
  buildBazelPackage,
  bazel_9,
  fetchFromGitHub,
  glibc,
  go,
  iproute2,
  iptables,
  jdk,
  llvmPackages,
  makeWrapper,
  procps,
  protobuf_35,
  runCommand,
  runtimeShell,
  uutils-coreutils,
}:

let
  # Module resolution reads MODULE.bazel files from the registry, so pin a
  # snapshot of the Bazel Central Registry that contains every module version
  # in gVisor's MODULE.bazel.lock.
  registry = fetchFromGitHub {
    owner = "bazelbuild";
    repo = "bazel-central-registry";
    rev = "d377fdfeac9e67577e8562324da34548ea27bc33";
    hash = "sha256-mgl3nJsWenaPLF1+RL64IIspfgjPihP/KynOwXMBnVg=";
  };

  # A Bazel repository holding the build tools from nixpkgs. Upstream's
  # module graph otherwise downloads a prebuilt Go SDK, protoc, coreutils and
  # clang.
  bazelTools = runCommand "gvisor-bazel-tools" { } ''
    mkdir -p $out/bin $out/clang-resource-dir
    cp ${./nixpkgs-tools.BUILD.bazel} $out/BUILD.bazel
    touch $out/REPO.bazel

    ln -s ${go}/share/go $out/go
    ln -s ${lib.getExe' protobuf_35 "protoc"} $out/bin/protoc
    ln -s ${lib.getExe' uutils-coreutils "uutils-coreutils"} $out/bin/coreutils
    ln -s ${lib.getExe' llvmPackages.clang-unwrapped "clang"} $out/bin/clang
    cat > $out/bin/spawn-binary-unavailable <<EOF
    #!${runtimeShell}
    echo "Error: bazel_lib's spawn_binary is not available in this build" >&2
    exit 1
    EOF
    chmod +x $out/bin/spawn-binary-unavailable
    # BPF programs only need the compiler's builtin headers. Copy them so
    # that Bazel globs regular files.
    cp -r ${lib.getLib llvmPackages.clang-unwrapped}/lib/clang/${lib.versions.major llvmPackages.clang-unwrapped.version}/include \
      $out/clang-resource-dir/include
  '';
in
buildBazelPackage rec {
  pname = "gvisor";
  version = "20261130.0";

  src = fetchFromGitHub {
    owner = "gvisor";
    repo = "gvisor";
    tag = "release-${version}";
    hash = "sha256-1UqSlFFFLEz+yzoOdbKytu6eYPsgwTUZ0/8YesR2+ng=";
  };

  patches = [
    # Register the tools in bazelTools instead of downloaded binaries, and
    # drop the toolchains hard-coded to Debian's /usr/bin cross-compilers so
    # that Bazel autodetects the stdenv C compiler. The autodetected toolchain
    # links C++ runtime libraries by default, which the vDSO opts out of.
    ./use-nixpkgs-toolchains.patch
  ];

  postPatch = ''
    substituteInPlace MODULE.bazel \
      --replace-fail '@nixpkgsBazelTools@' '${bazelTools}'

    substituteInPlace runsc/container/container.go \
      --replace-fail '"/sbin/ldconfig"' '"${glibc}/bin/ldconfig"'

    # runsc and every sidecar embed this version, and refuse to run each
    # other when a release version does not match. The upstream script
    # derives it from `git describe`.
    cat > tools/workspace_status.sh <<EOF
    #!${runtimeShell}
    echo STABLE_VERSION release-${version}
    EOF
  '';

  bazel = bazel_9;

  bazelFlags = [
    "--registry"
    "file://${registry}"
    # Disable the module mirror set in .bazelrc; modules come from the
    # registry above.
    "--module_mirrors="
  ];

  bazelBuildFlags = [
    "-c opt"
    # Link Go binaries with `-s -w`; optimized builds otherwise keep the
    # symbol table, which stdenv's `strip -S` does not remove.
    "--strip=always"
  ];

  bazelTargets = [ "//:release" ];

  env = {
    USE_BAZEL_VERSION = bazel_9.version;
    # The vDSO embedded in gvisor_sentry is a shared object linked by Bazel;
    # the self-rpath would put $out into it.
    NIX_NO_SELF_RPATH = "1";
  };

  nativeBuildInputs = [
    jdk
    makeWrapper
  ];

  strictDeps = true;

  # The archive is the same on every system, so that one hash can be computed
  # on any machine.
  fetchAttrs = {
    # The build above fetches only the kernel headers for the machine's
    # architecture; fetch those for every supported architecture.
    postBuild = ''
      fetchedHeaders=($bazelOut/external/llvm++kernel_headers+linux_kernel_headers_*)
      if (( ''${#fetchedHeaders[@]} != 1 )) || [[ ! -d "''${fetchedHeaders[0]}" ]]; then
        echo "expected one kernel headers repository, found: ''${fetchedHeaders[*]}" >&2
        exit 1
      fi
      # The repository name is linux_kernel_headers_<arch>.<version>.
      kernelVersion=''${fetchedHeaders[0]##*/}
      kernelVersion=''${kernelVersion#*.}
      for arch in x86 arm64; do
        USER=homeless-shelter bazel \
          --batch \
          --output_base="$bazelOut" \
          --output_user_root="$bazelUserRoot" \
          fetch \
          --curses=no \
          "''${bazelFlagsArray[@]}" \
          --repo="@@llvm++kernel_headers+linux_kernel_headers_$arch.$kernelVersion"
      done
    '';

    preInstall = ''
      # These contain absolute build paths and are regenerated offline.
      rm -rf $bazelOut/external/gazelle++non_module_deps+bazel_gazelle_go_repository_cache
      rm -rf $bazelOut/external/gazelle++non_module_deps+bazel_gazelle_go_repository_tools
      # These refer to bazelTools and are recreated in the build.
      rm -rf $bazelOut/external/+local_repository+nixpkgs_tools
      rm -rf $bazelOut/external/rules_go++go_sdk+main___wrap_0
      # Generated from the machine's architecture and regenerated offline.
      rm -rf $bazelOut/external/{rules_go++go_sdk+go_toolchains,@rules_go++go_sdk+go_toolchains.marker}
    '';

    hash = "sha256-QyDjZJhjsgs2LrLDi72ecLikrmwESllpdj9xdlB2PYE=";
  };

  buildAttrs = {
    # Scripts in the vendored repositories, such as rules_go's
    # binary_wrapper.sh, start with `#!/usr/bin/env bash`.
    preBuild = ''
      patchShebangs --build "$bazelUserRoot/vendor_dir"
    '';

    # bazel-bin/release holds the installed layout: runsc and the shim at the
    # top level, and the sidecar binaries (gvisor_sentry and others) in
    # gvisor-bin/. runsc looks for gvisor-bin/ next to its own executable.
    installPhase = ''
      runHook preInstall

      install -Dm755 -t $out/bin \
        bazel-bin/release/runsc \
        bazel-bin/release/containerd-shim-runsc-v1
      install -Dm755 -t $out/bin/gvisor-bin bazel-bin/release/gvisor-bin/*

      runHook postInstall
    '';

    # wrapProgram keeps the real binary in $out/bin, so gvisor-bin/ is still
    # next to the executable that runsc resolves through /proc/self/exe.
    postInstall = ''
      # Needed for the 'runsc do' subcommand
      wrapProgram $out/bin/runsc \
        --prefix PATH : ${
          lib.makeBinPath [
            iproute2
            iptables
            procps
          ]
        }
    '';
  };

  passthru = {
    inherit bazelTools registry;
    tests = { inherit (nixosTests) gvisor; };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Application Kernel for Containers";
    homepage = "https://github.com/gvisor/gvisor";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ gpl ];
    mainProgram = "runsc";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
