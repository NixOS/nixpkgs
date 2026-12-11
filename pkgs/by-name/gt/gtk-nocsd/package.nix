{
  lib,
  stdenv,
  libadwaita,
  glib,
<<<<<<< HEAD
<<<<<<< HEAD
  patchelf,
  pkg-config,
  fetchFromGitea,
=======
<<<<<<< HEAD
  patchelf,
  pkg-config,
  fetchFromGitea,
=======
  pkg-config,
  fetchFromCodeberg,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pkg-config,
  fetchFromCodeberg,
=======
  patchelf,
  pkg-config,
  fetchFromGitea,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nix-update-script,
}:

stdenv.mkDerivation rec {
  pname = "gtk-nocsd";
  version = "4.8";

  __structuredAttrs = true;
  strictDeps = true;

<<<<<<< HEAD
<<<<<<< HEAD
  src = fetchFromGitea {
    domain = "codeberg.org";
=======
<<<<<<< HEAD
  src = fetchFromGitea {
    domain = "codeberg.org";
=======
  src = fetchFromCodeberg {
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  src = fetchFromCodeberg {
=======
  src = fetchFromGitea {
    domain = "codeberg.org";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    owner = "MorsMortium";
    repo = "GTK-NoCSD";
    tag = version;
    hash = "sha256-ZFKTHPolSMWQd03LzHB/n6SdvNQy+NBRAxMQLGgZNOg=";
  };

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    libadwaita
    glib
  ];

  makeFlags = [
    "DESTDIR=$(out)"
    "PREFIX=" # don't prepend /usr/local to paths
    "NOOPT=1" # don't install /opt symlink flatpak workaround, which has no use with Nix
    "NODOC=1" # don't install examples for a system-wide installation using profile.d files
  ];

  postFixup = ''
    patchelf --add-rpath \
      ${
        lib.makeLibraryPath [
          glib
          libadwaita
        ]
      } \
      "$out/lib/libgtk-nocsd.so.0"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "LD_PRELOAD library to disable CSD in GTK3/4, LibHandy, and LibAdwaita apps";
    homepage = "https://codeberg.org/MorsMortium/GTK-NoCSD";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ mrbananaegg ];
    platforms = lib.platforms.linux;
  };

}
