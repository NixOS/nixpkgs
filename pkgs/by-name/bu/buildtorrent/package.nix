{
  lib,
  stdenv,
  fetchurl,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "buildtorrent";
  version = "0.9.1";

  src = fetchurl {
    url = "https://mathr.co.uk/web/buildtorrent/buildtorrent-${finalAttrs.version}.tar.gz";
    hash = "sha256-ynsjFdv9sJj2CK9VbrgN6I+YmurhjknxBa21sPa3KTc=";
  };

  # versionsort is GNU-only; without _GNU_SOURCE upstream falls back to alpha sort
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace buildtorrent.c --replace-fail "#define _GNU_SOURCE" ""
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Simple commandline torrent creator";
    homepage = "https://mathr.co.uk/web/buildtorrent.html";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.all;
    mainProgram = "buildtorrent";
  };
})
