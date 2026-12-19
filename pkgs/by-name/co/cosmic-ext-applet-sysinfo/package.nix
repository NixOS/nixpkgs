{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  libcosmicAppHook,
  just,
  aws-lc,
  nix-update-script,
}:
rustPlatform.buildRustPackage {
  pname = "cosmic-ext-applet-sysinfo";
  version = "0-unstable-2026-11-27";

  src = fetchFromGitHub {
    owner = "cosmic-ext-orbit";
    repo = "cosmic-ext-applet-sysinfo";
    rev = "63a524754dfaa563e9a982bb7c0a2661e7cefad5";
    hash = "sha256-842MYnuwp2ADNs+ytdNgsRGQFpDTlBZLi85aNW/mJnk=";
  };

  cargoHash = "sha256-eA+qwL09F03IpRaY7JCcs2ozHR+Mm2UEdbfZFInpgzc=";

  nativeBuildInputs = [
    libcosmicAppHook
    just
  ];

  buildInputs = [
    aws-lc
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "cargo-target-dir"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}"
  ];

  postInstall = ''
    install -Dm644 data/io.github.cosmic_utils.sysinfo-applet.metainfo.xml -t $out/share/metainfo
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version"
      "branch=HEAD"
    ];
  };

  meta = {
    description = "Simple system info applet for COSMIC";
    homepage = "https://github.com/cosmic-ext-orbit/cosmic-ext-applet-sysinfo";
    license = lib.licenses.gpl3Only;
    mainProgram = "cosmic-ext-applet-sysinfo";
    maintainers = with lib.maintainers; [ HeitorAugustoLN ];
    platforms = lib.platforms.linux;
  };
}
