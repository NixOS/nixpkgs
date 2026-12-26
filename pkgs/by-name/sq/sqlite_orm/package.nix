{
  lib,
  cmake,
  fetchFromGitHub,
  sqlite,
  stdenv,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "sqlite_orm";
  version = "1.10";

  src = fetchFromGitHub {
    owner = "fnc12";
    repo = "sqlite_orm";
    rev = "v${finalAttrs.version}";
    hash = "sha256-KXbcN9862q2LsXfq7v8nj/2Rkfn8m99/uC+zuIgo3ks=";
  };

  nativeBuildInputs = [
    cmake
  ];

  propagatedBuildInputs = [
    sqlite
  ];

  strictDeps = true;

  meta = {
    description = "Light header only SQLite ORM";
    homepage = "https://sqliteorm.com/";
    license = lib.licenses.agpl3Only; # MIT license is commercial
    maintainers = with lib.maintainers; [ ambroisie ];
    platforms = lib.platforms.all;
  };
})
