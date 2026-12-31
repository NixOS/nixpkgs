{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
  removeReferencesTo,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.6.6";
  pname = "game-music-emu";

  src = fetchFromGitHub {
    owner = "libgme";
    repo = "game-music-emu";
    tag = finalAttrs.version;
    hash = "sha256-glkYK9mb5cwO/1O+MW6iZEeZRu65uXfeQ/g8mV9cmdU=";
  };

  nativeBuildInputs = [
    cmake
    removeReferencesTo
  ];
  buildInputs = [ zlib ];

  strictDeps = true;

  # It used to reference it, in the past, but thanks to the postFixup hook, now
  # it doesn't.
  outputChecks.out.disallowedReferences = [ stdenv.cc.cc ];

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    remove-references-to -t ${stdenv.cc.cc} "$(readlink -f $out/lib/libgme.so)"
  '';

  __structuredAttrs = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/libgme/game-music-emu/";
    description = "Collection of video game music file emulators";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ iedame ];
  };
})
