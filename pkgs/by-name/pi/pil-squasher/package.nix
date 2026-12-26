{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation {
  pname = "pil-squasher";
  version = "0-unstable-2024-06-11";

  src = fetchFromGitHub {
    owner = "linux-msm";
    repo = "pil-squasher";
    rev = "3c9f8b8756ba6e4dbf9958570fd4c9aea7a70cf4";
    hash = "sha256-MEW85w3RQhY3tPaWtH7OO22VKZrjwYUWBWnF3IF4YC0=";
  };

  makeFlags = [ "prefix=${placeholder "out"}" ];

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Convert split mdt + b%02d files into an mbn file";
    homepage = "https://github.com/linux-msm/pil-squasher";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "pil-squasher";
    platforms = lib.platforms.linux;
  };
}
