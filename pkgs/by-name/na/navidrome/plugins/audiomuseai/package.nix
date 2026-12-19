{
  buildPackages,
  lib,
  fetchFromGitHub,
  buildNavidromeGoPlugin,
  # Set this when the deployment controls the AudioMuse API endpoint.
  httpHosts ? null,
}:
assert lib.assertMsg (
  httpHosts == null
  || (
    httpHosts != [ ] && lib.all (host: builtins.isString host && host != "" && host != "*") httpHosts
  )
) "audiomuseai: httpHosts must contain one or more explicit host patterns";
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

  # Navidrome packages the manifest from the build tree. Keep the upstream
  # wildcard for user-configured API endpoints by default.
  postPatch = lib.optionalString (httpHosts != null) ''
    ${lib.getExe buildPackages.jq} -e --argjson hosts ${lib.escapeShellArg (builtins.toJSON httpHosts)} '
      if .permissions.http.requiredHosts == ["*"] then
        .permissions.http.requiredHosts = $hosts
      else
        error("unexpected upstream HTTP permissions")
      end
    ' manifest.json > manifest.json.tmp
    mv manifest.json.tmp manifest.json
  '';

  meta = {
    changelog = "https://github.com/NeptuneHub/AudioMuse-AI-NV-plugin/releases/tag/v${finalAttrs.version}";
    description = "Navidrome plugin that integrates core AudioMuse-AI features into the Navidrome frontend.";
    homepage = "https://github.com/NeptuneHub/AudioMuse-AI-NV-plugin";
    license = lib.licenses.agpl3Only;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
})
