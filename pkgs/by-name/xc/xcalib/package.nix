{
  lib,
  stdenv,
  fetchFromCodeberg,
  cmake,
  ninja,
  libx11,
  libxxf86vm,
  libxrandr,
  samurai,
  fetchpatch,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xcalib";
  version = "0.11";

  src = fetchFromCodeberg {
    owner = "OpenICC";
    repo = "xcalib";
    tag = finalAttrs.version;
    hash = "sha256-o0pizV4Qrb9wfVKVNH2Ifb9tr7N7iveVHQB39WVCl8w=";
  };

  patches = [
    # bump min cmake to v3.5
    (fetchpatch {
      url = "https://codeberg.org/OpenICC/xcalib/commit/e8566ead8c043b5f0003c3613b91deab6430eac8.patch";
      hash = "sha256-gZc4itfsP5T68ZucdYJWJ4sL11xFaw5ePABsmEYHxrU=";
    })
  ];

  nativeBuildInputs = [
    cmake
    ninja
  ];

  buildInputs = [
    libx11
    libxxf86vm
    libxrandr
    samurai
  ];

  meta = {
    inherit (finalAttrs.src.meta) homepage;
    description = "Tiny monitor calibration loader for X and MS-Windows";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.linux;
    mainProgram = "xcalib";
  };
})
