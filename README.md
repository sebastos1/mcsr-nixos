# mcsr-nixos

Collection of packages and NixOS modules to facilitate setting up Minecraft speedrunning on NixOS.

## Usage

mcsr-nixos only works with flakes at the moment. You can add the following to your `flake.nix`:

```nix
inputs.mcsr-nixos = {
  url = "https://git.uku3lig.net/uku/mcsr-nixos/archive/main.tar.gz";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

You can then access the packages and import the NixOS modules:

```nix
{ pkgs, mcsr-nixos, ... }:
let
  mcsrPkgs = mcsr-nixos.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ mcsr-nixos.nixosModules.waywall ];

  environment.systemPackages = [
    mcsrPkgs.ninjabrain-bot

    (pkgs.prismlauncher.override {
      jdks = [ mcsrPkgs.graalvm-21 ];
    })
  ];
}
```

## NixOS module

[waywall](https://github.com/tesselslate/waywall) can be made easier to configure on NixOS via `nixosModules.waywall`.

```nix
programs.waywall = {
  enable = true;
  config = {
    enableWaywork = true;
    programs = [ mcsrPkgs.ninjabrain-bot ];
    files = {
      thin_bg = ./thin-bg.png;
      wide_bg = ./wide-bg.png;
    };

    source = ./waywall.lua;
  };
};
```

Detailed option documentation can be found at [doc/waywall.md](doc/waywall.md).
