{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  freetype,
  libx11,
  libxi,
  libxt,
  libxft,
}:

stdenv.mkDerivation {
  pname = "deadpixi-sam-unstable";
  version = "2020-07-14";

  src = fetchFromGitHub {
    owner = "deadpixi";
    repo = "sam";
    rev = "5d8acb35d78c327d76f00a54857cbd566ed9bc11";
    sha256 = "sha256-+vRh6nDPc3UnmEdqROHRel5Te0h5m4eiaERs492xciQ=";
  };

  postPatch = ''
    substituteInPlace config.mk.def \
      --replace "/usr/include/freetype2" "${freetype.dev}/include/freetype2" \
      --replace "CC=gcc" "CC=${stdenv.cc.targetPrefix}cc" \
      --replace "RXPATH=/usr/bin/ssh" "RXPATH=ssh"
  '';

  env.CFLAGS = "-D_DARWIN_C_SOURCE";
  makeFlags = [ "DESTDIR=$(out)" ];
  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    bashNonInteractive # Shebang of ssam
    libx11
    libxi
    libxt
    libxft
  ];
  # build fails when run in parallel
  enableParallelBuilding = false;

  postInstall = ''
    substituteInPlace deadpixi-sam.desktop \
      --replace "accessories-text-editor" "$out/share/icons/hicolor/scalable/apps/sam.svg"
    mkdir -p $out/share/applications
    mkdir -p $out/share/icons/hicolor/scalable/apps
    mv deadpixi-sam.desktop $out/share/applications
    mv sam.svg $out/share/icons/hicolor/scalable/apps
  '';

  meta = {
    # last successful hydra build on darwin was in 2023
    broken = stdenv.hostPlatform.isDarwin;
    homepage = "https://github.com/deadpixi/sam";
    description = "Updated version of the sam text editor";
    license = lib.licenses.lpl-102;
    maintainers = with lib.maintainers; [ ramkromberg ];
    platforms = lib.platforms.unix;
  };
}
