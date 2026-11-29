{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  runtimeShell,
  coreutils,
  gnugrep,
  jq,
  pipewire,
  pulseaudio,
  wireplumber,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "arctis-chatmix";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "erencanucarr";
    repo = "arctis-chatmix.nix";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ReCG/N4dKvPL9N9HDcYIhS9O3NpRCNxQnt3uZ8kpjVs=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    {
      echo "#!${runtimeShell}"
      echo "set -o errexit -o nounset -o pipefail"
      cat arctis-chatmix.sh
    } > $out/bin/arctis-chatmix
    chmod +x $out/bin/arctis-chatmix
    wrapProgram $out/bin/arctis-chatmix \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          gnugrep
          jq
          pipewire
          pulseaudio
          wireplumber
        ]
      }

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Turns the ChatMix wheel of the SteelSeries Arctis 7+ family into a game/chat mixer on PipeWire";
    homepage = "https://github.com/erencanucarr/arctis-chatmix.nix";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ erencanucarr ];
    platforms = lib.platforms.linux;
    mainProgram = "arctis-chatmix";
  };
})
