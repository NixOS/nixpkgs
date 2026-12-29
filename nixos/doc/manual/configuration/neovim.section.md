# Neovim {#sec-neovim}

*This section documents how to configure Neovim as a user. For information on how to package plugins and lower-level details, see the [Neovim section of the Nixpkgs manual](https://nixos.org/manual/nixpkgs/unstable/#neovim).*

## Install Neovim {#sec-neovim-install}

Neovim can be managed through its [`programs.neovim` options](https://search.nixos.org/options?query=neovim&type=options)

In its minimal form:
```nix
{
  programs.neovim.enable = true;
}
```

Additional commonly useful options:
```nix
{
  programs.neovim = {
    # Make neovim the default editor on the system by setting $EDITOR.
    defaultEditor = true;
    # Add aliases for vi and vim.
    viAlias = true;
    vimAlias = true;
  };
}
```

Do note that enabling Neovim via the options will cause any existing configuration in your home directory (`~/.config/nvim/init.vim`) to be ignored.

## Configure Neovim {#sec-neovim-configure}
Neovim can be configured with either VimScript or Lua.

```nix
{
  programs.neovim = {
    # Customization
    configure.customRC = ''
      " custom configuration as VimScript
    '';
    configure.customLuaRC = ''
      -- custom configuration as Lua
    '';
  };
}
```

### Installing Neovim plugins {#sec-neovim-plugins}
Vim and Neovim plugins alike are packaged in the [`vimPlugins`](https://search.nixos.org/packages?query=vimplugins) package set.

Plugins can be added as follows. The example adds treesitter and a file tree:

```nix
{ pkgs, ... }:
{
  programs.neovim = {
    configure = {
      packages.myNeovim.start = with pkgs.vimPlugins; [
        nvim-treesitter.withAllGrammars
        nvim-tree-lua
      ];
    };
  };
}
```
