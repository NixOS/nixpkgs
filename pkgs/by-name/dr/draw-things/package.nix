{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "draw-things";
  version = "26.1123.0";

  src = fetchurl rec {
    # The CDN path carries the first eight hex digits of the archive's SHA-256.
    url = "https://static.drawthings.ai/DrawThings-${finalAttrs.version}-${lib.substring 0 8 sha256}.zip";
    sha256 = "5b18d53906bf29c7c6c98949e57c23f91af35a2e503def92b37620968e7a7ea0";
  };

  sourceRoot = ".";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications" "$out/bin"
    mv "Draw Things.app" "$out/Applications/"
    ln -s "$out/Applications/Draw Things.app/Contents/MacOS/DrawThings" \
      "$out/bin/draw-things"

    runHook postInstall
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "On-device AI image and video generator";
    longDescription = ''
      Draw Things runs diffusion models locally on macOS to generate images
      and videos. It supports text-to-image, image-to-image, inpainting,
      outpainting, ControlNet, LoRA and custom models.
    '';
    homepage = "https://drawthings.ai/";
    downloadPage = "https://drawthings.ai/downloads/";
    changelog = "https://drawthings.ai/downloads/";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    mainProgram = "draw-things";
    maintainers = with lib.maintainers; [ dfjay ];
    platforms = lib.platforms.darwin;
  };
})
