{
  lib,
  stdenv,
  fetchFromGitHub,
  beamPackages,
  pam,
  perl,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yaws";
  version = "2.4.0";

  src = fetchFromGitHub {
    owner = "erlyaws";
    repo = "yaws";
    rev = "yaws-${finalAttrs.version}";
    hash = "sha256-ib1HrJtxi006IHQPlbZiRVWDG9yHk69Azp8qOvSth4k=";
  };

  configureFlags = [ "--with-extrainclude=${pam}/include/security" ];

  nativeBuildInputs = [ autoreconfHook ];
  buildInputs = [
    beamPackages.erlang
    pam
    perl
  ];

  postInstall = ''
    sed -i "s#which #type -P #" $out/bin/yaws
  '';

  meta = {
    description = "Webserver for dynamic content written in Erlang";
    mainProgram = "yaws";
    homepage = "https://github.com/erlyaws/yaws";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };

})
