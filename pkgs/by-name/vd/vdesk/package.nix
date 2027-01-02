{
  lib,
  stdenv,
  fetchurl,
  libx11,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vdesk";
  version = "1.3";

  src = fetchurl {
    url = "https://offog.org/files/vdesk-${finalAttrs.version}.tar.gz";
    hash = "sha256-vWaZEhHCytAX4f939M2jUrRQ1SxCBuPIjjgAK/mB9fE=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  buildInputs = [ libx11 ];

  enableParallelBuilding = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Virtual desktops for any window manager";
    homepage = "https://offog.org/code/vdesk/";
    mainProgram = "vdesk";
    license = with lib.licenses; [ free ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ castorNova2 ];
  };
})
