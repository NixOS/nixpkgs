{
  lib,
  fetchFromGitHub,
  buildGoModule,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "hysteria";
  version = "2.14.1";

  src = fetchFromGitHub {
    owner = "HyNetworks";
    repo = "hysteria";
    rev = "app/v${finalAttrs.version}";
    hash = "sha256-qsVYWf8yZvASLbid37Gw5IT7jyIctNC9q1xZHr2PYiE=";
  };

  vendorHash = "sha256-JZyBaXuZ7ial8RpYIJ7b15Pdc3YPjgQ6s9POT5AEXkE=";
  proxyVendor = true;

  ldflags =
    let
      cmd = "github.com/apernet/hysteria/app/cmd";
    in
    [
      "-s"
      "-w"
      "-X ${cmd}.appVersion=${finalAttrs.version}"
      "-X ${cmd}.appType=release"
    ];

  postInstall = ''
    mv $out/bin/app $out/bin/hysteria
  '';

  # Network required
  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Feature-packed proxy & relay utility optimized for lossy, unstable connections";
    homepage = "https://github.com/HyNetworks/hysteria";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ oluceps ];
    mainProgram = "hysteria";
  };
})
