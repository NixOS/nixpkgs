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

let
  runtimePath = lib.makeBinPath [
    iw
    iproute2
    networkmanager
    iptables
    procps
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nmcli-hotspot";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "varchargvg";
    repo = "nmcli-hotspot";
    tag = "v${finalAttrs.version}";
    hash = "";
  };

  nativeBuildInputs = [ makeWrapper ];

  installFlags = [ "PREFIX=$(out)" ];

  postInstall = ''
    wrapProgram $out/bin/nmcli-hotspot \
      --prefix PATH : ${runtimePath}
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
