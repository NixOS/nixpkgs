{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  installFonts,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "moonotype";
  version = "1.6.0";
  __structuredAttrs = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "Cherry";
    repo = "moonotype";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8qKhACEND1Z7RawVP4UYfpCZUol8BU9m6LE12N1X73I=";
  };

  npmDepsHash = "sha256-Kf1ZQYLr294+FvOEzx+uRvdUqguW2/tLjMvVXT74yFA=";

  nativeBuildInputs = [ installFonts ];

  dontNpmInstall = true;

  # Remove the cache-busted duplicate generated for the website
  preInstall = ''
    cd dist
    rm -f moonotype.*.woff2
  '';

  postInstall = ''
    install -Dm644 OFL.txt -t "$out/share/doc/moonotype"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Font that runs Lua";
    homepage = "https://github.com/Cherry/moonotype";
    changelog = "https://github.com/Cherry/moonotype/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      mit
      ofl
    ];
    maintainers = with lib.maintainers; [ drupol ];
  };
})
