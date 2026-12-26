{
  callPackage,
  fetchurl,
  lib,
  nix-update-script,
  stdenvNoCC,
}:

let
  inherit (stdenvNoCC.hostPlatform) isDarwin system;

  pname = "nuvio-desktop";
  version = "0.1.45-beta";

  passthru = {
    sources = {
      x86_64-linux = fetchurl {
        url = "https://github.com/NuvioMedia/NuvioDesktop/releases/download/${version}/Nuvio-Linux-x86_64-${version}.AppImage";
        hash = "sha256-/O3Whkr2+6ZDdxrLjMFYf5A5+L94C1TNnGJpFI1LEmA=";
      };
      aarch64-darwin = fetchurl {
        url = "https://github.com/NuvioMedia/NuvioDesktop/releases/download/${version}/Nuvio-macOS-arm64-${version}.dmg";
        hash = "sha256-Y0gnbiw+gsPIk0afiqdTQsvQhF4mgp8iaUmWAD3DAiY=";
      };
    };

    updateScript = nix-update-script {
      extraArgs = [
        "--use-github-releases" # remove after `-beta` version suffix is gone
        "--override-filename"
        "pkgs/by-name/nu/nuvio-desktop/package.nix"
      ]
      ++ lib.concatMap (platform: [
        "--subpackage"
        "sources.${platform}"
      ]) meta.platforms;
    };
  };

  meta = {
    changelog = "https://github.com/NuvioMedia/NuvioDesktop/releases/tag/${version}";
    description = "Modern media organizer for movies and TV shows";
    homepage = "https://github.com/NuvioMedia/NuvioDesktop";
    license = lib.licenses.gpl3Plus;
    mainDarwinApp = "Nuvio.app";
    mainProgram = "nuvio";
    maintainers = with lib.maintainers; [ getpsyched ];
    platforms = lib.attrNames passthru.sources;
    sourceProvenance = with lib.sourceTypes; [
      binaryNativeCode
      binaryBytecode
    ];
  };
in
callPackage (if isDarwin then ./darwin.nix else ./linux.nix) {
  inherit
    pname
    version
    passthru
    meta
    ;

  src = passthru.sources.${system} or (throw "Unsupported system: ${system}");
}
