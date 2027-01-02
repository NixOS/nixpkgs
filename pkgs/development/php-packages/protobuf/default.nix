{
  buildPecl,
  lib,
  php,
  pcre2,
}:

buildPecl {
  pname = "protobuf";

  version = "5.37.1";
  sha256 = "sha256-jEQUcjpRaHWSG20UAEjCf1KN22vbEnlQasrTbJMk8jg=";

  buildInputs = [ pcre2 ];

  meta = {
    broken = lib.versionAtLeast php.version "8.6";
    description = "Google's language-neutral, platform-neutral, extensible mechanism for serializing structured data";
    license = lib.licenses.bsd3;
    homepage = "https://developers.google.com/protocol-buffers/";
    teams = [ lib.teams.php ];
  };
}
