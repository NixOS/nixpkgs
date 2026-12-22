{
  buildNpmPackage,
  fetchFromGitHub,
  lib,
}:

buildNpmPackage rec {
  pname = "terser";
  version = "5.51.4";

  src = fetchFromGitHub {
    owner = "terser";
    repo = "terser";
    rev = "v${version}";
    hash = "sha256-uLLkKWy5hIyqc3LH6gdF19ouFXkT7MoxQY53PsM8v8g=";
  };

  npmDepsHash = "sha256-X2pJLS0VLK5j2MYjD20SXl9TVxeI2icJwsrTEO5OYVo=";

  meta = {
    description = "JavaScript parser, mangler and compressor toolkit for ES6+";
    mainProgram = "terser";
    homepage = "https://terser.org";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ talyz ];
  };
}
