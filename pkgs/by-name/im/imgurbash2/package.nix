{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  curl,
  xsel,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "imgurbash2";
  version = "3.3";

  src = fetchFromGitHub {
    owner = "ram-on";
    repo = "imgurbash2";
    rev = finalAttrs.version;
    sha256 = "sha256-7J3LquzcYX0wBR6kshz7VuPv/TftTzKFdWcgsML2DnI=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  installPhase = ''
    mkdir -p $out/bin
    cat <<EOF >$out/bin/imgurbash2
    #!${bashNonInteractive}/bin/bash
    PATH=${
      lib.makeBinPath [
        curl
        xsel
      ]
    }:\$PATH
    EOF
    cat imgurbash2 >> $out/bin/imgurbash2
    chmod +x $out/bin/imgurbash2
  '';

  meta = {
    description = "Shell script that uploads images to imgur";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    maintainers = [ ];
    homepage = "https://github.com/ram-on/imgurbash2";
    mainProgram = "imgurbash2";
  };
})
