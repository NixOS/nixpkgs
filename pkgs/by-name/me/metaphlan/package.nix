{
  python3Packages,
  fetchFromGitHub,
  lib,
  bowtie2,
  phylophlan,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "metaphlan";
  version = "4.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "biobakery";
    repo = "MetaPhlAn";
    tag = finalAttrs.version;
    hash = "sha256-KUcoJpqPT3aDdFQ9MiID1vlolRfYQCivz2oRFMrbnXE=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    biom-format
    biopython
    dendropy
    h5py
    numpy
    packaging
    pandas
    phylophlan
    pysam
    requests
    scipy
  ];

  propagatedBuildInputs = [ bowtie2 ];

  meta = {
    description = "Computational tool for profiling the composition of microbial communities from metagenomic shotgun sequencing data";
    homepage = "https://github.com/biobakery/MetaPhlAn";
    license = lib.licenses.mit;
    changelog = "https://github.com/biobakery/MetaPhlAn/releases/tag/${finalAttrs.src.tag}";
    mainProgram = "metaphlan";
    maintainers = with lib.maintainers; [ artur-sannikov ];
  };
})
