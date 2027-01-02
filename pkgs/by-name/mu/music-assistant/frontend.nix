{
  lib,
  buildPythonPackage,
  fetchPnpmDeps,
  fetchFromGitHub,
  music-assistant,
  nodejs,
  pnpm_11,
  pnpmConfigHook,
  pyprojectVersionPatchHook,
  roboto,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "music-assistant-frontend";
  version = "2.17.405.post1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "music-assistant";
    repo = "frontend";
    tag = finalAttrs.version;
    hash = "sha256-vEfhv288acx2O5T3oz5EXiywnS7BKn1V2bwnLT+D9j8=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm_11
    pnpmConfigHook
    pyprojectVersionPatchHook
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_11;
    fetcherVersion = 5;
    hash = "sha256-OlO23+8bMpIcZXxfFnuNdbfnpjaNnh6o4iuwbj+MZ0w=";
  };

  build-system = [ setuptools ];

  postPatch = ''
    # The fonts cannot be downloaded in the sandbox, so we must provide them
    substituteInPlace vite.config.ts \
      --replace-fail 'import webfontDownload from "vite-plugin-webfont-dl";' "" \
      --replace-fail 'webfontDownload([
          "https://fonts.googleapis.com/css?family=Roboto:100,300,400,500,700,900&display=swap",
        ]),' ""

    mkdir -p src/styles/fonts
    for font in Thin:100 Light:300 Regular:400 Medium:500 Bold:700 Black:900; do
      name="''${font%:*}"
      weight="''${font#*:}"
      cp ${roboto}/share/fonts/truetype/Roboto-$name.ttf src/styles/fonts/
      cat >> src/styles/style.css <<EOF
    @font-face {
      font-family: "Roboto";
      font-style: normal;
      font-weight: $weight;
      font-display: swap;
      src: url("./fonts/Roboto-$name.ttf") format("truetype");
    }
    EOF
    done
  '';

  preBuild = ''
    pnpm build
  '';

  doCheck = false;

  pythonImportsCheck = [ "music_assistant_frontend" ];

  meta = {
    changelog = "https://github.com/music-assistant/frontend/releases/tag/${finalAttrs.version}";
    description = "Music Assistant frontend";
    homepage = "https://github.com/music-assistant/frontend";
    license = lib.licenses.asl20;
    inherit (music-assistant.meta) maintainers;
  };
})
