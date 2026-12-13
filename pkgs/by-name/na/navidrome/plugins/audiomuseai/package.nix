{
  lib,
  fetchFromGitHub,
  buildNavidromeGoPlugin,
}:
buildNavidromeGoPlugin (finalAttrs: {
  pname = "audiomuseai";
  version = "12";

  src = fetchFromGitHub {
    owner = "NeptuneHub";
    repo = "AudioMuse-AI-NV-plugin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T+41xeeX4ioz8320cM4ccdjVoORX68cKX1U7jpAB5ao=";
  };

  vendorHash = "sha256-mXes+doBSa5kcfHp1cuzTz30wnyyPN7NLC0iOSL8FDo=";

  meta = {
    changelog = "https://github.com/NeptuneHub/AudioMuse-AI-NV-plugin/releases/tag/v${finalAttrs.version}";
    description = "Navidrome plugin that integrates core AudioMuse-AI features into the Navidrome frontend.";
    homepage = "https://github.com/NeptuneHub/AudioMuse-AI-NV-plugin";
    license = lib.licenses.agpl3Only;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
})
