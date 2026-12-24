{
  lib,
  fetchFromGitHub,
  makeWrapper,
  serve,
  stdenv,
  xsel,
  yarn-berry_4,
  bashNonInteractive,
  nix-update-script,
}:
let
  yarn-berry = yarn-berry_4;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dokieli";
  version = "0-unstable-2026-12-19";

  src = fetchFromGitHub {
    owner = "dokieli";
    repo = "dokieli";
    rev = "13e1da17dc7b4990c6ecb94bef3a3b66efbb27f8";
    hash = "sha256-rLp8wan0lK1jWSNhaLfhriaUls/QRz2SUN6RKRFcOJo=";
  };

  # fails in `preInstall` without doing this
  postPatch = ''
    substituteInPlace package.json \
      --replace-fail "postinstall" "dont-postinstall"
  '';

  missingHashes = ./missing-hashes.json;
  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-ymqoLFnVKyxko9CWBilNucdP+KXquSwcvzcae8omQt8=";
  };

  buildPhase = ''
    runHook preBuild

    yarn build

    runHook postBuild
  '';

  # Save space by removing non-production deps before install
  preInstall = ''
    yarn workspaces focus -A --production
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp -r * $out

    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    yarn-berry
    yarn-berry.yarnBerryConfigHook
  ];

  buildInputs = [
    bashNonInteractive # Shebang of scripts/package-extension.sh
  ];

  postFixup = ''
    makeWrapper ${lib.getExe serve} $out/bin/dokieli \
      --prefix PATH : ${lib.makeBinPath [ xsel ]} \
      --chdir $out
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Clientside editor for decentralised article publishing, annotations and social interactions";
    homepage = "https://github.com/dokieli/dokieli";
    license = lib.licenses.AND [
      lib.licenses.asl20
      lib.licenses.cc-by-40
    ];
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ shogo ];
    teams = [ lib.teams.ngi ];
    mainProgram = "dokieli";
  };
})
