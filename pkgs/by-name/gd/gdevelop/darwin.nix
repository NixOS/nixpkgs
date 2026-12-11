{
  stdenvNoCC,
  fetchurl,
  unzip,

  pname,
  version,
  meta,
  passthru,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  inherit
    pname
    version
    meta
    passthru
    ;

  src = fetchurl {
    url = "https://github.com/4ian/GDevelop/releases/download/v${version}/GDevelop-5-${version}-universal-mac.zip";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-eWxAC/OEhhRihvHAnSYF9NwcwAYn4e56BjRJGawv99s=";
=======
<<<<<<< HEAD
    hash = "sha256-eWxAC/OEhhRihvHAnSYF9NwcwAYn4e56BjRJGawv99s=";
=======
    hash = "sha256-R5qXxBoA4E39vQdaU6m8Efk8eUoJ05crYwk6aHlE9Ho=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-R5qXxBoA4E39vQdaU6m8Efk8eUoJ05crYwk6aHlE9Ho=";
=======
    hash = "sha256-eWxAC/OEhhRihvHAnSYF9NwcwAYn4e56BjRJGawv99s=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = ".";
  nativeBuildInputs = [ unzip ];

  dontPatch = true;
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -r "GDevelop 5.app" $out/Applications/
    runHook postInstall
  '';

})
