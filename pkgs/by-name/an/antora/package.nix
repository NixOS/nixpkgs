{
  buildNpmPackage,
  callPackage,
  fetchFromGitLab,
  lib,
  nix-update-script,
}:

buildNpmPackage rec {
  pname = "antora";
  version = "3.2.3";

  src = fetchFromGitLab {
    owner = "antora";
    repo = "antora";
    tag = "v${version}";
    hash = "sha256-so21YbjAKf6YCY4fIlnRiNLU7QUUm07JLimdm50Pwqo=";
  };

  npmDepsHash = "sha256-LofVkET6NDBWL3vjTeUrd+xdAVtV8gpj4/JjajvVfrs=";

  # Upstream `build` only runs network-dependent tests and linting
  dontNpmBuild = true;

  postInstall = ''
    mkdir -p $out/bin
    ln -s $out/lib/node_modules/antora-build/packages/cli/bin/antora $out/bin/antora
  '';

  passthru = {
    tests.run = callPackage ./test { };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Modular documentation site generator. Designed for users of Asciidoctor";
    homepage = "https://antora.org";
    license = lib.licenses.mpl20;
    mainProgram = "antora";

    maintainers = with lib.maintainers; [
      ehllie
      noahbiewesch
    ];

    platforms = lib.platforms.all;
  };
}
