{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  versionCheckHook,
  iw,
  iproute2,
  networkmanager,
  iptables,
  procps,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nmcli-hotspot";
  version = "0.1.4";

  src = fetchFromGitHub {
    owner = "varchargvg";
    repo = "nmcli-hotspot";
    tag = finalAttrs.version;
    hash = "sha256-T+81GeJCd6m+rt2OO8XVW9wWVPlTHISNfLdS9r+i3zo=";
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

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "NetworkManager-native virtual Wi-Fi AP manager for single-card hotspot sharing";
    homepage = "https://github.com/varchargvg/nmcli-hotspot";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ varchargvg ];
    mainProgram = "nmcli-hotspot";
    platforms = lib.platforms.linux;
  };
})
