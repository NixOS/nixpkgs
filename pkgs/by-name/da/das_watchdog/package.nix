{
  lib,
  stdenv,
  fetchFromGitHub,
  libgtop,
  xmessage,
  pkg-config,
}:

stdenv.mkDerivation {
  pname = "das_watchdog";
  version = "0-unstable-2015-09-12";

  src = fetchFromGitHub {
    owner = "kmatheussen";
    repo = "das_watchdog";
    rev = "5ac0db0b98e5b4e690aca0aa7fb6ec60ceddcb06";
    sha256 = "sha256-eacUn/gYCEHtHdQf3lBPYvY3kfN3Bik7AolAPpbbwQs=";
  };

  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail 'which xmessage' 'echo ${lib.getExe xmessage}'
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libgtop
    xmessage
  ];

  installPhase = ''
    mkdir -p $out/bin/
    cp das_watchdog $out/bin/
    cp test_rt $out/bin/
  '';

  meta = {
    homepage = "https://github.com/kmatheussen/das_watchdog";
    description = "General watchdog for the linux operating system";
    longDescription = ''
      It should run in the background at all times to ensure a realtime process
      won't hang the machine.";
    '';
    license = lib.licenses.free;
    maintainers = [ lib.maintainers.magnetophon ];
    platforms = lib.platforms.linux;
  };
}
