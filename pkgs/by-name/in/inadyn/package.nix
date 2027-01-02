{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  gnutls,
  nettle,
  libite,
  libconfuse,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "inadyn";
  version = "2.13.0";

  src = fetchFromGitHub {
    owner = "troglobit";
    repo = "inadyn";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-R+DlhRZOwL/hBZAu4L7w7DAoHy1/1m8wsidSxByO74E=";
  };

  postPatch = ''
    substituteInPlace src/gnutls_hash.c \
      --replace-fail '<nettle/sha.h>' '<nettle/sha1.h>' \
      --replace-fail 'md5_digest(&ctx, MD5_DIGEST_SIZE, output)' 'md5_digest(&ctx, output)' \
      --replace-fail 'sha1_digest(&ctx, SHA1_DIGEST_SIZE, output)' 'sha1_digest(&ctx, output)'
  '';

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    gnutls
    nettle
    libite
    libconfuse
  ];

  configureFlags = [
    "--sysconfdir=/etc"
    "--localstatedir=/var"
  ];

  enableParallelBuilding = true;

  meta = {
    homepage = "https://troglobit.com/projects/inadyn/";
    description = "Free dynamic DNS client";
    license = lib.licenses.gpl2Plus;
    maintainers = [ ];
    platforms = lib.platforms.linux;
    mainProgram = "inadyn";
  };
})
