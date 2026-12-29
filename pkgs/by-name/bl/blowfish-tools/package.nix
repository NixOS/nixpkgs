{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  hugo,
}:

buildNpmPackage (finalAttrs: {
  pname = "blowfish-tools";
  version = "3.16.0";

  src = fetchFromGitHub {
    owner = "nunocoracao";
    repo = "blowfish-tools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-q14ADE9iLI4ZjzVrS84o9Jm3odeabLiRnKWzIOAzeFs=";
  };

  dontNpmBuild = true;

  npmDepsHash = "sha256-jEke/wcyYkmTdFgjjL92c9NI+nXmRgBsg8hJ6+AILfc=";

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
