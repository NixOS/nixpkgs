{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nixos-channelstatus";
  version = "1.1.1";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "DocBrown101";
    repo = "org.kde.plasma.nixos.channelstatus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sTZW9M76+NXcChIDFRygvmWz9El+A6+sIYpqRYOCB50=";
  };

  sourceRoot = "${finalAttrs.src.name}/src";

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    widgetDir="$out/share/plasma/plasmoids/org.kde.plasma.nixos.channelstatus"
    mkdir -p "$widgetDir"
    cp -r . "$widgetDir/"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Plasma/Applet for KDE to show the status of NixOS channels";
    homepage = "https://github.com/DocBrown101/org.kde.plasma.nixos.channelstatus";
    changelog = "https://github.com/DocBrown101/org.kde.plasma.nixos.channelstatus/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drupol ];
    platforms = lib.platforms.all;
  };
})
