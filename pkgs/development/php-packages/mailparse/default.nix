{
  buildPecl,
  lib,
  php,
}:

buildPecl {
  pname = "mailparse";

  version = "3.2.3";
  hash = "sha256-q9QmTOpxxsPPMX8wQVdg52SFQtRACHUoEFxTxBwJZ5s=";

  internalDeps = [ php.extensions.mbstring ];
  postConfigure = ''
    echo "#define HAVE_MBSTRING 1" >> config.h
  '';

  meta = {
    description = "Mailparse is an extension for parsing and working with email messages";
    license = lib.licenses.php301;
    homepage = "https://pecl.php.net/package/mailparse";
    teams = [ lib.teams.php ];
  };
}
