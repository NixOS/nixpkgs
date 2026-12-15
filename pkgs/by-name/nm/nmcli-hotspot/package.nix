{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  iw,
  iproute2,
  networkmanager,
  iptables,
  procps,
}:


stdenv.mkDerivation (finalAttrs: {
  pname = "nmcli-hotspot";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "varchargvg";
    repo = "nmcli-hotspot";
    rev = "6f0f79b35b1917821e07a15fc0b46608f9e509f3";
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  nativeBuildInputs = [ makeWrapper ];

  strictDeps = true;
  __structuredAttrs = true;

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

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
    platforms = lib.platforms.linux;
    mainProgram = "nmcli-hotspot";
    maintainers = with lib.maintainers; [ varchargvg ];
  };
})
