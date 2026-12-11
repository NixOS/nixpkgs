{
  stdenvNoCC,
  lib,
  fetchurl,
  autoPatchelfHook,
  gzip,
  makeWrapper,
  ripgrep,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  cctools,
  darwin,
  rcodesign,
}:

let
  platforms = {
    # Upstream also publishes linux-x64, which is optimized for AVX2. Use the
    # baseline build for nixpkgs so the x86_64-linux package works on all
    # supported x86_64 CPUs instead of depending on the build user's CPU flags.
    x86_64-linux = "linux-x64-baseline";
    aarch64-linux = "linux-arm64";
    aarch64-darwin = "darwin-arm64";
  };

in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "amp-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.0.1796068833-g61a0bf";
=======
<<<<<<< HEAD
  version = "0.0.1796068833-g61a0bf";
=======
  version = "0.0.1796976049-g67bbf6";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.0.1796976049-g67bbf6";
=======
  version = "0.0.1796068833-g61a0bf";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = finalAttrs.passthru.sources.${stdenvNoCC.hostPlatform.system};

  nativeBuildInputs = [
    gzip
    makeWrapper
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isLinux [ autoPatchelfHook ];
  strictDeps = true;

  dontUnpack = true;
  dontStrip = true;
  dontFixup = !stdenvNoCC.hostPlatform.isLinux;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/libexec/amp-cli
    gunzip -c $src > $out/libexec/amp-cli/amp
    chmod +x $out/libexec/amp-cli/amp

    makeWrapper $out/libexec/amp-cli/amp $out/bin/amp \
      --set AMP_SKIP_UPDATE_CHECK 1 \
      --prefix PATH : ${lib.makeBinPath [ ripgrep ]}

    runHook postInstall
  '';

  postInstall = lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
    '${lib.getExe' cctools "${cctools.targetPrefix}install_name_tool"}' $out/libexec/amp-cli/amp \
      -change /usr/lib/libicucore.A.dylib '${lib.getLib darwin.ICU}/lib/libicucore.A.dylib'
    '${lib.getExe rcodesign}' sign --code-signature-flags linker-signed $out/libexec/amp-cli/amp
  '';

  doInstallCheck = stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform;
  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];
  versionCheckProgram = "${placeholder "out"}/bin/amp";
  versionCheckProgramArg = "--version";
  versionCheckKeepEnvironment = [ "HOME" ];

  passthru = {
    sources = lib.mapAttrs (
      system': platform:
      fetchurl {
        url = "https://static.ampcode.com/cli/${finalAttrs.version}/amp-${platform}.gz";
        hash =
          {
<<<<<<< HEAD
<<<<<<< HEAD
            x86_64-linux = "sha256-qJ6tkcJRrTp6fRpGOHiANsBim3A/LS2krUW4bMliP/A=";
            aarch64-linux = "sha256-58yWRiahGZpaQTDfTPwhOwk3y+8H1k3EhIHVhFbAJ2c=";
            aarch64-darwin = "sha256-9sykbIEeg3BvIs7UPIfTuux6x1QTehecOXy7Psr21MY=";
=======
<<<<<<< HEAD
            x86_64-linux = "sha256-qJ6tkcJRrTp6fRpGOHiANsBim3A/LS2krUW4bMliP/A=";
            aarch64-linux = "sha256-58yWRiahGZpaQTDfTPwhOwk3y+8H1k3EhIHVhFbAJ2c=";
            aarch64-darwin = "sha256-9sykbIEeg3BvIs7UPIfTuux6x1QTehecOXy7Psr21MY=";
=======
            x86_64-linux = "sha256-pm1grACU+gP0ggVSDg3k/psm+CescvUfJYMP43OIJ/4=";
            aarch64-linux = "sha256-gYy0xBCQYbkNG1aiaSbngvea05H8VWppsto/bnjyxc0=";
            aarch64-darwin = "sha256-WlZRfda412p+pWolLEH18Wn7M0rvDcbiLubEMvlBXLc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
            x86_64-linux = "sha256-pm1grACU+gP0ggVSDg3k/psm+CescvUfJYMP43OIJ/4=";
            aarch64-linux = "sha256-gYy0xBCQYbkNG1aiaSbngvea05H8VWppsto/bnjyxc0=";
            aarch64-darwin = "sha256-WlZRfda412p+pWolLEH18Wn7M0rvDcbiLubEMvlBXLc=";
=======
            x86_64-linux = "sha256-qJ6tkcJRrTp6fRpGOHiANsBim3A/LS2krUW4bMliP/A=";
            aarch64-linux = "sha256-58yWRiahGZpaQTDfTPwhOwk3y+8H1k3EhIHVhFbAJ2c=";
            aarch64-darwin = "sha256-9sykbIEeg3BvIs7UPIfTuux6x1QTehecOXy7Psr21MY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
          }
          .${system'};
      }
    ) platforms;
    updateScript = ./update.sh;
  };

  meta = {
    description = "CLI for Amp, an agentic coding agent in research preview from Sourcegraph";
    homepage = "https://ampcode.com/";
    downloadPage = "https://ampcode.com/install";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      keegancsmith
      burmudar
    ];
    mainProgram = "amp";
    platforms = builtins.attrNames platforms;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
