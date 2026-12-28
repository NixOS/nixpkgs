{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
  yarn-berry_4,
  replaceVars,
}:
let
  yarn-berry = yarn-berry_4;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "restriction-card";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "iantrich";
    repo = "restriction-card";
    tag = finalAttrs.version;
    hash = "sha256-mZjoqv1gQcOwEgqwqGdkr/3c9Q3Hu427BVZrofcczag=";

    # Remove after upstream updates to a new enough version of Yarn
    # https://github.com/iantrich/restriction-card/blob/master/package.json#L5
    postFetch = ''
      cd $out
      patch -p1 < ${
        (replaceVars ./yarn-fix.patch {
          YARN_LOCKFILE_VERSION_PLACEHOLDER = yarn-berry.lockfileVersion;
        })
      }
    '';
  };

  nativeBuildInputs = [
    yarn-berry
    yarn-berry.yarnBerryConfigHook
  ];

  # To generate this file:
  # nix-shell -p yarn-berry_4.yarn-berry-fetcher --command 'yarn-berry-fetcher missing-hashes "$(nix-build -A home-assistant-custom-lovelace-modules.restriction-card.src)/yarn.lock" > pkgs/servers/home-assistant/custom-lovelace-modules/restriction-card/missing-hashes.json'
  missingHashes = ./missing-hashes.json;
  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-ONvfeNnVVZt8Cn8T0zgDuvnt9rlvS8EDXuOm5YjfP/4=";
  };

  buildPhase = ''
    runHook preBuild

    yarn build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install dist/restriction-card.js -Dt $out

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/iantrich/restriction-card/releases/tag/${finalAttrs.src.tag}";
    description = "Apply restrictions to Lovelace cards";
    homepage = "https://github.com/iantrich/restriction-card";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jfly ];
  };
})
