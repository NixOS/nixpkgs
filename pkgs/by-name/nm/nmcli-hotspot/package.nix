{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  iw,
  iproute2,
  networkmanager,
  iptables,
  procps,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nmcli-hotspot";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "varchargvg";
    repo = "nmcli-hotspot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  nativeBuildInputs = [ makeWrapper ];

  installFlags = [ "PREFIX=$(out)" ];

  postInstall = ''
    wrapProgram $out/bin/nmcli-hotspot \
      --prefix PATH : ${
        lib.makeBinPath [
          iw
          iproute2
          networkmanager
          iptables
          procps
        ]
      }
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "NetworkManager-native virtual Wi-Fi AP manager for single-card hotspot sharing";
    homepage = "https://github.com/varchargvg/nmcli-hotspot";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ varchargvg ];
    platforms = lib.platforms.linux;
    mainProgram = "nmcli-hotspot";
  };
})
