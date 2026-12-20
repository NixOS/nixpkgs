{
  lib,
  fetchFromCodeberg,
  buildGoModule,
  tailwindcss_4,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "rimgo";
  version = "2.1.0";

  src = fetchFromCodeberg {
    owner = "rimgo";
    repo = "rimgo";
    rev = "v${finalAttrs.version}";
    hash = "sha256-0c8UpYQ4Of2OuWAJHcO3d5ve/h9gdFlM0H2JQ14GAOk=";
  };

  vendorHash = "sha256-vxUImemG6rvcjoS/YResGhj45L3UoQ0b9+QBWQ2xc3k=";

  nativeBuildInputs = [ tailwindcss_4 ];

  preBuild = ''
    tailwindcss -i static/tailwind.css -o static/app.css -m
  '';

  ldflags = [
    "-s"
    "-w"
    "-X codeberg.org/rimgo/rimgo/pages.VersionInfo=${finalAttrs.version}"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Alternative frontend for Imgur";
    homepage = "https://codeberg.org/rimgo/rimgo";
    license = lib.licenses.agpl3Only;
    mainProgram = "rimgo";
    maintainers = with lib.maintainers; [ quantenzitrone ];
  };
})
