# waywall NixOS module

## `programs.waywall.enable`

_Type: `boolean`_

Whether to enable waywall.

## `programs.waywall.package`

_Type: `package`_

The waywall package to use.

## `programs.waywall.config.enableWaywork`

_Type: `boolean`_

Whether to enable [waywork](https://github.com/esensats/waywork). This allows for waywork to be imported in the lua file like in the examples, via `require` (eg. `local Scene = require("waywork.scene")`).

## `programs.waywall.config.files`

_Type: `attrset of paths`_

Files to make available in the config via the ‘files’ table.

Make sure the keys are valid lua identifiers (eg. no hyphens).

_Example:_

```nix
programs.waywall.config = {
  files = { thin_bg = ./thin-bg.png; };
  text = ''
    waywall.image(files.thin_bg, { ... })
  '';
};
```

## `programs.waywall.config.programs`

_Type: `list of packages`_

Binaries to make available in the config via the ‘programs’ table.

Uses `pname` as the key, with hyphens replaced with underscores (eg. if you add
`ninjabrain-bot`, it will be available as `programs.ninjabrain_bot`) and the
absolute path to the executable as the value.

_Example:_

```nix
programs.waywall.config = {
  programs = [ pkgs.ninjabrain-bot ];
  text = ''
    waywall.exec(programs.ninjabrain_bot)
  '';
};
```

## `programs.waywall.config.source`

_Type: `path`_

Path to the lua config file for waywall.

_Example:_

```nix
programs.waywall.config.source = ./waywall.lua;
```

## `programs.waywall.config.text`

_Type: `string`_

Contents of the lua config file for waywall.

## `programs.waywall.config.linkWithSystemd`

_Type: `boolean`_

Whether to link the config file to `~/.config/waywall/init.lua` via systemd
tmpfiles. Set to false if you want to use home-manager or hjem instead, and
use `config.finalFile` instead.

## `programs.waywall.config.finalFile`

_Type: `path`_

Final config file for waywall; includes waywork (if enabled), programs and files.
Used for home-manager or hjem.

_Example:_

```nix
home.file.".config/waywall/init.lua".source = config.programs.waywall.config.finalFile;
```
