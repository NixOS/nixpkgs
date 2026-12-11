{
  mkKdeDerivation,
  qttools,
  qtdeclarative,
  bison,
  flex,
}:
mkKdeDerivation {
  pname = "kholidays";

  extraNativeBuildInputs = [
    qttools

    bison
    flex
  ];
<<<<<<< HEAD
<<<<<<< HEAD
  extraBuildInputs = [ qtdeclarative ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
  extraBuildInputs = [ qtdeclarative ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  extraBuildInputs = [
    qtdeclarative

    flex
  ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  extraBuildInputs = [ qtdeclarative ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}
