{
  lib,
  stdenvNoCC,
  buildPackages,
  fetchurl,
  unzip,
  installShellFiles,
  patchelf,
  libc,
  linux-pam,
  callPackage,
  writeShellApplication,
  curl,
  gitMinimal,
  gnutar,
  gzip,
  jq,
  nix,
}:

let
  inherit (stdenvNoCC) buildPlatform hostPlatform;
  inherit (hostPlatform) isLinux isWindows;
  canExecute = buildPlatform.canExecute hostPlatform;
  isZip = hostPlatform.isDarwin || isWindows;
  inherit (hostPlatform.go) GOOS GOARCH;
  archiveSuffix =
    if isZip then ".zip" else "${lib.optionalString hostPlatform.isMusl "-musl"}.tar.gz";

  filename = "rex-${GOOS}-${GOARCH}${archiveSuffix}";
  downloadBase = "https://blob.superlogical.com/download/rex/stable";
  terminfoBase = "https://pkgs.superlogical.com/rex/nix/stable";
  release = lib.importJSON ./release.json;
  executable = "rex${hostPlatform.extensions.executable}";
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rex-server";
  inherit (release) version;

  outputs = [
    "out"
  ]
  ++ lib.optionals (!isWindows) [
    "terminfo"
    "sshConfig"
  ];

  src = fetchurl {
    url = "${downloadBase}/${release.commit}/${filename}";
    hash = "sha256:${release.hashes.${filename}}";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs =
    lib.optional isZip unzip
    ++ lib.optional isLinux patchelf
    ++ lib.optional canExecute installShellFiles;
  # Keep stdenv's generated attributes out of the flat archive's source root
  sourceRoot = ".";
  preUnpack = ''
    mkdir source
    cd source
  '';

  dontConfigure = true;
  dontBuild = true;
  # Windows binaries use only system DLLs, so do not scan or change them
  dontFixup = isWindows;
  # Stripping would invalidate the vendor signature on macOS
  dontStrip = true;
  # Shrinking the Linux RUNPATH would drop PAM, which Rex opens via dlopen
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 ${executable} "$out/bin/${executable}"
    ${
      if isWindows then
        ''
          install -Dm755 OpenConsole.exe "$out/bin/OpenConsole.exe"
          install -Dm644 LICENSE-OpenConsole.txt "$out/share/licenses/rex-server/LICENSE-OpenConsole.txt"
        ''
      else
        ''
          ln -s rex "$out/bin/rex-open"
          mkdir -p "$out/share"
          ln -s "$terminfo/share/terminfo" "$out/share/terminfo"
        ''
    }

    runHook postInstall
  '';

  postInstall =
    lib.optionalString isLinux ''
      bin="$out/bin/rex"
      libcLib="${lib.getLib libc}/lib"
      interpreter=$(patchelf --print-interpreter "$bin")
      # Set RUNPATH first to avoid corrupting the executable (NixOS/patchelf#674)
      patchelf --set-rpath "${
        lib.makeLibraryPath [
          libc
          linux-pam
        ]
      }" "$bin"
      patchelf --set-interpreter "$libcLib/''${interpreter##*/}" "$bin"
    ''
    + lib.optionalString canExecute ''
      for shell in bash fish nu zsh; do
        "$out/bin/${executable}" completion "$shell" > "rex.$shell"
      done
      "$out/bin/${executable}" completion powershell > rex.ps1
      installShellCompletion rex.{bash,fish,nu,ps1,zsh}
    '';

  postFixup = lib.optionalString (!isWindows) (
    import ./terminfo.nix {
      inherit lib canExecute;
      inherit (hostPlatform) isDarwin;
      tic = lib.getExe' buildPackages.ncurses "tic";
      bundle = fetchurl {
        url = "${terminfoBase}/${release.version}.tar.gz";
        hash = release.terminfo;
      };
    }
  );

  passthru = {
    tests = callPackage ./tests.nix { rex-server = finalAttrs.finalPackage; };
    updateScript = lib.getExe (writeShellApplication {
      name = "rex-server-update";
      runtimeInputs = [
        curl
        gitMinimal
        gnutar
        gzip
        jq
        nix
      ];
      text = ''
        file="$(git rev-parse --show-toplevel)/pkgs/by-name/re/rex-server/release.json"
        names=$(jq -e '.hashes | keys' "$file")
        release=$(curl -fsSL --proto '=https' https://blob.superlogical.com/api/releases/rex/stable |
          jq -e --arg base '${downloadBase}' --argjson names "$names" '
            . as $release
            | if .schemaVersion == 1 and .product == "rex" and .channel == "stable" and
                 (.version | test("^[0-9]+\\.[0-9]+\\.[0-9]+$")) and
                 (.commit | test("^[0-9a-f]{40}$")) then
                {version, commit, hashes: (
                  $names | map(. as $filename | {
                    key: $filename,
                    value: (
                      [$release.artifacts[] | select(.filename == $filename and
                        .downloadUrl == "\($base)/\($release.commit)/\($filename)") |
                        .sha256 | select(test("^[0-9a-f]{64}$"))]
                      | if length == 1 then .[0] else error("Invalid release artifact: \($filename)") end
                    )
                  }) | from_entries
                )}
              else error("Invalid stable Rex release") end
          ')
        version=$(jq -r '.version' <<< "$release")
        bundle=$(nix --extra-experimental-features nix-command store prefetch-file --json "${terminfoBase}/$version.tar.gz")
        manifest=$(tar -xOzf "$(jq -er .storePath <<< "$bundle")" rex/sources.json |
          jq -e --argjson release "$release" --argjson bundle "$bundle" '
            if .version == $release.version and .commit == $release.commit then
              $release | {version, commit, terminfo: $bundle.hash, hashes}
            else error("Rex Nix bundle does not match the server release") end
          ')
        printf '%s\n' "$manifest" > "$file"
      '';
    });
  };

  meta = {
    description = "Standalone terminal multiplexer server and command-line client";
    homepage = "https://www.superlogical.com/rex";
    changelog = "${finalAttrs.meta.homepage}/changelog#server-${finalAttrs.version}";
    license = with lib.licenses; [ unfree ] ++ lib.optional isWindows mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ _4evy ];
    platforms = [
      "aarch64-darwin"
      "aarch64-freebsd"
      "aarch64-linux"
      "aarch64-windows"
      "x86_64-freebsd"
      "x86_64-linux"
      "x86_64-windows"
    ];
    badPlatforms = [
      lib.systems.inspect.platformPatterns.isStatic
      {
        parsed = { };
        isLinux = true;
        isGnu = false;
        isMusl = false;
      }
    ];
    mainProgram = executable;
  };
})
