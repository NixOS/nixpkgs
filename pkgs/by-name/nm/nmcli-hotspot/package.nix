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
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nmcli-hotspot";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "varchargvg";
    repo = "nmcli-hotspot";
    tag = finalAttrs.version;
    hash = "sha256-YIjHf0yMZZBmsCtNXIim9kZrQI/TZ/xHZcyXAEzo/j8=";
  };

  nativeBuildInputs = [ makeWrapper ];

  makeFlags = [
    "-f"
    "MakeFile"
    "PREFIX=${placeholder "out"}"
  ];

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

  meta = {
    description = "NetworkManager-native virtual Wi-Fi AP manager for single-card hotspot sharing";
    homepage = "https://github.com/varchargvg/nmcli-hotspot";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "nmcli-hotspot";
    maintainers = with lib.maintainers; [ varchargvg ];
  };
})
