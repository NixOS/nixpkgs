{
  buildPythonPackage,
  rerun,
  fetchPypi,

  # dependencies
  anywidget,
  ipykernel,
  jupyter-ui-poll,
}:

buildPythonPackage (finalAttrs: {
  pname = "rerun-notebook";
  inherit (rerun) version;
  format = "wheel";

  # Building this package from source is very cumbersome (it requires a wasm web-viewer
  # cross-compile via cargo + an npm/esbuild bundle). Using the upstream wheel for now.
  src = fetchPypi {
    pname = "rerun_notebook";
    inherit (finalAttrs) version;
    format = "wheel";
    python = "py2.py3";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-xVXk322VMEPthmSr1me2q2HxJc2esfXgclt9jz6KDFU=";
=======
<<<<<<< HEAD
    hash = "sha256-xVXk322VMEPthmSr1me2q2HxJc2esfXgclt9jz6KDFU=";
=======
    hash = "sha256-/IDa2pJxOZnOU5q/v2EbF9KSh33CTUNmj8rd6OrrKPE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-/IDa2pJxOZnOU5q/v2EbF9KSh33CTUNmj8rd6OrrKPE=";
=======
    hash = "sha256-xVXk322VMEPthmSr1me2q2HxJc2esfXgclt9jz6KDFU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pythonRelaxDeps = [
    # Upstream pins ipykernel<7.0.0 to dodge ipython/ipykernel#1450.
    "ipykernel"
  ];
  dependencies = [
    anywidget
    ipykernel
    jupyter-ui-poll
  ];

  pythonImportsCheck = [ "rerun_notebook" ];

  meta = {
    description = "Implementation helper for running rerun-sdk in notebooks";
    homepage = "https://github.com/rerun-io/rerun/tree/main/rerun_notebook";
    inherit (rerun.meta)
      changelog
      license
      maintainers
      ;
  };
})
