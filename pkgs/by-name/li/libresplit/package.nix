{
  lib,
  stdenv,
  fetchFromGitHub,
  glib-networking,
  gtk4,
  gvfs,
  jansson,
  lua5_4,
  meson,
  ninja,
  openssl,
  pkg-config,
  wrapGAppsHook4,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libresplit";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.3.0";
=======
<<<<<<< HEAD
  version = "0.3.0";
=======
  version = "0.3.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.3.2";
=======
  version = "0.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "LibreSplit";
    repo = "LibreSplit";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-OgEWqVD/uXIKIM/OH63EyWIn1lJvPhr2xEgJNOBvGRc=";
=======
<<<<<<< HEAD
    hash = "sha256-OgEWqVD/uXIKIM/OH63EyWIn1lJvPhr2xEgJNOBvGRc=";
=======
    hash = "sha256-JQrfeojxlcJ2AiWRX/xuXPDpRUGAA/j1Xb5nRFscmkg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-JQrfeojxlcJ2AiWRX/xuXPDpRUGAA/j1Xb5nRFscmkg=";
=======
    hash = "sha256-OgEWqVD/uXIKIM/OH63EyWIn1lJvPhr2xEgJNOBvGRc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    jansson
    lua5_4
    openssl
    # Optional deps for web split icons
    glib-networking
    gvfs
  ];

  # False positive:
  #     char dot_subsecs[8];
  #     sprintf(dot_subsecs, ".%06lld", time % 1000000LL);
  # GCC thinks it might be 9 bytes because it doesn't detect
  # the negative time check just above.
  hardeningDisable = [ "strictoverflow" ];

  meta = {
<<<<<<< HEAD
<<<<<<< HEAD
    homepage = "https://github.com/LibreSplitDev/LibreSplit";
=======
<<<<<<< HEAD
    homepage = "https://github.com/LibreSplitDev/LibreSplit";
=======
    homepage = "https://libresplit.org";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    homepage = "https://libresplit.org";
=======
    homepage = "https://github.com/LibreSplitDev/LibreSplit";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    description = "Speedrun timer with auto splitting and load removal for Linux";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ fgaz ];
    mainProgram = "libresplit";
    platforms = lib.platforms.linux;
  };
})
