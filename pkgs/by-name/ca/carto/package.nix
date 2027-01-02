{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "carto";
  version = "1.3.1";

  src = fetchFromGitHub {
    owner = "cartocss";
    repo = "carto";
    rev = "v${version}";
    hash = "sha256-IulYtdTwixaJ+wQi0rsxCsUVfzGbTv1dUSayqi1vOw0=";
  };

  npmDepsHash = "sha256-wJOE8ftFj24O/GHe84wLA7u1dWvELm64vGvlqX42Www=";

  dontNpmBuild = true;

  postInstall = ''
    # Remove broken symlinks
    find "$out/lib/node_modules" -xtype l -delete
  '';

  meta = {
    changelog = "https://github.com/mapbox/carto/blob/${src.rev}/CHANGELOG.md";
    description = "Mapnik stylesheet compiler";
    homepage = "https://github.com/mapbox/carto";
    license = lib.licenses.asl20;
    mainProgram = "carto";
    maintainers = with lib.maintainers; [ Luflosi ];
  };
}
