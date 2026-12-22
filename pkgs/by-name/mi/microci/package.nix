{
  lib,
  stdenv,
  fetchFromGitHub,
  gnumake,
  xxd,
  yq-go,
  makeWrapper,
  yaml-cpp,
  openssl,
  zstd,
  zlib,
  cryptopp,
  spdlog,
  fmt,
  jq,
  curl,
  openssh,
  docker,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "microci";
  version = "0.60.0";

  src = fetchFromGitHub {
    owner = "geraldolsribeiro";
    repo = "microCI";
    tag = "v${finalAttrs.version}";
    hash = "sha256-y6AbneFfmdb9y9mliNOOE81BmZdQBw2/+lH7l9uFX8w=";
  };

  nativeBuildInputs = [
    gnumake
    xxd
    yq-go
    makeWrapper
  ];

  buildInputs = [
    yaml-cpp
    openssl
    zstd
    zlib
    cryptopp
    spdlog
    fmt
  ];

  dontConfigure = true;
  strictDeps = true;
  __structuredAttrs = true;

  buildPhase = ''
    runHook preBuild
    make -C src all USE_BIN_COMPRESSION=0 USE_STATIC_LINKING=0
    runHook postBuild
  '';

  checkPhase = ''
    runHook preCheck
    bin/microCI --version
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 bin/microCI $out/bin/microCI
    wrapProgram $out/bin/microCI \
      --prefix PATH : ${
        lib.makeBinPath [
          jq
          yq-go
          curl
          openssh
          docker
        ]
      }
    runHook postInstall
  '';

  meta = {
    description = "Generate portable, auditable CI Bash scripts from YAML";
    homepage = "https://microci.dev";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ geraldolsribeiro ];
    mainProgram = "microCI";
    platforms = lib.platforms.linux;
  };
})
