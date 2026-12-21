{
  lib,
  php,
  buildPecl,
  fetchFromGitHub,
  pkg-config,
  lua51Packages,
}:

buildPecl (finalAttrs: {
  pname = "luasandbox";
  version = "4.2.1";

  src = fetchFromGitHub {
    owner = "wikimedia";
    repo = "mediawiki-php-luasandbox";
    tag = finalAttrs.version;
    hash = "sha256-BL2nJcZr0f4nJ6C5ICssQmThDmNDdsStbYdgDmP1BsU=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ lua51Packages.lua ];

  meta = {
    broken = lib.versionAtLeast php.version "8.6";
    description = "Extension for PHP 7 and PHP 8 to allow safely running untrusted Lua 5.1 code from within PHP";
    license = lib.licenses.mit;
    homepage = "https://www.mediawiki.org/wiki/LuaSandbox";
    maintainers = with lib.maintainers; [ georgyo ];
    platforms = lib.platforms.linux;
  };
})
