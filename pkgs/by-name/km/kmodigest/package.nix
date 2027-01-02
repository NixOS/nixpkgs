{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kmodigest";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "emilazy";
    repo = "boot-security-tools";
    tag = "kmodigest/v${finalAttrs.version}";
    hash = "sha256-ZyAP7phTDvBiMyHaNLCjrVhu69iybBcc93ShO5IkKv0=";
  };

  cargoHash = "sha256-W5Sg86mnoVvvtkT/tHI644GkR+kPATwIRMOi89A+RU8=";

  buildAndTestSubdir = "kmodigest";

  useNextest = true;

  cargoTestFlags = [ "--max-fail=all" ];

  strictDeps = true;

  __structuredAttrs = true;

  meta = {
    description = "Tool to produce deterministic Linux kernel module signatures and certificates";
    homepage = "https://github.com/emilazy/boot-security-tools/tree/main/kmodigest";
    license = lib.licenses.blueOak100;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    teams = [ lib.teams.boot-security ];
    mainProgram = "kmodigest";
  };
})
