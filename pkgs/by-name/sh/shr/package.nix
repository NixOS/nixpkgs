{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "shr";
  version = "0.1.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "henristr";
    repo = "shr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KI+qxsCLxhtwN/GabSFRhBOv5+7hEaz4AYoBXElBYh0=";
  };

  vendorHash = "sha256-Kn4kYlS+Y8+rJ8svfbx9aIDZBbqnh+XcPzKPxBZ9ZUA=";

  ldflags = [ "-s" ];

  meta = {
    description = "simple http file sharing";
    homepage = "https://github.com/henristr/shr";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ henristr ];
    mainProgram = "shr";
  };
})
