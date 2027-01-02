{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  nix-update-script,

  cmake,
  ninja,
  pkg-config,

  fmt,
  lzo,
  zlib,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ntfs2btrfs";
  version = "20260810";

  src = fetchFromGitHub {
    owner = "maharmstone";
    repo = "ntfs2btrfs";
    tag = finalAttrs.version;
    hash = "sha256-A+SEfiUsuaOXciBXpDxla7JRf3SU7ywDrPMHPLZrEC4=";
  };
  patches = [
    (fetchpatch2 {
      name = "fix-ntfs-timestamps-order.patch";
      url = "https://github.com/maharmstone/ntfs2btrfs/commit/ec9a40a2b6c3c7498c74c2435e8c6780d9588f99.patch?full_index=1";
      hash = "sha256-+nGX6YBCVEQfFK5Kic5hwcyqIjR8isijw7ylYmdB2Wk=";
    })
  ];

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    fmt
    lzo
    zlib
    zstd
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI tool which does in-place conversion of Microsoft's NTFS filesystem to the open-source filesystem Btrfs";
    homepage = "https://github.com/maharmstone/ntfs2btrfs";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ j1nxie ];
    mainProgram = "ntfs2btrfs";
    platforms = lib.platforms.linux;
  };
})
