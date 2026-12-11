{
  lib,
  stdenv,
  fetchFromGitHub,
  SDL2,
  SDL2_image,
  libGLU,
  libGL,
  cmake,
  physfs,
  boost,
  zip,
  zlib,
  unzip,
  pkg-config,
}:

stdenv.mkDerivation {
  pname = "blobby-volley";
  version = "1.1.1-unstable-2025-07-26";

  src = fetchFromGitHub {
    owner = "danielknobe";
    repo = "blobbyvolley2";
    rev = "9bc797f0fade4766f2d98f8cf4db0a8a7b82a950";
    sha256 = "sha256-0e1YOwHX2x/snkyH1qeQowJr1YGdExstUoCBOhG1kBU=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [
    cmake
    pkg-config
    zip
  ];
  buildInputs = [
    SDL2
    SDL2_image
    libGLU
    libGL
    physfs
    boost
    zlib
  ];

  inherit unzip;

  postInstall = ''
    cp ../data/Icon.bmp "$out/share/blobby/"
    mv "$out/bin"/blobby{,.bin}
<<<<<<< HEAD
<<<<<<< HEAD
    substituteAll "${./blobby.sh}" "$out/bin/blobby"
=======
<<<<<<< HEAD
<<<<<<< HEAD
    substituteAll "${./blobby.sh}" "$out/bin/blobby"
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    substitute "${./blobby.sh}" "$out/bin/blobby" \
      --subst-var shell \
      --subst-var out \
      --subst-var unzip
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    substituteAll "${./blobby.sh}" "$out/bin/blobby"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    chmod a+x "$out/bin/blobby"
  '';

  meta = {
    description = "Volleyball game";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ raskin ];
    homepage = "https://blobbyvolley.de/";
    downloadPage = "https://sourceforge.net/projects/blobby/files/Blobby%20Volley%202%20%28Linux%29/";
    mainProgram = "blobby";
  };
}
