self:
{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.waywall;
  flakePkgs = self.packages.${pkgs.stdenv.hostPlatform.system};

  programTable = lib.concatLines (
    map (p: ''${lib.replaceString "-" "_" p.pname} = "${lib.getExe p}",'') cfg.config.programs
  );
  filesTable = lib.concatLines (lib.mapAttrsToList (k: v: ''${k} = "${v}",'') cfg.config.files);

  prelude = ''
    -- added by mcsr-nixos
  ''
  + lib.optionalString cfg.config.enableWaywork ''
    package.path = package.path .. ";${flakePkgs.waywork}/?.lua"
  ''
  + lib.optionalString (builtins.length cfg.config.programs != 0) ''
    local programs = {
    ${programTable}}
  ''
  + lib.optionalString (builtins.length (builtins.attrNames cfg.config.files) != 0) ''
    local files = {
    ${filesTable}}
  ''
  + ''
    -- end mcsr-nixos
  '';

  finalCfg =
    prelude
    + (if cfg.config.source != null then builtins.readFile cfg.config.source else cfg.config.text);

  finalCfgFile = pkgs.writeTextFile {
    name = "waywall-cfg.lua";
    text = finalCfg;
  };
in
{
  options.programs.waywall = {
    enable = lib.mkEnableOption "waywall";
    package = lib.mkPackageOption pkgs "waywall" { };

    config = {
      enableWaywork = lib.mkEnableOption "waywork";

      programs = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        description = ''
          Binaries to make available in the config via the 'programs' table.

          Uses `pname` as the key, with hyphens replaced with underscores (eg. if you add
          `ninjabrain-bot`, it will be available as `programs.ninjabrain_bot`) and the
          absolute path to the executable as the value.
        '';
        default = [ ];
        example = lib.literalExpression "[ pkgs.ninjabrain-bot ]";
      };

      files = lib.mkOption {
        type = lib.types.attrsOf lib.types.path;
        description = ''
          Files to make available in the config via the 'files' table.

          Make sure the keys are valid lua identifiers (eg. no hyphens).
        '';
        default = { };
        example = lib.literalExpression "{ thin_bg = ./thin-bg.png; }";
      };

      source = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        description = "Path to the lua config file for waywall.";
        default = null;
      };

      text = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        description = "Contents of the lua config file for waywall.";
        default = null;
      };

      linkWithSystemd = lib.mkOption {
        type = lib.types.bool;
        description = ''
          Whether to link the config file to `~/.config/waywall/init.lua` via systemd
          tmpfiles. Set to false if you want to use home-manager or hjem instead, and
          use `config.finalFile` instead.
        '';
        default = true;
      };

      finalFile = lib.mkOption {
        type = lib.types.path;
        description = ''
          Final config file for waywall; includes waywork (if enabled), programs and files.
          Used for home-manager or hjem (eg. `home.file.".config/waywall/init.lua".source = config.programs.waywall.config.finalFile;`).
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = lib.xor (cfg.config.source != null) (cfg.config.text != null);
        message = "Either `programs.waywall.config.source` or `programs.waywall.config.text` must be set, but not both.";
      }
    ];

    environment.systemPackages = [ cfg.package ];

    programs.waywall.config.finalFile = finalCfgFile;

    systemd.user.tmpfiles.rules = lib.mkIf cfg.config.linkWithSystemd [
      "L+ %h/.config/waywall/init.lua - - - - ${finalCfgFile}"
    ];
  };
}
