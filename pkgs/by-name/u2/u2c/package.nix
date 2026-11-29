{
  fetchFromGitHub,
  stdenvNoCC,
  python3,
  writeShellApplication,
  lib,
  curl,
  jq,
  nix,
  common-updater-scripts,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "u2c";
  version = "2.25-unstable-2026-10-05";

  # this does not use `copyparty.src` due to u2c being largely
  # detached from the project itself and having its own versioning.
  # this is also why we have a custom update script (see below).
  src = fetchFromGitHub {
    owner = "9001";
    repo = "copyparty";
    rev = "64f574fe94d5138544b34bb899324a7aa8405e2c";
    hash = "sha256-X0+ZpUlZg9PKnbG6anpDkux3cJwJ6vKNwp58W2I1ysw=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    install -Dm755 $src/bin/u2c.py $out/bin/u2c
  '';

  fixupPhase = ''
    patchShebangs $out/bin/u2c
  '';

  buildInputs = [
    python3
  ];

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-u2c";

    runtimeInputs = [
      curl
      jq
      nix
      common-updater-scripts
    ];

    text = builtins.readFile ./update.sh;
  });

  __structuredAttrs = true;
  strictDeps = true;

  meta = with lib; {
    description = "Upload to copyparty";
    homepage = "https://github.com/9001/copyparty";
    mainProgram = "u2c";
    license = licenses.mit;
    maintainers = [
      maintainers.teesh3rt
      maintainers.shelvacu
    ];
    priority = 3;
  };
})
