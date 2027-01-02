{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  bash,
  coreutils,
  curl,
  gawk,
  gnugrep,
  gnused,
  gnutar,
  gzip,
  ncurses,
  pciutils,
  protontricks,
  util-linux,
  zenity,
  versionCheckHook,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "polyversal-coz-linux-patcher";
  version = "2.3.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "CommitteeOfZero";
    repo = "polyversal-coz-linux-patcher";
    tag = finalAttrs.version;
    hash = "sha256-9lYfnwQUDJarTI6NPZA7sI7IuM1dQQ0xSeNSqCkHj00=";
  };

  # Same changes as upstream's PKGBUILD: keep logs and downloads out of the
  # script's own directory, and skip the update check, which is only done when
  # the channel is "release"
  postPatch = ''
    substituteInPlace polyversal \
      --replace-fail 'DATADIR=$(dirname "$0")' 'DATADIR=''${XDG_DATA_HOME:-$HOME/.local/share}/polyversal-patcher' \
      --replace-fail 'readonly VERSION=dev' 'readonly VERSION=${finalAttrs.version}' \
      --replace-fail 'readonly CHANNEL=git' 'readonly CHANNEL=nixpkgs'
  '';

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [ bash ];

  installPhase = ''
    runHook preInstall

    # The script shows its own file name in messages, so don't use wrapProgram.
    # Prefer the user's protontricks, since programs.steam.protontricks
    # configures it to find the Proton builds in extraCompatPackages
    install -Dm755 polyversal $out/libexec/polyversal
    makeWrapper $out/libexec/polyversal $out/bin/polyversal \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          curl
          gawk
          gnugrep
          gnused
          gnutar
          gzip
          ncurses
          pciutils
          util-linux
          zenity
        ]
      } \
      --suffix PATH : ${lib.makeBinPath [ protontricks ]}

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Installer for Committee of Zero's Science Adventure Steam patches on Linux";
    homepage = "https://github.com/CommitteeOfZero/polyversal-coz-linux-patcher";
    changelog = "https://github.com/CommitteeOfZero/polyversal-coz-linux-patcher/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "polyversal";
    platforms = lib.platforms.linux;
  };
})
