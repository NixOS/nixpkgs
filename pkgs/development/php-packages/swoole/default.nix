{
  lib,
  stdenv,
  buildPecl,
  php,
  valgrind,
  pcre2,
  openssl,
  pkg-config,
  fetchFromGitHub,
}:

buildPecl (finalAttrs: {
  pname = "swoole";
  version = "6.3.2";

  src = fetchFromGitHub {
    owner = "swoole";
    repo = "swoole-src";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i2TMtDssGAOC0mwaZRXYmgZgY3Jke4us8D6uWGbgKrU=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    openssl
    pcre2
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [ valgrind ];

  # tests require internet access
  doCheck = false;

  meta = {
    changelog = "https://github.com/swoole/swoole-src/releases/tag/v${finalAttrs.version}";
    description = "Coroutine-based concurrency library for PHP";
    homepage = "https://www.swoole.com";
    license = lib.licenses.asl20;
    teams = [ lib.teams.php ];
    broken = lib.versionAtLeast php.version "8.6";
  };
})
