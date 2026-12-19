{
  lib,
  vscode-utils,
  jq,
  moreutils,
  ruby-lsp,
}:

let
  inherit (ruby-lsp) ruby;
  gemPath = lib.makeSearchPath ruby.gemPath (lib.closePropagation [ ruby-lsp ]);
in
vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    publisher = "shopify";
    name = "ruby-lsp";
    version = "0.10.8";
    hash = "sha256-dEfBaXvAxI9JdAMBdZRZ1Fk/QjaSZPTs/okE8FGcQNU=";
  };

  nativeBuildInputs = [
    jq
    moreutils
  ];

  postPatch = ''
    # Fall back to Nix's Ruby if activation fails. The launcher can still
    # start the server when Bundler cannot install a project's native gems.
    jq '
      .contributes.configuration.properties."rubyLsp.rubyExecutablePath".default = "${lib.getExe ruby}" |
      .contributes.configuration.properties."rubyLsp.featureFlags".default.launcher = true
    ' package.json | sponge package.json

    # The launcher re-execs Ruby, so it needs the gems in GEM_PATH as well
    # as the executable in PATH. Keep other Rubies on their own gems.
    cat - activation.rb <<'RUBY' | sponge activation.rb
    paths = ENV.fetch("PATH").split(File::PATH_SEPARATOR)
    if Gem.ruby == "${lib.getExe ruby}"
      paths.unshift("${ruby-lsp}/bin", "${ruby}/bin")
      gems = "${gemPath}".split(File::PATH_SEPARATOR)
      ENV["GEM_PATH"] = (Gem.path | gems).join(File::PATH_SEPARATOR)
    end
    paths.push(Gem.bindir, Gem.bindir(Gem.user_dir))
    ENV["PATH"] = paths.uniq.join(File::PATH_SEPARATOR)
    RUBY

    # Nix manages the packaged server, so skip the global gem installer.
    substituteInPlace out/extension.js \
      --replace-fail 'async installOrUpdateServer(e){' \
        'async installOrUpdateServer(e){if(this.ruby.env.PATH.startsWith("${ruby-lsp}/bin:"))return;'
  '';

  meta = {
    description = "Visual Studio Code extension for Ruby LSP";
    homepage = "https://github.com/Shopify/ruby-lsp";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=Shopify.ruby-lsp";
    changelog = "https://github.com/Shopify/ruby-lsp/releases";
    license = lib.licenses.mit;
  };
}
