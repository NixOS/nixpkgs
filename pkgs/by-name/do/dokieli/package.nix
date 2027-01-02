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
  version = "0-unstable-2026-12-26";

  src = fetchFromGitHub {
    owner = "dokieli";
    repo = "dokieli";
    rev = "c647b7cbc205a9797dad4c8300891da8f49c63a8";
    hash = "sha256-BMWp4QO/HbfbQWkTgPyEUdOqOOil6wmJJMvDQg7qAVs=";
    postCheckout = ''
      git -C $out rev-parse --short HEAD > $out/.short-rev
      git -C $out rev-parse HEAD > $out/.rev
    '';
  };

  postPatch = ''
    # fails in `preInstall` without doing this
    substituteInPlace package.json \
      --replace-fail "postinstall" "dont-postinstall"
    # replace commitHash with git rev instead of adding git to runtime PATH
    substituteInPlace webpack.config.cjs \
      --replace-fail "commitHash = exec" "commitHash = \"$(< .short-rev)\"; //exec" \
      --replace-fail "commitHashFull = exec" "commitHashFull = \"$(< .rev)\"; //exec"
  '';

  missingHashes = ./missing-hashes.json;
  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-BLVHpP3cqHvzFRp1GKAMWbj/qkeyJ/qrhfmxGC4GCiI=";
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
