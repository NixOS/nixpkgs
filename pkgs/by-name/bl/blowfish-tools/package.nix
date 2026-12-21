{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  hugo,
}:

buildNpmPackage (finalAttrs: {
  pname = "blowfish-tools";
  version = "3.12.0";

  src = fetchFromGitHub {
    owner = "nunocoracao";
    repo = "blowfish-tools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X5efEDgd1pcsak3WP6ivdE+TbGMsDYLTMUZSJP8kgEQ=";
  };

  dontNpmBuild = true;

  npmDepsHash = "sha256-7n5/egOLV5hSNkNjvSnPsENYywXZIzKNSHoCvNevB+k=";

  postFixup = ''
    wrapProgram $out/bin/blowfish-tools \
      --prefix PATH : ${lib.makeBinPath [ hugo ]}
  '';

  meta = {
    description = "CLI to initialize and configure a Blowfish project";
    homepage = "https://blowfish.page";
    changelog = "https://github.com/nunocoracao/blowfish-tools/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      eripa
      thattemperature
    ];
    mainProgram = "blowfish-tools";
  };
})
