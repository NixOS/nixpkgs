{
  lib,
  stdenv,
  fetchFromGitHub,
  xcbuildHook,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "syphon";
  version = "5-unstable-2026-09-21";

  src = fetchFromGitHub {
    owner = "Syphon";
    repo = "Syphon-Framework";
    rev = "f4761677a45b8034a3c2069ec0f3d2553da81fba";
    hash = "sha256-WJk7vW7az2Ac6a0JqxIpwdl7n73EUZT/tZImwTRLvEg=";
  };

  __structuredAttrs = true;

  strictDeps = true;

  # Apple's Metal compiler only ships with Xcode, so xcbuild skips the shader:
  # compile it from source (its one header inlined) when a server starts.
  postPatch = ''
    substituteInPlace SyphonMetalShaders.metal \
      --replace-fail '#include "SyphonServerMetalTypes.h"' "$(< SyphonServerMetalTypes.h)"
    substituteInPlace SyphonServerRendererMetal.m \
      --replace-fail 'newDefaultLibraryWithBundle:bundle' \
        'newLibraryWithSource:[NSString stringWithContentsOfURL:[bundle URLForResource:@"SyphonMetalShaders" withExtension:@"metal"] encoding:NSUTF8StringEncoding error:NULL] options:nil'
  '';

  nativeBuildInputs = [ xcbuildHook ];

  # xcbuild lacks Xcode's framework product type, which links a dylib with
  # its final install name and keeps the headers where clang looks for them
  xcbuildFlags = [
    "-target"
    "Syphon"
    "-configuration"
    "Release"
    "MODULE_CACHE_DIR=$(OBJROOT)/ModuleCache"
    "MACH_O_TYPE=mh_dylib"
    "OTHER_LDFLAGS=-Wl,-install_name,${placeholder "out"}/Library/Frameworks/Syphon.framework/Versions/A/Syphon"
  ];

  preBuild = ''
    mkdir -p Products/Release/Syphon.framework
    ln -s Contents/Headers Products/Release/Syphon.framework/Headers
  '';

  # xcbuild lays the framework out like an app; install the versioned layout
  installPhase = ''
    runHook preInstall

    framework=$out/Library/Frameworks/Syphon.framework
    install -d $framework/Versions
    cp -a Products/Release/Syphon.framework/Contents $framework/Versions/A
    cd $framework/Versions/A
    mv MacOS/Syphon . && rmdir MacOS
    mv Info.plist Resources/
    install -m644 -t Resources $NIX_BUILD_TOP/$sourceRoot/SyphonMetalShaders.metal
    ln -s A ../Current
    ln -s Versions/Current/{Syphon,Headers,Modules,Resources} $framework/

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Framework for sharing video frames between macOS applications in realtime";
    longDescription = ''
      Syphon allows applications to share frames - full frame rate video or
      stills - with one another in realtime, using the GPU. It is used by
      VJ, live video and creative coding tools as well as OBS Studio.
    '';
    homepage = "https://github.com/Syphon/Syphon-Framework";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ philocalyst ];
    platforms = lib.platforms.darwin;
  };
}
