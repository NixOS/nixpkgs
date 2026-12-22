{
  stdenvNoCC,
  fetchFromGitHub,
  lib,
  testers,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "raygui";
  version = "5.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "raysan5";
    repo = "raygui";
    tag = finalAttrs.version;
    hash = "sha256-jcSfKCKgmDA26cMHXUjI9+SCG+Ui+B8z4C8UUd6paWs=";
  };

  dontBuild = true;
  installPhase = ''
    runHook preInstall

    mkdir -p $out/{include,lib/pkgconfig}

    install -Dm644 $src/src/raygui.h $out/include/raygui.h

    cat <<EOF > $out/lib/pkgconfig/raygui.pc
    prefix=$out
    includedir=$out/include

    Name: raygui
    Description: Simple and easy-to-use immediate-mode gui library
    URL: https://github.com/raysan5/raygui
    Version: ${finalAttrs.version}
    Cflags: -I$out/include
    EOF

    runHook postInstall
  '';

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
    versionCheck = true;
  };

  meta = {
    description = "Simple and easy-to-use immediate-mode gui library";
    homepage = "https://github.com/raysan5/raygui";
    license = lib.licenses.zlib;
    maintainers = with lib.maintainers; [ sigmanificient ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "raygui" ];
  };
})
