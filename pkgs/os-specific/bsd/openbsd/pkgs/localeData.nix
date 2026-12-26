{
  lib,
  mkDerivation,
  mklocale,
}:

mkDerivation {
  pname = "locale-data-openbsd";
  path = "share/locale/ctype";
  noCC = true;

  extraNativeBuildInputs = [ mklocale ];

  postInstall = ''
    mkdir -p "$out/share/doc/$pname"
    sed '/^ENCODING/,$d' en_US.UTF-8.src > "$out/share/doc/$pname/COPYING"
  '';

  meta = {
    description = "OpenBSD UTF-8 character classification data";
    license = lib.licenses.unicode-dfs-2016;
    platforms = lib.platforms.openbsd ++ lib.platforms.linux;
  };
}
