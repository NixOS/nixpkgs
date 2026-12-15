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
    tag = finalAttrs.version;
    hash = "sha256-ac6d54e9683e707f65d17b65e09932e6e12e97c0=";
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
