{
  buildPecl,
  lib,
  php,
  fetchFromGitHub,
}:

buildPecl (finalAttrs: {
  pname = "redis";
  version = "6.4.0";

  src = fetchFromGitHub {
    repo = "phpredis";
    owner = "phpredis";
    tag = finalAttrs.version;
    hash = "sha256-ctqhD9/lRXic8VW67M2YQ9GpMMW+kCUV3+hckRFmvhY=";
  };

  internalDeps = with php.extensions; [ session ];

  meta = {
    broken = lib.versionAtLeast php.version "8.6";
    changelog = "https://github.com/phpredis/phpredis/releases/tag/${finalAttrs.version}";
    description = "PHP extension for interfacing with Redis";
    license = lib.licenses.php301;
    homepage = "https://github.com/phpredis/phpredis/";
    teams = [ lib.teams.php ];
  };
})
