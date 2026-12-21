{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  cacert,
  gitUpdater,
  unstableGitUpdater,
  cctools,
  pkg-config,
  zlib,
  ffmpeg-headless,
  freetype,
  libjpeg_turbo,
  libpng,
  libmad,
  faad2,
  libogg,
  libvorbis,
  libtheora,
  a52dec,
  nghttp2,
  openjpeg,
  libcaca,
  mesa_glu,
  xvidcore,
  openssl,
  jack2,
  alsa-lib,
  pulseaudio,
  SDL2,
  curl,
  libxv,
  libx11,
  xorgproto,

  withFullDeps ? false,
  withFfmpeg ? withFullDeps,
  releaseChannel ? "stable",
}:

let
  stable = rec {
    version = "26.07.0";
    src = fetchFromGitHub {
      owner = "gpac";
      repo = "gpac";
      rev = "v${version}";
      hash = "sha256-L4GKXCFsKVxWXZJJeiAegXJySoS9+/V+/cuzEJEse+I=";
    };
    patches = [
      (fetchpatch2 {
        name = "CVE-2026-103227.patch";
        url = "https://github.com/gpac/gpac/commit/24e52d0a6001671ab61310105a24e2874e289a24.patch?full_index=1";
        hash = "sha256-vh7Sb81W3lFHz8SJBfDTaMZyI6bpBLpB8oP39EpBp3o=";
      })
      (fetchpatch2 {
        name = "CVE-2026-124030.patch";
        url = "https://github.com/gpac/gpac/commit/1359c4da9329cedceeb8fcfeab6d97e0927236e1.patch?full_index=1";
        hash = "sha256-3W4jIehmw5WNavGJzYkulo8Oq8zna6uBc/k+1TrbuF8=";
      })
      (fetchpatch2 {
        name = "CVE-2026-124031.patch";
        url = "https://github.com/gpac/gpac/commit/43a8329a90ae2907716b593cc3746458516c7c39.patch?full_index=1";
        hash = "sha256-ZUzxhLe/vqCT1xuliJLXMF4q5hedYMmQQCppmy1ilAk=";
      })
      (fetchpatch2 {
        name = "CVE-2026-108538.patch";
        url = "https://github.com/gpac/gpac/commit/563859e5f9f1640893267a7d4e0e185e81654734.patch?full_index=1";
        hash = "sha256-L2WCfX0Ieue0+WY7Pu83wtM0REJa4mSxG8iQffQ/aIc=";
      })
      (fetchpatch2 {
        name = "CVE-2026-128239.patch";
        url = "https://github.com/gpac/gpac/commit/6ef6bc65dd2b9d4c2e78806b9c122c549f82298a.patch?full_index=1";
        hash = "sha256-PKBaD9IojN3PFAY6Ccqd9BGFKRPiv+I7RffcJYvywcE=";
      })
      (fetchpatch2 {
        name = "CVE-2026-128240.patch";
        url = "https://github.com/gpac/gpac/commit/83585cafbb1292b075e3f59dcb4083706d724f35.patch?full_index=1";
        hash = "sha256-osvBvF+DzRqx3mT32EXyVSd+mKS2pdszAeN9QcajtcQ=";
      })
      (fetchpatch2 {
        name = "CVE-2026-136191.patch";
        url = "https://github.com/gpac/gpac/commit/0c2e074ed0126a2c4f1858f9556606a29cc7b566.patch?full_index=1";
        hash = "sha256-cfoJRoP3tV6DI5xPfEaS+be6QhqjfpDELJH/5KBKSCU=";
      })
      (fetchpatch2 {
        name = "CVE-2026-136193.patch";
        url = "https://github.com/gpac/gpac/commit/a86b27d198b91e61f5281f31875fb07b31595922.patch?full_index=1";
        hash = "sha256-khNqb9cbniABQJDnlsSrPg1hiXYZU8tsPmUH+bsZcLY=";
        # the unit tests do not exist in 26.07.0
        excludes = [ "src/ietf/unittests/*" ];
      })
      (fetchpatch2 {
        name = "CVE-2026-136194.patch";
        url = "https://github.com/gpac/gpac/commit/a0d5502f3db890e48c6c10cc938438ad49ff4c5b.patch?full_index=1";
        hash = "sha256-5qB5fYBj/j5N5lMhr/DNNmY8l3DveEbrZqvS10S0Q7E=";
        # the unit tests do not exist in 26.07.0
        excludes = [ "src/ietf/unittests/*" ];
      })
      (fetchpatch2 {
        name = "CVE-2026-136196.patch";
        url = "https://github.com/gpac/gpac/commit/0a15655748f8883f50d9a5ed8a338ffea07bef20.patch?full_index=1";
        hash = "sha256-LN9XHrgL0owlZhykFvKFlZXKFLl6IsgD6eswEoytA1Y=";
      })
      (fetchpatch2 {
        name = "CVE-2026-140036.patch";
        url = "https://github.com/gpac/gpac/commit/d390ac23a853ef68076ac60dc654597eb3feb131.patch?full_index=1";
        hash = "sha256-XvMgjQbbiT97cClMTnZlrOQg3eCRA3VPP8g4qcRAWiM=";
      })
      (fetchpatch2 {
        name = "CVE-2026-140037.patch";
        url = "https://github.com/gpac/gpac/commit/496ac94c5f06a3d05e0d05c0fa6876b47530484a.patch?full_index=1";
        hash = "sha256-V1UAF5rOy5c6nF+VJT4mNUHHkhvna2sHMEcY1tZxDdc=";
        # the unit tests do not exist in 26.07.0
        excludes = [ "src/ietf/unittests/*" ];
      })
      (fetchpatch2 {
        name = "CVE-2026-140121.patch";
        url = "https://github.com/gpac/gpac/commit/6c0f0718e62832c6df3207f8ecdf465dd62ae69f.patch?full_index=1";
        hash = "sha256-mupZXsed8HXZdLUpgM9uIP3nrIZ5e6iQI5WnA8LjHMY=";
      })
      (fetchpatch2 {
        name = "CVE-2026-142781.patch";
        url = "https://github.com/gpac/gpac/commit/7333a95566a0a7829df0ec130e16173d4fb92fec.patch?full_index=1";
        hash = "sha256-/2jdXWOFLDBOV8Vu8LfdA4TM6Ria3S9ka3iYUPDqmOg=";
      })
      (fetchpatch2 {
        name = "CVE-2026-145483.patch";
        url = "https://github.com/gpac/gpac/commit/141167d2d9f71b51e059014bdfc6b96416e1476f.patch?full_index=1";
        hash = "sha256-KWReOOotycijv4IpY22YXxO0O9Qf2R/z31B9ND9qtiw=";
      })
      (fetchpatch2 {
        name = "CVE-2026-145484.patch";
        url = "https://github.com/gpac/gpac/commit/28439dbfe389daac9be2d4280fc06d1a76667136.patch?full_index=1";
        hash = "sha256-Qra6kVBmIoagiLdc7lwsrD6WMFrrMgbKCKiCIvM5YYU=";
      })
      (fetchpatch2 {
        name = "CVE-2026-145485.patch";
        url = "https://github.com/gpac/gpac/commit/bdfe7c2ad1a4d57cbce17302249f0a1320f2ed9f.patch?full_index=1";
        hash = "sha256-RUcuvm3JFD88NCmwTgr+GwwhVccLMgt+Cv6lLTdr9BQ=";
      })
      (fetchpatch2 {
        name = "CVE-2026-145486.patch";
        url = "https://github.com/gpac/gpac/commit/94fa5dca3aefe34d0bfd42422eef823b9531bd28.patch?full_index=1";
        hash = "sha256-4uPlwTF1JUMoIACWYImTqb/OtIUMDQMqF7PwJfN+mI0=";
      })
      ./CVE-2026-145487.patch
      (fetchpatch2 {
        name = "CVE-2026-145488.patch";
        url = "https://github.com/gpac/gpac/commit/c14f82f862bbbdd98e3a3d6fd3a7df2f611fd30f.patch?full_index=1";
        hash = "sha256-aeEgbgE1cU2HzkdX+djQpbKZcjcetDcxUIgIQpnDz84=";
      })
      (fetchpatch2 {
        name = "CVE-2026-151975.patch";
        url = "https://github.com/gpac/gpac/commit/e2a3ecb7b3c0d58a074915e735f40b91ae196c81.patch?full_index=1";
        hash = "sha256-LLAXcKZuiSHvzSitDYth9bAFjUO6stb2nhx1/fOgFFs=";
      })
      (fetchpatch2 {
        name = "CVE-2026-151976.patch";
        url = "https://github.com/gpac/gpac/commit/84ed88f01bebb7acaa8ea9c9dc46f1d4c4dae12e.patch?full_index=1";
        hash = "sha256-GA0FVb7r7AIUKD1kJVeFYEhdtodBh5TYEOEQmM4ROcY=";
      })
      (fetchpatch2 {
        name = "CVE-2026-152918.patch";
        url = "https://github.com/gpac/gpac/commit/84273878a1efa8fb5b26119b9bad6c768e075a01.patch?full_index=1";
        hash = "sha256-X8U9A6OLg5urfX8lkDGPICJ4PUYZd5QqpNqTLlW3QAw=";
      })
      (fetchpatch2 {
        name = "CVE-2026-152918-2.patch";
        url = "https://github.com/gpac/gpac/commit/91bc121c0c6b1eae7a716b3467db0ad000803e78.patch?full_index=1";
        hash = "sha256-aYxqGBGX6afB/IJQhTw3os68A5zbD42Ym9p8poLn5Gk=";
      })
      (fetchpatch2 {
        name = "CVE-2026-152919.patch";
        url = "https://github.com/gpac/gpac/commit/d61668af61986652ec1951ac9a31c66075efbf77.patch?full_index=1";
        hash = "sha256-SjcpGHPYJ1lIXFCxcHgf2IqmjiBkSVIzE6LVdy72uD4=";
      })
    ];
    updateScript = gitUpdater {
      rev-prefix = "v";
      ignoredVersions = "^(abi|test)";
    };
  };
  unstable = {
    version = "26.07.0-unstable-2026-11-18";
    src = fetchFromGitHub {
      owner = "gpac";
      repo = "gpac";
      rev = "f1991b1b0437182b66e710a4da22d8f081c76c95";
      hash = "sha256-BTM7RAXFZtiGEIVqLZnYckhMYkglf2yr1DhsIWyjdMg=";
    };
    updateScript = unstableGitUpdater {
      tagFormat = "v*";
      tagPrefix = "v";
    };
    patches = [ ];
  };
  channelToUse = if releaseChannel == "unstable" then unstable else stable;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "gpac";
  inherit (channelToUse) version src patches;

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cctools
  ]
  ++ lib.optionals withFfmpeg [
    ffmpeg-headless
  ];

  # ref: https://wiki.gpac.io/Build/build/GPAC-Build-Guide-for-Linux/#gpac-easy-build-recommended-for-most-users
  buildInputs = [
    zlib
  ]
  ++ lib.optionals withFullDeps [
    freetype
    libjpeg_turbo
    libpng
    libmad
    faad2
    libogg
    libvorbis
    libtheora
    a52dec
    nghttp2
    openjpeg
    libcaca
    libx11
    libxv
    xorgproto
    mesa_glu
    xvidcore
    openssl
    jack2
    alsa-lib
    pulseaudio
    SDL2
    curl
  ];

  enableParallelBuilding = true;

  postInstall = ''
    rm $out/share/gpac/res/ca-bundle.crt
    ln -s ${cacert}/etc/ssl/certs/ca-bundle.crt $out/share/gpac/res/ca-bundle.crt
  '';

  passthru.updateScript = channelToUse.updateScript;

  meta = {
    description = "Open Source multimedia framework for research and academic purposes";
    longDescription = ''
      GPAC is an Open Source multimedia framework for research and academic purposes.
      The project covers different aspects of multimedia, with a focus on presentation
      technologies (graphics, animation and interactivity) and on multimedia packaging
      formats such as MP4.

      GPAC provides three sets of tools based on a core library called libgpac:

      A multimedia player, called Osmo4 / MP4Client,
      A multimedia packager, called MP4Box,
      And some server tools included in MP4Box and MP42TS applications.
    '';
    homepage = "https://gpac.wp.imt.fr";
    license = lib.licenses.lgpl21;
    maintainers = with lib.maintainers; [
      mgdelacroix
      thesn
    ];
    platforms = lib.platforms.unix;
  };
})
