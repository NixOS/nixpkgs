{
  lib,
  buildHomeAssistantComponent,
  curl-cffi,
  fetchFromGitHub,
  fido2,
  srp,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "gcobb321";
  domain = "icloud3";
  version = "3.8.4";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "icloud3";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DF8Zhit9+p9Iu6lzwPvJbsXfbAsAUHhY5j2bM2yZeoc=";
  };

  dependencies = [
    curl-cffi
    fido2
    srp
  ];

  meta = {
    changelog = "https://github.com/gcobb321/icloud3/releases/tag/${finalAttrs.src.tag}";
    description = "Advanced Apple device tracker for Home Assistant";
    homepage = "https://github.com/gcobb321/icloud3";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
})
