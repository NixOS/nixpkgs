{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation rec {
  pname = "zsh-ai";
  version = "0.11.5";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "matheusml";
    repo = "zsh-ai";
    rev = "v${version}";
    sha256 = "sha256-oEEY/sec0uAmaqx1Y5lD/6NHOuJveB62sarIc8I1yys=";
  };

  installPhase = ''
    runHook preInstall

    install -D -m644 zsh-ai.plugin.zsh $out/share/zsh-ai/zsh-ai.plugin.zsh
    cp -r lib $out/share/zsh-ai/

    runHook postInstall
  '';

  meta = {
    description = "Natural language shell command generator for Zsh using AI";
    homepage = "https://github.com/matheusml/zsh-ai";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ _2hexed ];
  };
}
