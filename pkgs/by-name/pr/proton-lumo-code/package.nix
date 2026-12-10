{
  lib,
  stdenvNoCC,
  fetchurl,
  makeBinaryWrapper,
  versionCheckHook,
}:

let
  # The Rust target of each release archive
  targets = {
    x86_64-linux = "x86_64-unknown-linux-musl";
    aarch64-linux = "aarch64-unknown-linux-musl";
    aarch64-darwin = "aarch64-apple-darwin";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "proton-lumo-code";
  version = "0.6.4";

  # Upstream's release builds: the source needs crates from Proton's internal
  # registry, so it can't be built outside Proton yet. The Linux builds are static.
  src =
    finalAttrs.passthru.sources.${stdenvNoCC.hostPlatform.system}
      or (throw "proton-lumo-code: unsupported system ${stdenvNoCC.hostPlatform.system}");

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeBinaryWrapper ];

  dontUnpack = true;
  # Already stripped, and signed by Proton on Darwin
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    tar -xzf $src -C $out/bin lumo
    # Updates are delivered through Nix: no check for a new release as a session starts
    wrapProgram $out/bin/lumo --set LUMO_NO_UPDATE_CHECK 1

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    sources =
      lib.mapAttrs
        (
          system: hash:
          fetchurl {
            url = "https://lumo.protondownload.com/code/${finalAttrs.version}/lumo-${targets.${system}}.tar.gz";
            inherit hash;
          }
        )
        {
          x86_64-linux = "sha256-8qfMbAgKuP/4D8Bj1Qk610TndPJxQ+31Q/gJw9YZYIc=";
          aarch64-linux = "sha256-xyPqMowJkulLrppu5PBOxWId9ml0xuLm4+DIBozaIOs=";
          aarch64-darwin = "sha256-y3Lu/mGsBNykqjiAG1Ea2pClMh7cDZ2Qy/tiprrbl6g=";
        };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Terminal coding agent built on Lumo, Proton's AI assistant";
    homepage = "https://proton.me/lumo/code";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ WitteShadovv ];
    mainProgram = "lumo";
    platforms = builtins.attrNames targets;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
