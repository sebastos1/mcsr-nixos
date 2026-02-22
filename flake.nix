{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    { self, flake-parts, ... }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      flake.nixosModules = {
        waywall = import ./modules/waywall.nix self;
      };

      perSystem =
        { pkgs, ... }:
        {
          packages = {
            advancely = pkgs.callPackage ./pkgs/advancely.nix { };
            graalvm-21 = pkgs.callPackage ./pkgs/graalvm-21.nix { };
            lingle = pkgs.callPackage ./pkgs/lingle.nix { };
            modcheck = pkgs.callPackage ./pkgs/modcheck.nix { };
            ninjabrain-bot = pkgs.callPackage ./pkgs/ninjabrain-bot.nix { };
            paceman-tracker = pkgs.callPackage ./pkgs/paceman-tracker.nix { };
            waywork = pkgs.callPackage ./pkgs/waywork.nix { };
          };

          formatter = pkgs.nixfmt-tree;
        };
    };
}
