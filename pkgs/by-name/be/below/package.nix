{
  lib,
  fetchFromGitHub,
  fetchpatch2,
  rustPlatform,
  clang,
  pkg-config,
  elfutils,
  rustfmt,
  zlib,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "below";
  version = "0.11.0";

  src = fetchFromGitHub {
    owner = "facebookincubator";
    repo = "below";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Paf3+aVsJpC8wyNqszCp3y5qQS8LEAyXvJBp9VG4uFM=";
  };

  cargoHash = "sha256-8+8mBbQSFPcjfBB7y+dgyno+EW82ojhPNxx836gCMik=";

  patches = [
    (fetchpatch2 {
      name = "below-fix-llvm-22-build.patch";
      url = "https://github.com/facebookincubator/below/commit/1fa6d036eb8fb9acd3a79c2eb393f1e2f5bd9448.patch?full_index=1";
      hash = "sha256-IYvWz1Ajm+KSA+D5zZTorW2oMnp17rVBtpEu9Tsa0RU=";
    })
  ];

  prePatch = ''
    sed -i "s,ExecStart=.*/bin,ExecStart=$out/bin," etc/below.service
  '';

  # Fix compilation with Linux 7.3+ headers on aarch64.
  # Remove when the vendored libbpf is updated to 1.8.0 or later.
  postPatch = ''
    patch -p1 -d "$cargoDepsCopy"/source-registry-*/libbpf-sys-*/libbpf \
      < ${./libbpf-128-bit-types.patch}
  '';

  postInstall = ''
    install -d $out/lib/systemd/system
    install -t $out/lib/systemd/system etc/below.service
  '';

  # bpf code compilation
  hardeningDisable = [
    "stackprotector"
    "zerocallusedregs"
  ];

  nativeBuildInputs = [
    clang
    pkg-config
    rustfmt
  ];
  buildInputs = [
    elfutils
    zlib
    zstd
  ];

  # needs /sys/fs/cgroup
  doCheck = false;

  meta = {
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ globin ];
    description = "Time traveling resource monitor for modern Linux systems";
    license = lib.licenses.asl20;
    homepage = "https://github.com/facebookincubator/below";
    mainProgram = "below";
  };
})
