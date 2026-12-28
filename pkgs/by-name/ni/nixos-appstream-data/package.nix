{
  appstream,
  fetchFromGitHub,
  lib,
  nix-update-script,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nixos-appstream-data";
  version = "0-unstable-2026-05-27";
  __structuredAttrs = true;

  # The Nix Software Center depends on the update-icons branch of this fork,
  # which provides the AppStream catalog layout and icons that it expects.
  src = fetchFromGitHub {
    owner = "bahrom04-lab";
    repo = "nixos-appstream-data-fork";
    rev = "a76fc5b7a61bca4f7a0b6890eb1aa22169a692d0";
    hash = "sha256-XvfEuWs3XglA8F8pcZJs6Dt2HGTUEOrldkbZ+LKWcaw=";
  };

  strictDeps = true;

  nativeBuildInputs = [ appstream ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # The script uses the non-POSIX local keyword, so run it with bash.
    bash ./updated_build.sh all

    install -d $out/share/app-info/{icons/nixos,xmls}
    install -m644 dest/*.gz $out/share/app-info/xmls/
    cp -r dest/icons/64x64 dest/icons/128x128 $out/share/app-info/icons/nixos/

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch=update-icons" ];
  };

  meta = {
    description = "AppStream metadata and icons for packages in NixOS";
    homepage = "https://github.com/bahrom04-lab/nixos-appstream-data-fork";
    license = lib.licenses.free; # metadata files are under their respective licenses
    maintainers = with lib.maintainers; [
      bahrom04
      vlinkz
    ];
    platforms = lib.platforms.linux;
  };
})
