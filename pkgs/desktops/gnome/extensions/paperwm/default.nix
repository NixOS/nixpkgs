{
  stdenvNoCC,
  fetchFromGitHub,
  glib,
  nix-update-script,
  lib,
  bash,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "paperwm";
  version = "51.0.0";

  src = fetchFromGitHub {
    owner = "paperwm";
    repo = "PaperWM";
    tag = "v${finalAttrs.version}";
    hash = "sha256-m01roFOC/iGHWlKer6X/Qn+MWDl6NJ1YG0KPz3IiqH4=";
  };

  buildPhase = ''
    runHook preBuild
    make schemas/gschemas.compiled
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/gnome-shell/extensions/${finalAttrs.passthru.extensionUuid}"
    cp -r *.js *.json *.css *.ui schemas/ resources/ config/ "$out/share/gnome-shell/extensions/${finalAttrs.passthru.extensionUuid}"
    runHook postInstall
  '';

  nativeBuildInputs = [ glib ];
  makeFlags = [ "SHELL=${lib.getExe bash}" ];

  passthru = {
    extensionUuid = "paperwm@paperwm.github.com";
    extensionPortalSlug = "paperwm";
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Tiled scrollable window management for GNOME Shell";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ Merded ];
    platforms = lib.platforms.linux;
    homepage = "https://github.com/paperwm/PaperWM";
  };
})
