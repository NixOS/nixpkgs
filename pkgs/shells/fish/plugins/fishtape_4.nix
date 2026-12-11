{
  lib,
  buildFishPlugin,
  fetchFromGitHub,
}:
buildFishPlugin (finalAttrs: {
  pname = "fishtape";
  version = "4.1.1";

  src = fetchFromGitHub {
    owner = "jorgebucaran";
    repo = "fishtape";
    tag = finalAttrs.version;
    hash = "sha256-kkbAUDPC+PfqzzgLUEwazK70lBjda8XCh22WSg8Ip+Q=";
  };

  checkFunctionDirs = [ "./functions" ]; # fishtape is introspective
  checkPhase = ''
    fishtape tests/*.fish
  '';

  meta = {
    description = "100% pure-Fish test runner";
    homepage = "https://github.com/jorgebucaran/fishtape";
    license = lib.licenses.mit;
    changelog = "https://github.com/jorgebucaran/fishtape/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [ edouard-lopez ];

  };
})
