{ buildNpmPackage, fetchFromGitHub }:

buildNpmPackage rec {
  pname = "openapi-generate-html";
  version = "0.5.4";

  src = fetchFromGitHub {
    owner = "qazsato";
    repo = pname;
    rev = "v${version}";
    hash = "sha256-lkNgmF1gwtskoCU6wj9yeoz2kEwGSE+nvX+irGNTIAQ=";
  };

  dontNpmBuild = true;

  npmDepsHash = "sha256-HhGTbaH6O2oBoiYWAK4xX8OzPPdoFWPjiXB3qDu6QsQ=";

  __structuredAttrs = true;
}
