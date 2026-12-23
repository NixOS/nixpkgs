{
  alsa-lib,
  buildGoModule,
  fetchFromGitHub,
  pkg-config,
  stdenv,
  flac,
  lib,
  libmpg123,
  libogg,
  libvorbis,
}:
buildGoModule (finalAttrs: {
  pname = "lazyspotify-librespot";
  version = "0.10.8.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dubeyKartikay";
    repo = "go-librespot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+XqZ3l8X+JZkaWDn3SKBthX2sNmv3rKyK1dxJP796Gs=";
  };

  vendorHash = "sha256-kpmixh5yl0cMgdoMV09XkXSN3w265r+Q+VuzqTZ+NsY=";

  subPackages = [ "cmd/daemon" ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    flac
    libmpg123
    libogg
    libvorbis
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
  ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/devgianlu/go-librespot.version=v${finalAttrs.version}"
  ];

  # rename the generic daemon binary for identification
  postInstall = ''
    install -Dm755 $out/bin/daemon $out/bin/lazyspotify-librespot
    rm $out/bin/daemon
  '';

  meta = {
    description = "Librespot daemon tailored for lazyspotify";
    mainProgram = "lazyspotify-librespot";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ eConnah ];
  };
})
