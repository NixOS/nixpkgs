{
  alsa-lib,
  cmake,
  fetchFromGitHub,
  fetchpatch,
  glslang,
  imagemagick,
  lib,
  libglvnd,
  libicns,
  libx11,
  libxcursor,
  makeWrapper,
  ninja,
  stdenv,
  vulkan-headers,
  vulkan-loader,
  vulkan-validation-layers,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "opengothic";
  version = "1.0.3756";

  src = fetchFromGitHub {
    owner = "Try";
    repo = "OpenGothic";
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

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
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

    # upstream ships a single 246x256 icon
    for size in 16 32 128 256; do
      magick ../icon.ico -background none -gravity center -extent 256x256 \
        -resize ''${size}x''${size} icon_$size.png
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
