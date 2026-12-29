{
  lib,
  fetchFromGitHub,
  buildGoModule,
  buildNpmPackage,
  makeWrapper,
  exiftool,
  ffmpeg,
  testers,
  photofield,
  nix-update-script,
}:

let
  version = "0.25.2";

  src = fetchFromGitHub {
    owner = "SmilyOrg";
    repo = "photofield";
    tag = "v${version}";
    hash = "sha256-4Quj7dFrLq6Bb/8Qh6c0gNIR7U2U08WiafmRSAbzxOI=";
  };

  webui = buildNpmPackage {
    inherit src version;
    pname = "photofield-ui";

    sourceRoot = "${src.name}/ui";

    npmDepsHash = "sha256-Bb6cMfqclHfdIjxF31wtR+0RRoohjEPxGSvZNfOexTI=";

    installPhase = ''
      mkdir -p $out/share
      mv dist $out/share/photofield-ui
    '';
  };
in

buildGoModule {
  pname = "photofield";
  inherit version src;

  vendorHash = "sha256-jFXsFv1NU2YpTEPAW7X8cN4Q/HXWBSkN6dQacgVDe5I=";

  preBuild = ''
    cp -r ${webui}/share/photofield-ui ui/dist
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
    "-X main.builtBy=Nix"
  ];

  tags = [ "embedui" ];

  doCheck = false; # tries to modify filesystem

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    wrapProgram $out/bin/photofield \
      --prefix PATH : "${
        lib.makeBinPath [
          exiftool
          ffmpeg
        ]
      }"
  '';

  passthru = {
    inherit webui;
    updateScript = nix-update-script {
      extraArgs = [ "--subpackage=webui" ];
    };
    tests.version = testers.testVersion {
      package = photofield;
      command = "photofield -version";
    };
  };

  meta = {
    description = "Experimental fast photo viewer";
    homepage = "https://github.com/SmilyOrg/photofield";
    license = lib.licenses.mit;
    mainProgram = "photofield";
    maintainers = [ ];
  };
}
