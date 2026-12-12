{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.3.0";
  pname = "nanomsg";

  src = fetchFromGitHub {
    owner = "nanomsg";
    repo = "nanomsg";
    tag = finalAttrs.version;
    hash = "sha256-AypUUWPC/LZhOZfkDHkMVsu7gLLIWGBOk3uqxMp6qUM=";
  };

  nativeBuildInputs = [ cmake ];

  meta = {
    description = "Socket library that provides several common communication patterns";
    homepage = "https://nanomsg.org/";
    license = lib.licenses.mit;
    mainProgram = "nanocat";
    platforms = lib.platforms.unix;
  };
})
