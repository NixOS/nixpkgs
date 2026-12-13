{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  gitMinimal,
  mercurial,
  makeWrapper,
  nix-update-script,
  fetchpatch,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "git-fast-export";
  version = "260405";

  src = fetchFromGitHub {
    owner = "frej";
    repo = "fast-export";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8bZXTW0dKdkd49KGUyHl+cdmYqUtppzkwV1cLJsUzWE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gitMinimal
    makeWrapper
  ];
  buildInputs = [
    bashNonInteractive # Shebangs of hg-fast-export.sh and hg-reset.sh
    mercurial.python
    mercurial
  ];

  installPhase = ''
    binPath=$out/bin
    libexecPath=$out/libexec/fast-export
    sitepackagesPath=$out/${mercurial.python.sitePackages}
    mkdir -p $binPath $libexecPath $sitepackagesPath

    # Patch shell scripts so they can execute the Python scripts
    sed -i "s|ROOT=.*|ROOT=$libexecPath|" *.sh

    mv hg-fast-export.sh hg-reset.sh $binPath
    mv hg-fast-export.py hg-reset.py $libexecPath
    mv hg2git.py pluginloader plugins $sitepackagesPath

    for script in $out/bin/*.sh; do
      wrapProgram $script \
        --prefix PATH : "${gitMinimal}/bin":"${mercurial.python}/bin":$libexec \
        --prefix PYTHONPATH : "${mercurial}/${mercurial.python.sitePackages}":$sitepackagesPath
    done
  '';

  doInstallCheck = true;
  # git and hg only set up the test repositories - package should be able to
  # work without them in runtime env

  nativeInstallCheckInputs = [
    gitMinimal
    mercurial
  ];

  installCheckPhase = ''
    mkdir repo-hg
    pushd repo-hg
    hg init
    echo foo > bar
    hg add bar
    hg commit --message "baz"
    popd

    mkdir repo-git
    pushd repo-git
    git init
    git config core.ignoreCase false  # for darwin
    $out/bin/hg-fast-export.sh -r ../repo-hg/ --hg-hash
    for s in "foo" "bar" "baz" ; do
      (git show | grep $s > /dev/null) && echo $s found
    done
    popd
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Import mercurial into git";
    homepage = "https://repo.or.cz/w/fast-export.git";
    license = lib.licenses.gpl2;
    maintainers = [ lib.maintainers.koral ];
    platforms = lib.platforms.unix;
    mainProgram = "hg-fast-export.sh";
  };
})
