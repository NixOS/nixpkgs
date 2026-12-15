{
  lib,
  buildGoModule,
  fetchFromGitHub,
  glibc,
  go-md2man,
  installShellFiles,
  shadow,
  stdenv,
}:

buildGoModule (finalAttrs: {
  pname = "toolbox";
  version = "0.4";

  src = fetchFromGitHub {
    owner = "containers";
    repo = "toolbox";
    rev = finalAttrs.version;
    hash = "sha256-qUsmytbKY1vUzJvQ9lm148jU1ZvDCXcFHwNPkZ/Ri7k=";
  };

  patches = [
    ./glibc.patch
    ./fix-cmd-init-cgroup.patch
  ];

  vendorHash = "sha256-VaHqSUJenRMJYDsRTH2FDW8Hi4Fsgnp0IyfCHwhGDwc=";

  # shadow provides shadow/subid.h (needed since 0.1); libsubid is dlopened
  # at runtime via the store path patched in postPatch below.
  buildInputs = [ shadow ];

  postPatch = ''
    substituteInPlace src/cmd/create.go --subst-var-by glibc ${glibc}
    substituteInPlace src/pkg/utils/libsubid-wrappers.c \
      --replace-fail '"libsubid.so." TOOLBOX_STRINGIZE (SUBID_ABI_VERSION)' '"${shadow}/lib/libsubid.so." TOOLBOX_STRINGIZE (SUBID_ABI_VERSION)'
  '';

  modRoot = "src";

  nativeBuildInputs = [
    go-md2man
    installShellFiles
  ];

  ldflags = [
    # Required with the incomplete NVML stub library (upstream uses -z,lazy
    # in src/go-build-wrapper, -z,now fails with undefined NVML symbols).
    "-extldflags=-Wl,-z,lazy"
    "-s"
    "-w"
    "-X github.com/containers/toolbox/pkg/version.currentVersion=${finalAttrs.version}"
  ];

  preCheck = "export PATH=$GOPATH/bin:$PATH";

  postInstall = ''
    cd ..
    for d in doc/*.md; do
      go-md2man -in $d -out ''${d%.md}
    done
    installManPage doc/*.[1-9]
    install profile.d/toolbox.sh -Dt $out/share/profile.d
  ''
  +
    lib.optionalString
      (stdenv.hostPlatform.isLinux && stdenv.buildPlatform.canExecute stdenv.hostPlatform)
      ''
        installShellCompletion --cmd toolbox \
          --bash <($out/bin/toolbox completion bash) \
          --fish <($out/bin/toolbox completion fish) \
          --zsh <($out/bin/toolbox completion zsh)
      '';

  meta = {
    homepage = "https://containertoolbx.org";
    changelog = "https://github.com/containers/toolbox/releases/tag/${finalAttrs.version}";
    description = "Tool for containerized command line environments on Linux";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.onny ];
    mainProgram = "toolbox";
  };
})
