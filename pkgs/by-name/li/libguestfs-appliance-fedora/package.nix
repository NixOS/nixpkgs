{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation rec {
  pname = "libguestfs-appliance-fedora";
  version = "1.61.7";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://download.libguestfs.org/binaries/appliance/appliance-${version}.tar.xz";
    hash = "sha256-VNkbmpqUoYZHf2dUNT0f8mJ5QVu+0kRDB5rNqutXyS8=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp README.fixed initrd kernel root $out

    runHook postInstall
  '';

  meta = {
    description = "VM appliance disk image used in libguestfs package";
    homepage = "https://libguestfs.org";
    license = with lib.licenses; [
      gpl2Plus
      lgpl2Plus
    ];
    maintainers = with lib.maintainers; [ lukts30 ];
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
    hydraPlatforms = [ ]; # Hydra fails with "Output limit exceeded"
  };
}
