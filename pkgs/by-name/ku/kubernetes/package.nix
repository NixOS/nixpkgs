{
  lib,
  buildGoModule,
  fetchFromGitHub,
  which,
  makeWrapper,
  rsync,
  installShellFiles,
  runtimeShell,
  kubectl,
  nixosTests,
  nix-update-script,

  components ? [
    "cmd/kubeadm"
    "cmd/kubelet"
    "cmd/kube-apiserver"
    "cmd/kube-controller-manager"
    "cmd/kube-proxy"
    "cmd/kube-scheduler"
  ],
}:

buildGoModule (finalAttrs: {
  pname = "kubernetes";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.37.3";
=======
<<<<<<< HEAD
  version = "1.37.3";
=======
  version = "1.37.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.37.4";
=======
  version = "1.37.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "kubernetes";
    repo = "kubernetes";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-XVsl1qAY7OGQUwvTVE5R8GkcucdAKANoJ293khEB/ow=";
=======
<<<<<<< HEAD
    hash = "sha256-XVsl1qAY7OGQUwvTVE5R8GkcucdAKANoJ293khEB/ow=";
=======
    hash = "sha256-0LvsFFb4hvgD55Z5LtUmYbas56nEl+LZeSMORn06lvs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-0LvsFFb4hvgD55Z5LtUmYbas56nEl+LZeSMORn06lvs=";
=======
    hash = "sha256-XVsl1qAY7OGQUwvTVE5R8GkcucdAKANoJ293khEB/ow=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  vendorHash = null;

  doCheck = false;

  nativeBuildInputs = [
    makeWrapper
    which
    rsync
    installShellFiles
  ];

  outputs = [
    "out"
    "man"
    "pause"
  ];

  patches = [ ./fixup-addonmanager-lib-path.patch ];

  env.WHAT = toString components;

  buildPhase = ''
    runHook preBuild
    substituteInPlace "hack/update-generated-docs.sh" --replace "make" "make SHELL=${runtimeShell}"
    patchShebangs ./hack ./cluster/addons/addon-manager
    make "SHELL=${runtimeShell}" "WHAT=$WHAT"
    ./hack/update-generated-docs.sh
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    for p in $WHAT; do
      install -D _output/local/go/bin/''${p##*/} -t $out/bin
    done

    cc build/pause/linux/pause.c -o pause
    install -D pause -t $pause/bin

    rm docs/man/man1/kubectl*
    installManPage docs/man/man1/*.[1-9]

    ln -s ${kubectl}/bin/kubectl $out/bin/kubectl

    # Unfortunately, kube-addons-main.sh only looks for the lib file in either the
    # current working dir or in /opt. We have to patch this for now.
    substitute cluster/addons/addon-manager/kube-addons-main.sh $out/bin/kube-addons \
      --subst-var out

    chmod +x $out/bin/kube-addons
    wrapProgram $out/bin/kube-addons --set "KUBECTL_BIN" "$out/bin/kubectl"

    cp cluster/addons/addon-manager/kube-addons.sh $out/bin/kube-addons-lib.sh

    installShellCompletion --cmd kubeadm \
      --bash <($out/bin/kubeadm completion bash) \
      --zsh <($out/bin/kubeadm completion zsh)
    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = nixosTests.kubernetes // {
      inherit kubectl;
    };
  };

  meta = {
    description = "Production-Grade Container Scheduling and Management";
    license = lib.licenses.asl20;
    homepage = "https://kubernetes.io";
    teams = [ lib.teams.kubernetes ];
    platforms = lib.platforms.linux;
  };
})
