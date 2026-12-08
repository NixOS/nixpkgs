{
  buildPecl,
  lib,
  fetchFromGitHub,
}:

buildPecl (finalAttrs: {
  version = "1.2.8";
  pname = "excimer";

  src = fetchFromGitHub {
    owner = "wikimedia";
    repo = "mediawiki-php-excimer";
    tag = finalAttrs.version;
    hash = "sha256-+s7zKwxHkKSnoDpdIAGpjSR+7pZ5s27bSso67ZdxzxU=";
  };

  meta = {
    changelog = "https://github.com/wikimedia/mediawiki-php-excimer/blob/${finalAttrs.version}/HISTORY.md";
    description = "PHP extension that provides an interrupting timer and a low-overhead sampling profiler";
    license = lib.licenses.asl20;
    homepage = "https://mediawiki.org/wiki/Excimer";
    teams = [ lib.teams.php ];
  };
})
