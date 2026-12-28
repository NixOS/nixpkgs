{ python3 }:

let
  python = python3.override {
    self = python;
    packageOverrides = final: prev: {
      # sendspin 9.1.0 requires aiosendspin~=10.2.2 and aiosendspin-mpris~=2.1.1,
      # later major versions renamed or removed models it imports
      aiosendspin = prev.aiosendspin.overridePythonAttrs (old: rec {
        version = "10.2.2";
        src = old.src.override {
          tag = version;
          hash = "sha256-Y8DXmuoQHXA3dtnQVGjp0sQX3R4NYjQVU2JtpsorqRQ=";
        };
        dependencies = old.dependencies ++ [ final.orjson ];
      });

      aiosendspin-mpris = prev.aiosendspin-mpris.overridePythonAttrs (old: rec {
        version = "2.1.1";
        src = old.src.override {
          tag = "v${version}";
          hash = "sha256-hOF6rTm0pppk+J7tTVaLDK5C1ofGXz1YU6RVGm92geQ=";
        };
        # pyproject.toml already has the right version, pyprojectVersionPatchHook would fail
        nativeBuildInputs = [ ];
      });
    };
  };
in
with python.pkgs;
toPythonApplication sendspin
