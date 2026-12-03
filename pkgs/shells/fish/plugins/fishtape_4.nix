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
    hash = "sha256-1cf5ahiv5yrwc9zxv3ifqz764b0arndjbzz57zwwr2qrfb9l94dz";
  };

  checkFunctionDirs = [ "./functions" ]; # fishtape is introspective
  checkPhase = ''
    fishtape tests/*.fish
  '';

  meta = {
    description = "100% pure-Fish test runner";
    homepage = "https://github.com/jorgebucaran/fishtape";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
