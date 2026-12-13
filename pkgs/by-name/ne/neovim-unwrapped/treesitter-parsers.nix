{ fetchurl }:

{
  c.src = fetchurl {
    url = "https://github.com/tree-sitter-grammars/tree-sitter-c/archive/v0.24.3.tar.gz";
    hash = "sha256:5dfc26299754bfec28fc91db880a16b32c67be28eef728222978b5ae923a00f7";
  };
  diff.src = fetchurl {
    url = "https://github.com/tree-sitter-grammars/tree-sitter-diff/archive/v0.2.0.tar.gz";
    hash = "sha256:6092f7fd11e186d96d3c130fdbe8d03cfc426ee9cc62cf4a2112571b1b0372e6";
  };
  lua.src = fetchurl {
    url = "https://github.com/tree-sitter-grammars/tree-sitter-lua/archive/v0.5.0.tar.gz";
    hash = "sha256:cf01b93f4b61b96a6d27942cf28eeda4cbce7d503c3bef773a8930b3d778a2d9";
  };
  vim.src = fetchurl {
    url = "https://github.com/tree-sitter-grammars/tree-sitter-vim/archive/v0.8.1.tar.gz";
    hash = "sha256:93cafb9a0269420362454ace725a118ff1c3e08dcdfdc228aa86334b54d53c2a";
  };
  vimdoc.src = fetchurl {
    url = "https://github.com/neovim/tree-sitter-vimdoc/archive/v4.3.0.tar.gz";
    hash = "sha256:4c46119abf86fcb29bc66878eb9a37666a936589769bea2b76308cd2119dfaf5";
  };
  query.src = fetchurl {
    url = "https://github.com/tree-sitter-grammars/tree-sitter-query/archive/v0.8.0.tar.gz";
    hash = "sha256:c2b23b9a54cffcc999ded4a5d3949daf338bebb7945dece229f832332e6e6a7d";
  };
  markdown.src = fetchurl {
    url = "https://github.com/tree-sitter-grammars/tree-sitter-markdown/archive/v0.5.4.tar.gz";
    hash = "sha256:481ce2c1cce7b1130bc8455c186052bd0fa461f1ff488666994c6a3da7fca2ac";
  };
}
