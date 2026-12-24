{
  appimageTools,
  desktop-file-utils,
  fetchurl,
  lib,
  nix-update-script,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "heynote";
  version = "2.9.1";

  src = fetchurl {
    url = "https://github.com/heyman/heynote/releases/download/v${finalAttrs.version}/Heynote_${finalAttrs.version}_x86_64.AppImage";
    hash = "sha256-37as29Jh5Xz3nEW5aryD52puqaCiAxlMBs+aRIZbbU8=";
  };

  nativeBuildInputs = [ desktop-file-utils ];

  extraInstallCommands = ''
    mkdir -p $out/share/licenses/heynote
    install -D ${finalAttrs.contents}/heynote.png -t $out/share/icons/hicolor/512x512/apps
    cp ${finalAttrs.contents}/heynote.desktop $out
    # verify binary is present
    stat $out/bin/heynote
    desktop-file-install --dir $out/share/applications \
    --set-key Exec --set-value heynote \
    --set-key Comment --set-value "Heynote" \
    --delete-original $out/heynote.desktop
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    mainProgram = "heynote";
    description = "Dedicated scratchpad for developers";
    homepage = "https://heynote.com/";
    changelog = "https://github.com/heyman/heynote/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      commons-clause
    ];
    maintainers = with lib.maintainers; [ jasoncrevier ];
    platforms = lib.platforms.x86_64;
  };
})
