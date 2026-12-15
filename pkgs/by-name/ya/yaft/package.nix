{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.2.9";
  pname = "yaft";

  outputs = [
    "out"
    "terminfo"
  ];

  src = fetchFromGitHub {
    owner = "uobikiemukot";
    repo = "yaft";
    rev = "v${finalAttrs.version}";
    sha256 = "0l1ig8wm545kpn4l7186rymny83jkahnjim290wsl7hsszfq1ckd";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    ncurses # tic
  ];

  buildInputs = [
    bashNonInteractive # Shebang of bin/yaft_wall
  ];

  installFlags = [
    "PREFIX=$(out)"
    "MANPREFIX=$(out)/share/man"
  ];

  postInstall = ''
    mkdir -p $out/nix-support $terminfo/share
    mv $out/share/terminfo $terminfo/share/
    echo "$terminfo" >> $out/nix-support/propagated-user-env-packages
  '';

  meta = {
    homepage = "https://github.com/uobikiemukot/yaft";
    description = "Yet another framebuffer terminal";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.matthiasbeyer ];
    platforms = with lib.platforms; linux;
  };
})
