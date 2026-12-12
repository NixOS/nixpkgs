{
  cmake,
  fetchFromGitHub,
  lib,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "quill-log";
  version = "14.1.0";

  src = fetchFromGitHub {
    owner = "odygrd";
    repo = "quill";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pCnaCzNggjIpm/UIBZ5X/p7HB59yaujaKwUPaBakWGA=";
  };

  nativeBuildInputs = [ cmake ];

  meta = {
    homepage = "https://github.com/odygrd/quill";
    changelog = "https://github.com/odygrd/quill/releases/tag/v${finalAttrs.version}";
    downloadPage = "https://github.com/odygrd/quill";
    description = "Easy-to-use, low-latency asynchronous C++17 logging and metrics library";
    platforms = lib.platforms.all;
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.odygrd ];
  };
})
