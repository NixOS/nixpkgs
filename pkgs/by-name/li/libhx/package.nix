{
  lib,
  stdenv,
  fetchFromCodeberg,
  autoreconfHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libhx";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.7";
=======
<<<<<<< HEAD
  version = "5.7";
=======
  version = "5.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.8";
=======
  version = "5.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromCodeberg {
    tag = "v${finalAttrs.version}";
    owner = "jengelh";
    repo = "libhx";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-F3uRbM5MHZscA0bQWZ3TzidTVjXoKaaR+7lqnbnsDiU=";
=======
<<<<<<< HEAD
    hash = "sha256-F3uRbM5MHZscA0bQWZ3TzidTVjXoKaaR+7lqnbnsDiU=";
=======
    hash = "sha256-Rh/3HczWN2VhNqiWveNvCRAktPVsFRD1VyZmyZSRf5Q=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Rh/3HczWN2VhNqiWveNvCRAktPVsFRD1VyZmyZSRf5Q=";
=======
    hash = "sha256-F3uRbM5MHZscA0bQWZ3TzidTVjXoKaaR+7lqnbnsDiU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [ autoreconfHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://inai.de/projects/libhx/";
    longDescription = ''
      libHX is a C library (with some C++ bindings available) that provides data structures
      and functions commonly needed, such as maps, deques, linked lists, string formatting
      and autoresizing, option and config file parsing, type checking casts and more.
    '';
    changelog = "https://codeberg.org/jengelh/libhx/src/branch/master/doc/changelog.rst";
    maintainers = with lib.maintainers; [ chillcicada ];
    platforms = lib.platforms.linux;
    license = with lib.licenses; [
      gpl3
      lgpl21Plus
      mit
    ];
  };
})
