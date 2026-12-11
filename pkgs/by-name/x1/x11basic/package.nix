{
  lib,
<<<<<<< HEAD
<<<<<<< HEAD
  gcc13Stdenv,
=======
<<<<<<< HEAD
  gcc13Stdenv,
=======
  stdenv,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  stdenv,
=======
  gcc13Stdenv,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  fetchFromCodeberg,
  autoreconfHook,
  fig2dev,
  readline,
  libx11,
  bluez,
  SDL2,
}:

<<<<<<< HEAD
<<<<<<< HEAD
gcc13Stdenv.mkDerivation (finalAttrs: {
=======
<<<<<<< HEAD
gcc13Stdenv.mkDerivation (finalAttrs: {
=======
stdenv.mkDerivation (finalAttrs: {
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
stdenv.mkDerivation (finalAttrs: {
=======
gcc13Stdenv.mkDerivation (finalAttrs: {
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pname = "x11basic";
  version = "1.28-65";

  src = fetchFromCodeberg {
    owner = "kollo";
    repo = "X11Basic";
    tag = finalAttrs.version;
    hash = "sha256-07sRUFKJ4CYMtQhRu18PElvNQN2DyKkRJUt7oIhenkA=";
  };

  sourceRoot = "${finalAttrs.src.name}/src";

  postPatch = ''
    chmod -R u+w examples/compiler
    substituteInPlace configure.in \
      --replace-fail "main(foo)" "int main(int foo)"
  '';

  nativeBuildInputs = [
    autoreconfHook
    fig2dev
  ];

  buildInputs = [
    readline
    libx11
    SDL2
    bluez
  ];

  configureFlags = [
    "--with-bluetooth"
    "--with-usb"
    "--with-readline"
    "--with-sdl"
    "--with-x"
    "--enable-cryptography"
  ];

  preInstall = ''
    touch x11basic.{eps,svg}
    mkdir -p $out/{bin,lib}
    mkdir -p $out/share/{applications,icons/hicolor/scalable/apps}
    cp -r ../examples $out/share/.
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # heavily assumes that unspecified arguments in prototypes allow arbitrary
  # parameters, which is broken by c23. cannot be set via CFLAGS, as aspects of
  # the install do not respect this.
  env.NIX_CFLAGS_COMPILE = "-std=gnu17";

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  meta = {
    homepage = "https://x11-basic.codeberg.page";
    description = "Basic interpreter and compiler with graphics capabilities";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ edwtjo ];
    platforms = lib.platforms.unix;
  };
})
