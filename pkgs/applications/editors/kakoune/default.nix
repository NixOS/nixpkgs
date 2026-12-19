{
  lib,
  stdenv,
  glibcLocalesUtf8,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kakoune-unwrapped";
  version = "2026.05.21";
  src = fetchFromGitHub {
    repo = "kakoune";
    owner = "mawww";
    rev = "v${finalAttrs.version}";
    hash = "sha256-4nhhvq871mgbpKYhAAVkIi2+MaO1jlt3d3lIXNGkh6I=";
  };

  makeFlags = [
    "debug=no"
    "os=${stdenv.hostPlatform.uname.system}"
    "CXX=${stdenv.cc.targetPrefix}c++"
    "PREFIX=${placeholder "out"}"
  ];

  postPatch = ''
    echo "v${finalAttrs.version}" >.version
  '';

  enableParallelBuilding = true;

  doCheck = true;
  preCheck = "export LC_ALL=en_US.UTF-8";
  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isGnu [ glibcLocalesUtf8 ];

  postInstall = ''
    # make share/kak/autoload a directory, so we can use symlinkJoin with plugins
    cd "$out/share/kak"
    autoload_target=$(readlink autoload)
    rm autoload
    mkdir autoload
    ln -s --relative "$autoload_target" autoload
  '';

  meta = {
    homepage = "http://kakoune.org/";
    description = "Vim inspired text editor";
    license = lib.licenses.publicDomain;
    mainProgram = "kak";
    maintainers = with lib.maintainers; [ philiptaron ];
    platforms = lib.platforms.unix;
  };
})
