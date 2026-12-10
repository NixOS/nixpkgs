{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hextazy";
  version = "0.8.7";

  src = fetchFromGitHub {
    owner = "0xfalafel";
    repo = "hextazy";
    tag = finalAttrs.version;
    hash = "sha256-nNbtUCO4i8DkDhcu6mHrreEick4udM+64vsm0qVjK40=";
  };

  cargoHash = "sha256-VwFlr9NqG7RzMB0jN2dtIG3VSGQbZ+ZwR5KJZlxJyTk=";

  meta = {
    description = "TUI hexeditor in Rust with colored bytes";
    homepage = "https://github.com/0xfalafel/hextazy";
    changelog = "https://github.com/0xfalafel/hextazy/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ akechishiro ];
    mainProgram = "hextazy";
  };
})
