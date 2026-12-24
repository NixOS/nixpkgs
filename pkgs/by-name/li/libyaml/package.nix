{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libyaml";
  version = "0.2.7";

  src = fetchFromGitHub {
    owner = "yaml";
    repo = "libyaml";
    rev = finalAttrs.version;
    sha256 = "sha256-mcCXpkiiZLQd7ruzKacIHIWh8WiNcdOgWEE4JZk7Ghw=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [ autoreconfHook ];

  strictDeps = true;

  __structuredAttrs = true;

  meta = {
    homepage = "https://pyyaml.org/";
    description = "YAML 1.1 parser and emitter written in C";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
})
