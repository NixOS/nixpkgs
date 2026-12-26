{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "uni-algo";
  version = "1.7.0";

  src = fetchFromGitHub {
    owner = "jhtrace";
    repo = "uni-algo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Vqpb5w+abpn0ayUi2IZiwQqKi3VbV52rbXDE0DxfyAw=";
  };

  nativeBuildInputs = [ cmake ];

  meta = {
    description = "Unicode Algorithms Implementation for C/C++";
    homepage = "https://github.com/jhtrace/uni-algo";
    license = with lib.licenses; [
      mit
      unlicense
      unicode-30
    ];
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ typedrat ];
  };
})
