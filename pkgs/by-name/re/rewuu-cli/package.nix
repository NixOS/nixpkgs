{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  curl,
  jq,
}:

stdenvNoCC.mkDerivation {
  pname = "rewuu-cli";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "madashti23";
    repo = "rewuu-cli-docker";
    rev = "ecbe00ccd93b3acc4619a4031e7a800289110d68";
    hash = "sha256-bEWgI2z8PAQePvyzXdK5tp/jCPHTCcmIYIsmBHEcdWY=";
  };

  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  strictDeps = true;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/rewuu $out/bin/rewuu
    wrapProgram $out/bin/rewuu \
      --prefix PATH : ${
        lib.makeBinPath [
          curl
          jq
        ]
      }

    runHook postInstall
  '';

  meta = {
    description = "CLI for Rewuu Feedback Forms";
    homepage = "https://rewuu.com";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ madashti23 ];
    mainProgram = "rewuu";
    platforms = lib.platforms.unix;
  };
}
