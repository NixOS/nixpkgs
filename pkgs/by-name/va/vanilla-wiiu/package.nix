{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  pkg-config,
  networkmanager,
  libnl,
  openssl,
  git,
  SDL2,
  SDL2_ttf,
  SDL2_image,
  libwebp,
  libtiff,
  ffmpeg,
  polkit,
  libxml2,
  libx11,
  libGL,
  libdrm,
  unstableGitUpdater,
  replaceVars,
}:
stdenv.mkDerivation {
  pname = "vanilla-wiiu";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
  version = "0-unstable-2026-12-09";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-09";
=======
  version = "0-unstable-2026-11-30";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "vanilla-wiiu";
    repo = "vanilla";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "dd448ec4b85a97e055b8ede3c5df799dd5ce9f0f";
    hash = "sha256-vyARuyUPwxWXisQYqEXWlyLtpPLJgdKQFBGTCdyxM5c=";
=======
<<<<<<< HEAD
    rev = "dd448ec4b85a97e055b8ede3c5df799dd5ce9f0f";
    hash = "sha256-vyARuyUPwxWXisQYqEXWlyLtpPLJgdKQFBGTCdyxM5c=";
=======
    rev = "9f205694e2f940278ae335adb370c8b660aa7195";
    hash = "sha256-Ca/6R/1WLD44ArWhnPJ3CcPDyIihe32FUSpW4DgUES8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "9f205694e2f940278ae335adb370c8b660aa7195";
    hash = "sha256-Ca/6R/1WLD44ArWhnPJ3CcPDyIihe32FUSpW4DgUES8=";
=======
    rev = "dd448ec4b85a97e055b8ede3c5df799dd5ce9f0f";
    hash = "sha256-vyARuyUPwxWXisQYqEXWlyLtpPLJgdKQFBGTCdyxM5c=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    git
  ];

  buildInputs = [
    networkmanager
    libnl
    openssl
    SDL2
    SDL2_ttf
    SDL2_image
    libwebp
    libtiff
    ffmpeg
    polkit
    libxml2
    libx11
    libGL
    libdrm
  ];

  patches = [
    (replaceVars ./override-drc-hostap.patch {
      hostap = fetchFromGitHub {
        owner = "vanilla-wiiu";
        repo = "drc-hostap";
        rev = "a2f705daa143791180754100194c91714f7e8801";
        hash = "sha256-x99Nn7Gknx09vePQy1bKQPspPLBoUUeRJa1kLJQLkqk=";
      };
    })
  ];

  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  meta = {
    description = "Software clone of the Wii U gamepad";
    homepage = "https://github.com/vanilla-wiiu/vanilla";
    license = lib.licenses.gpl2;
    maintainers = with lib.maintainers; [ headblockhead ];
    mainProgram = "vanilla";
    platforms = lib.platforms.linux;
  };
}
