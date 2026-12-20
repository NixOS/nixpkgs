{
  buildGoModule,
  fetchFromGitHub,
  lib,
  libxi,
  libxrandr,
  libxt,
  libxtst,
}:

buildGoModule (finalAttrs: {
  pname = "remote-touchpad";
  version = "1.5.6";

  src = fetchFromGitHub {
    owner = "unrud";
    repo = "remote-touchpad";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-kQg0dwWqvR5MTxIVw/2VXnL4JqNx1JHU9ec0o7hnwBs=";
  };

  buildInputs = [
    libxi
    libxrandr
    libxt
    libxtst
  ];
  tags = [ "portal,x11" ];

  vendorHash = "sha256-cCfIdWvSWFddaF1k8tpXsB1l2hwJ0kyfnpZBPcf6aDM=";

  meta = {
    description = "Control mouse and keyboard from the web browser of a smartphone";
    mainProgram = "remote-touchpad";
    homepage = "https://github.com/unrud/remote-touchpad";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ schnusch ];
    platforms = lib.platforms.linux;
  };
})
