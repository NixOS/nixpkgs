{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchzip,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "apery";
  version = "2.1.0-unstable-2024-06-23";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    name = "source";
    owner = "HiraokaTakuya";
    # Successor of C++ implementation
    # https://github.com/HiraokaTakuya/apery/blob/d14471fc879062bfabbd181eaa91e90c7cc28a71/Readme.txt#L3-L4
    repo = "apery_rust";
    rev = "8e64bc427bff033a38f1b60b9013ad2d62f88db7";
    hash = "sha256-r1+Pjy0RtmdO6SV0gJAMCZF3tN4I9mRcgHfWyN0KWgk=";
  };

  srcs = [
    finalAttrs.src

    # Update this once upstream uses another data source for the development version.
    # ref: https://github.com/HiraokaTakuya/apery_rust/issues/16
    (fetchzip {
      name = "last-release";
      url = "https://github.com/HiraokaTakuya/apery_rust/releases/download/v2.0.0/apery_2.0.0.zip";
      hash = "sha256-qqlKnQYE5c1LIQE6AP1ONSUjWbPzbAQFpmAscPyo6FE=";
    })
  ];

  sourceRoot = "source";

  # The bitbucket.org submodule returns HTTP 410 and is only used for installCheckPhase.
  # Replace it with the same eval file bundled in the older release.
  postUnpack = ''
    rm -rf "$sourceRoot/eval"
    ln -sr last-release/eval "$sourceRoot/"
  '';

  cargoHash = "sha256-xaQ83WKXKSAFRSKzaTFnM2lklGLCJG+i7wa8a+KNR/I=";

  checkFlags = [
    "--skip=movegen"
  ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    usi_command='isready
    go byoyomi 1000
    wait'
    usi_output="$("$out/bin/apery" <<< "$usi_command")"
    [[ "$usi_output" == *'bestmove'* ]]

    runHook postInstallCheck
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=branch"
      # Ignore non-version tags, such as "WCSC30"
      "--version-regex=^v([0-9].+)"
    ];
  };

  meta = {
    description = "USI shogi engine";
    homepage = "https://github.com/HiraokaTakuya/apery_rust";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      kachick
    ];
    mainProgram = "apery";
  };
})
