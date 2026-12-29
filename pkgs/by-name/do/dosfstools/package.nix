{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  autoreconfHook,
  pkg-config,
  libiconv,
  gettext,
  xxd,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dosfstools";
  version = "4.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "dosfstools";
    repo = "dosfstools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2gxB0lQixiHOHw8uTetHekaM57fvUd9zOzSxWnvUz/c=";
  };

  patches = [
    # macOS and FreeBSD build fixes backported from master
    # TODO: remove on the next release
    (fetchpatch {
      url = "https://github.com/dosfstools/dosfstools/commit/77ffb87e8272760b3bb2dec8f722103b0effb801.patch";
      sha256 = "sha256-xHxIs3faHK/sK3vAVoG8JcTe4zAV+ZtkozWIIFBvPWI=";
    })
    (fetchpatch {
      url = "https://github.com/dosfstools/dosfstools/commit/2d3125c4a74895eae1f66b93287031d340324524.patch";
      sha256 = "nlIuRDsNjk23MKZL9cZ05odOfTXvsyQaKcv/xEr4c+U=";
    })
    # reproducible builds fix backported from master
    # (respect SOURCE_DATE_EPOCH)
    # TODO: remove on the next release
    (fetchpatch {
      url = "https://github.com/dosfstools/dosfstools/commit/8da7bc93315cb0c32ad868f17808468b81fa76ec.patch";
      sha256 = "sha256-Quegj5uYZgACgjSZef6cjrWQ64SToGQxbxyqCdl8C7o=";
    })
    # prevent fsck.fat from overwriting unrelated files, and test for it
    # https://github.com/dosfstools/dosfstools/pull/234
    # TODO: remove on the next release
    (fetchpatch {
      url = "https://github.com/dosfstools/dosfstools/commit/624a88a515138679c2779043b2382cfebfae8697.patch";
      hash = "sha256-SXGRBH3dBjVTAtkjGF+OOBxMNSHbZV5g0XsgFULh7JU=";
    })
    (fetchpatch {
      url = "https://github.com/dosfstools/dosfstools/commit/0104681df28f2818627f9968c36bb3914d86bd2f.patch";
      hash = "sha256-RCRp+BFomAHyQsjeRsun0f60QryxqUvMUXk8iD9N3wc=";
    })
  ];

  nativeBuildInputs = [
    autoreconfHook
    gettext
    pkg-config
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin libiconv;

  configureFlags = [ "--enable-compat-symlinks" ];

  outputs = [
    "out"
    "doc"
    "man"
  ];

  nativeCheckInputs = [ xxd ];
  doCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Utilities for creating and checking FAT and VFAT file systems";
    homepage = "https://github.com/dosfstools/dosfstools";
    changelog = "https://github.com/dosfstools/dosfstools/releases/tag/${finalAttrs.src.tag}";
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl3Plus;
    maintainers = [
      lib.maintainers.quantenzitrone
      lib.maintainers.thunze
    ];
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "dosfstools_project" finalAttrs.version;
  };
})
