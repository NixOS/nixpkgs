{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nixosTests,
  nodejs_24,
}:

(buildNpmPackage.override {
  nodejs = nodejs_24;
})
  (finalAttrs: {
    pname = "zwave-js-server";
    version = "3.13.0";

    src = fetchFromGitHub {
      owner = "zwave-js";
      repo = "zwave-js-server";
      rev = finalAttrs.version;
      hash = "sha256-XPJ/t2vUObdbiEmSzY9C0SV9drYA1qU3BAX9bndJmQA=";
    };

    npmDepsHash = "sha256-WgN/f+wCBUHZ/Iay7flqVLMSqqIfAgLiV7sUtTYvoNg=";

    # For some reason the zwave-js dependency is in devDependencies
    npmFlags = [ "--include=dev" ];

    passthru = {
      tests = {
        inherit (nixosTests) zwave-js;
      };
    };

    meta = {
      changelog = "https://github.com/zwave-js/zwave-js-server/releases/tag/${finalAttrs.version}";
      description = "Small server wrapper around Z-Wave JS to access it via a WebSocket";
      license = lib.licenses.asl20;
      homepage = "https://github.com/zwave-js/zwave-js-server";
      maintainers = with lib.maintainers; [
        graham33
        n8henrie
      ];
    };
  })
