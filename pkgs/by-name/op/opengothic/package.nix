{
  alsa-lib,
  cmake,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
  fetchpatch,
=======
<<<<<<< HEAD
  fetchpatch,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  fetchpatch,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  glslang,
  imagemagick,
  lib,
  libglvnd,
  libicns,
  libx11,
  libxcursor,
  makeWrapper,
  ninja,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  rapidjson,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  rapidjson,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  stdenv,
  vulkan-headers,
  vulkan-loader,
  vulkan-validation-layers,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "opengothic";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.0.3756";
=======
<<<<<<< HEAD
  version = "1.0.3756";
=======
  version = "1.0.4259";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.0.4259";
=======
  version = "1.0.3756";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Try";
    repo = "OpenGothic";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    rev = "refs/tags/v0.92";
    fetchSubmodules = true;
    hash = "sha256-6HCBmSjzV3nVDuD/7im6NtWLkDu+V+in2lUloEhp3Cc=";
  };

  patches = [
    # fix typo in cpu32 (popString returned a std::string built from a null pointer)
    (fetchpatch {
      url = "https://github.com/Try/OpenGothic/commit/c330012e8cd9568f177360f8da9bcd66ff89c5e9.patch";
      hash = "sha256-mkGynAcBGNm5wEFVGrQ+2DjAX/z9CHkiaOUyosb551s=";
    })
  ];
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    rev = "refs/tags/opengothic-v1.0.4259";
    fetchSubmodules = true;
    hash = "sha256-TTjyJZ5VsE0NPGnI/xlh+FoEFiK6AfK7Wy7YQeWOb9w=";
  };

  # Bundled rapidjson 1.1.0 doesn't compile with newer Clang, use the one from nixpkgs
  postPatch = ''
    rm -r lib/rapidjson
    substituteInPlace CMakeLists.txt \
      --replace-fail "include_directories(lib/rapidjson/include)" ""
  '';
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    rev = "refs/tags/v0.92";
    fetchSubmodules = true;
    hash = "sha256-6HCBmSjzV3nVDuD/7im6NtWLkDu+V+in2lUloEhp3Cc=";
  };

  patches = [
    # fix typo in cpu32 (popString returned a std::string built from a null pointer)
    (fetchpatch {
      url = "https://github.com/Try/OpenGothic/commit/c330012e8cd9568f177360f8da9bcd66ff89c5e9.patch";
      hash = "sha256-mkGynAcBGNm5wEFVGrQ+2DjAX/z9CHkiaOUyosb551s=";
    })
  ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    cmake
    glslang
    makeWrapper
    ninja
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    imagemagick
    libicns
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
=======
<<<<<<< HEAD
<<<<<<< HEAD
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildInputs = [
    rapidjson
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    alsa-lib
    libglvnd
    libx11
    libxcursor
    vulkan-headers
    vulkan-loader
    vulkan-validation-layers
  ];

  # GCC 16 false positives turned fatal by upstream's -Werror: https://github.com/Try/OpenGothic/issues/1010
  # array-bounds in std::sort/std::vector::resize (https://gcc.gnu.org/bugzilla/show_bug.cgi?id=124945),
  # stringop-overflow in the bounds-checked string_frm::implWrite (aarch64 only)
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isGNU "-Wno-error=array-bounds -Wno-error=stringop-overflow";

  installPhase = ''
    runHook preInstall

    install -Dm755 -t $out/bin opengothic/Gothic2Notr

    runHook postInstall
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    contents=$out/Applications/OpenGothic.app/Contents
    mkdir -p $contents/MacOS $contents/Resources
    mv $out/bin/Gothic2Notr $contents/MacOS/
    makeWrapper $contents/MacOS/Gothic2Notr $out/bin/Gothic2Notr

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # upstream ships a single 246x256 icon
    for size in 16 32 128 256; do
      magick ../icon.ico -background none -gravity center -extent 256x256 \
        -resize ''${size}x''${size} icon_$size.png
<<<<<<< HEAD
=======
=======
    # the last image in upstream's icon.ico is the 256x256 one
    for size in 16 32 128 256; do
      magick '../icon.ico[-1]' -resize ''${size}x''${size} icon_$size.png
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    # the last image in upstream's icon.ico is the 256x256 one
    for size in 16 32 128 256; do
      magick '../icon.ico[-1]' -resize ''${size}x''${size} icon_$size.png
=======
    # upstream ships a single 246x256 icon
    for size in 16 32 128 256; do
      magick ../icon.ico -background none -gravity center -extent 256x256 \
        -resize ''${size}x''${size} icon_$size.png
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    done
    png2icns $contents/Resources/OpenGothic.icns icon_{16,32,128,256}.png

    cat > $contents/Info.plist <<EOF
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">
    <dict>
      <key>CFBundleExecutable</key>
      <string>Gothic2Notr</string>
      <key>CFBundleIconFile</key>
      <string>OpenGothic</string>
      <key>CFBundleIdentifier</key>
      <string>opengothic.gothic2</string>
      <key>CFBundleName</key>
      <string>OpenGothic</string>
      <key>CFBundlePackageType</key>
      <string>APPL</string>
      <key>CFBundleShortVersionString</key>
      <string>${finalAttrs.version}</string>
      <key>CFBundleVersion</key>
      <string>${finalAttrs.version}</string>
      <key>LSApplicationCategoryType</key>
      <string>public.app-category.role-playing-games</string>
      <key>NSHighResolutionCapable</key>
      <true/>
    </dict>
    </plist>
    EOF
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/Gothic2Notr \
      --prefix LD_PRELOAD : "${lib.getLib alsa-lib}/lib/libasound.so.2"
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Open source re-implementation of Gothic 2: Night of the Raven";
    homepage = "https://github.com/Try/OpenGothic";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      azahi
      iedame
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "Gothic2Notr";
  };
})
