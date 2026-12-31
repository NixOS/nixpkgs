{
  buildPackages,
  clangStdenv,
  fetchFromGitHub,
  gccStdenv,
  hello,
  installShellFiles,
  lib,
  mold,
  mold-unwrapped,
  nix-update-script,
  pkg-config,
  runCommand,
  runCommandCC,
  rustPlatform,
  stdenv,
  zstd,
  useMoldLinker,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mold-unwrapped";
  version = "3.1.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rui314";
    repo = "mold";
    tag = "v${finalAttrs.version}";
    hash = "sha256-t4XqrvX90e0/Axj/LZPpNIEVUl8sBUHk1HnZkzUMOSQ=";
  };

  cargoHash = "sha256-YtWYaBy1HgkSVxwc/OTlhZI4WKwp9oA9BnemXka8C2Y=";

  strictDeps = true;

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [ zstd ];

  # Upstream integration tests are way to finicky to keep around. Our internal
  # linking tests should suffice.
  doCheck = false;

  postInstall = ''
    ln -s $out/bin/{,ld.}mold
    ln -s $out/bin/{,ld64.}mold

    installManPage docs/mold.1
    ln -s $out/share/man/man1/{,ld.}mold.1.gz
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests =
      let
        inherit (stdenv.hostPlatform) isDarwin isLinux;
        emulator = stdenv.hostPlatform.emulator buildPackages;
        helloTest =
          name: helloMold:
          let
            exe = lib.getExe helloMold;
            # mold records its name in .comment (ELF) or its tool ID in LC_BUILD_VERSION (Mach-O).
            command =
              if isDarwin then
                "$OBJDUMP --macho --non-verbose --private-headers ${exe}"
              else
                "$READELF -p .comment ${exe}";
            marker = if isDarwin then "tool 54321" else "mold";
          in
          runCommandCC "mold-${name}-test" { passthru = { inherit helloMold; }; } ''
            echo "Testing running the 'hello' binary which should be linked with 'mold'" >&2
            ${emulator} ${exe}

            echo "Checking for '${marker}' in the output of '${command}'" >&2
            if output=$(${command} 2>&1); then
              if grep -Fw -- "${marker}" - <<< "$output"; then
                touch $out
              else
                echo "No mention of '${marker}' detected" >&2
                echo "The command was:" >&2
                echo "${command}" >&2
                echo "The output was:" >&2
                echo "$output" >&2
                exit 1
              fi
            else
              echo -n "${command}" >&2
              echo " returned a non-zero exit code." >&2
              echo "$output" >&2
              exit 1
            fi
          '';
      in
      {
        adapter-gcc = helloTest "adapter-gcc" (
          hello.override (old: {
            stdenv = useMoldLinker gccStdenv;
          })
        );
        adapter-llvm = helloTest "adapter-llvm" (
          hello.override (old: {
            stdenv = useMoldLinker clangStdenv;
          })
        );
        wrapped = helloTest "wrapped" (
          hello.overrideAttrs (previousAttrs: {
            nativeBuildInputs = (previousAttrs.nativeBuildInputs or [ ]) ++ [ mold ];
            env.NIX_CFLAGS_LINK = toString (previousAttrs.NIX_CFLAGS_LINK or "") + " -fuse-ld=mold";
          })
        );
      }
      # `mold -run` is not supported on Darwin.
      // lib.optionalAttrs isLinux {
        run = runCommand "mold-run-test" { } ''
          ${emulator} ${lib.getExe mold-unwrapped} -run true
          touch $out
        '';
      };
  };

  meta = {
    description = "High-performance linker for ELF, Mach-O, and PE/COFF";
    longDescription = ''
      mold is a high-performance drop-in replacement for existing Unix linkers,
      designed to speed up builds.
    '';
    homepage = "https://github.com/rui314/mold";
    changelog = "https://github.com/rui314/mold/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "mold";
    maintainers = with lib.maintainers; [
      azahi
      anish
    ];
  };
})
