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
  version = "0.6.9";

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
          x86_64-linux = "sha256-RsBvEo3Ilnuyf5vAasntpEt2eBW9rhq2IhKoNsbH3yE=";
          aarch64-linux = "sha256-RbYMHBzPYcKp+8mAeX11lrtzACb3COhlDJLUzXBCBlE=";
          aarch64-darwin = "sha256-7JAculhiSDeJERj/T8ghLMA2wpUzHifUm07nf/NCYsI=";
        };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Terminal coding agent built on Lumo, Proton's AI assistant";
    homepage = "https://proton.me/lumo/code";
    # Declared GPL-3.0-or-later, but the source of some bundled Proton crates
    # isn't published, so the binary can't be redistributed with its full source.
    # https://github.com/ProtonLumo/lumo-code#building-from-source
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      PerchunPak
      WitteShadovv
    ];
    mainProgram = "lumo";
    platforms = builtins.attrNames targets;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
