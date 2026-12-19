{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "toofan";
  version = "2.5.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "vyrx-dev";
    repo = "toofan";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9p/7SKewWf+KQ5GeW5K0Zl+v2JwgX69OyIkrkMBfcR0=";
  };

  vendorHash = "sha256-YSjJ8NOL97hXZLnfGYIjoKmARv+gWOsv+5qkl9konnA=";

  ldflags = [ "-s" ];

  meta = {
    description = "A minimal, lightning-fast typing TUI for your terminal";
    homepage = "https://github.com/vyrx-dev/toofan";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ gwg313 ];
    mainProgram = "toofan";
  };
})
