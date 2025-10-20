---
title: "cake: a flake-inpired configuration framework for classic Nix projects"
author: Alexander Foremny <aforemny@posteo.de>
patat:
  wrap: true
  images:
    backend: auto
...

- place: Nix User Group Hannover Braunschweig Wolfsburg
- date: 2025-10-26

# flakes (with flake-parts) - the good

- input pinning
- standardization of outputs
- composability (flake-modules)

# flakes - the bad

- standard outputs are restrictive
- every change leads to re-evaluation
    - re-evaluation leads to ./. being copied to store
- flake cache breaks offline-evaluation
- cannot patch inputs
    - working around that is cumbersome
    - if you manage to, and use direnv, it leads to re-evaluation on every
      shell prompt
- not meant for developer?
    - not meant for everyone here
    - not meant for any Nixpkgs contributor
    - not meant for flake-parts users

# flakes - my personal bottom line

- i stick to classic Nix
- learn from flakes, but avoid them!

# use case: system configuration

- repository with multiple machines, across
- multiple architectures (ie. x86\_64-linux, aarch64-linux)
- methods of installation (ssh, sd cards, mobile-nixos)
- multiple emulations (ie. vms, aaron (network! dns!))
- should integrate with (de-facto-)standard tooling (ie. disko, nixos-anywhere)
- should be composable (public, private config)
- should support secrets
- should be composable and customizable
- should allow for opinionated features, but not force them upon users

# design: learn from flake-parts!

- uses **module system** to provide **standardized** outputs
- ticks about all the boxes of the use constraints

# (a possible) implementation

- use `evalModules` to evaluate flake-parts in `default.nix`
- flake-parts **does not depend** on flakes (at all!)
- (possibly inputs need some massaging..? but i thnk not.. :-))

```nix
/* conjure up some Nix expression that evaluates flake-parts modules (sorry!)
 */
```

# thank you for your attention!

got questions?

# but wait.. what about flake-cli?

- nix flake show
- nix build
- nix run
- nix flake update

# implementation: cake

- architectural framework like flake-parts for classic Nix projects
- uses module system for `default.nix` (like flake-parts)
- is *informed by* flake-parts, not **constrained by** it (cake-modules)
- is fully extensible (plugin architecture)

# show case

- $ cat >>cake.nix <<EOF

```nix
{ self, ... }:
{
  nixosConfigurations = {
    duet = {
      configuration = import ./nixos-configurations/duet/configuration.nix;
      deployment.ssh = "root@192.168.178.175";
    };
    r410 = {
      configuration = import ./nixos-configurations/r410/configuration.nix;
      deployment.ssh = "root@192.168.178.185";
    };
  };
}
```

# show case - `cake show`

```console
$ cake show
- nixosConfigurations
  - duet
  - r410
```

# show case -- `cake build`

```console
$ cake build duet
/nix/store/5jvh8xkx8wzk8k424pmz718aphbp3wvi-nixos-system-duet-25.11pre-git
```

# show case -- `cake --help`

```console
cake --help
Usage:
  cake build <nixosConfiguration>
  cake deploy [--boot | --test] <nixosConfiguration>
  cake eval --expr <expr1>
  cake install <nixosConfiguration>
  cake show
```

# cake module overview

```console
$ ls ./cake-modules
cake-build/
cake-cli/
cake-deploy/
cake-deploy-ssh/
cake-eval/
cake-install/
cake-show/
nixos-configurations/
sources-npins/
```

# composability

- cake cli is just a (Bash-) script composing other (Bash-) scripts
  - cake show -> cake-show
  - cake deploy -> cake-deploy (ssh) -> cake-deploy-ssh

- cake modules define interfaces through `_cake` module-system attribute

# implementation details - cake evaluation (recap)

- this is just the module system's fix point evaluation
- (yes, i do not know how to use `lib.fix` :-) )
- $ cat lib/evalCake.nix

```nix
{
  pkgs ? import <nixpkgs> { },
  topLevel,
}: let
  self = pkgs.lib.evalModules {
    modules = [ "${topLevel}/cake.nix" ];
    specialArgs = {
      self = self.config;
      root = topLevel;
    };
  };
in { inherit (self) config options; }
```

# implementation details - a cake module

- this is just the module system, and (basically) flake-parts verbatim
- $ cat cake-modules/nixos-configurations/default.nix
```nix
{ lib, ... }: {
  options.nixosConfigurations = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.submodule {
      options.configuration = lib.mkOption {
        type = lib.types.raw;
      };
    });
    default = { };
  }; }
```

# implementation details - cake cli
- `cat cake-modules/cake-cli/default.nix`
```nix
{ config, lib, ... }: {
  options._cake.cake-cli = {
    commands = lib.mkOption {
      type = lib.types.attrsOf lib.types.package;
      default = { };
    };
    top = lib.mkOption {
      type = lib.types.package;
      default = (import <nixpkgs> { }).symlinkJoin {
        name = "cake-commands";
        paths = lib.attrValues config._cake.cake-cli.commands;
      };
    };
  };
}
```

# implementation details - cake cli (cont.)

- $ cat cake-modules/cake-eval/default.nix
```nix
{
  config._cake.cake-cli.commands.eval =
    (import <nixpkgs> { }).callPackage ./package.nix { };
}
```

# implementation details - cake show

- $ cat cake-modules/cake-show/default.nix
```nix
{ options, lib, ... }: {
  options._cake.show = lib.mkOption {
    type = lib.types.attrsOf (lib.types.listOf lib.types.str);
  };
  config = lib.mkIf (options._cake ? "cake-cli") {
    _cake.cake-cli.commands.show =
      (import <nixpkgs> { }).callPackage ./package.nix { };
  };
}
```

- $ cat cake-modules/nixos-configurations/default.nix
```nix
{ self, lib, ... }: {
  config._cake.show.nixosConfigurations = lib.mapAttrsToList (
    name: nixosConfiguration: "${name}"
  ) self.nixosConfigurations;
}
```

# implementation details - cake deploy

- cake module cake-deploy registers `cake-cli
- $ cat cake-modules/cake-deploy/default.nix

```nix
{ lib, options, config, ... }: {
  options = {
    nixosConfigurations = lib.mkOption {
      type = lib.types.lazyAttrsOf (
        lib.types.submodule ({
          options.deployment = lib.mkOption {
            type = lib.types.submodule { };
            default = { };
          };
        })
      );
    };
  };
}
```

# implementation details - cake deploy (cont.)

- cake module cake-deploy registers `cake-cli
- $ cat cake-modules/cake-deploy/default.nix

```nix
{ lib, options, config, ... }: {
  options = {
    _cake.cake-cli.cake-deploy = {
      commands = lib.mkOption {
        type = lib.types.attrsOf lib.types.package;
        default = { };
      };
      top = lib.mkOption {
        type = lib.types.package;
        default = (import <nixpkgs> { }).symlinkJoin {
          name = "cake-deploy-commands";
          paths = lib.attrValues config._cake.cake-cli.cake-deploy.commands;
        };
      };
    };
  };
}
```

# implementation details - cake deploy (cont.)

- cake module cake-deploy registers `cake-cli
- $ cat cake-modules/cake-deploy/default.nix

```nix
{ lib, options, config, ... }: {
  config = lib.mkIf (options._cake ? "cake-cli") {
    _cake.cake-cli.commands.deploy = (import <nixpkgs> { }).callPackage ./package.nix {
      cake-deploy-commands = config._cake.cake-cli.cake-deploy.top;
    };
  };
}
```

# implementation details - cake deploy (cont.)

- $ cat cake-modules/cake-deploy-ssh/default.nix
```nix
{ lib, ... }: {
  options.nixosConfigurations = lib.mkOption {
    type = lib.types.lazyAttrsOf (
      lib.types.submodule {
        options.deployment = lib.mkOption {
          type = lib.types.submodule {
            options.ssh = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
            };
          };
        };
      }
    );
  };
  config._cake.cake-cli.cake-deploy.commands.ssh =
    (import <nixpkgs> { }).callPackage ./package.nix { };
}
```

# incomposability - autoloading

- we have to chose, to auto-load or not to auto-load
  - auto-loading is the lesser of two evils..
- question: how to auto-load?

# future work

- flake-parts parity
    - packages (multi-arch!)
    - overlays
    - inputs-outputs
    - devShells (nix-shell, devenv)

- vm, container emulators
    - qemu (nixos-anywhere vm?)
    - docker (arion!)
    - with network and DNS!!

- collaboration
    - host weekly 1 hr meeting?
    - want to discuss this idea (not this implementation)!
    - (i will likely be using/ pursuing this implementation)

# thanks!

- project: https://github.com/aforemny/cake
- email: aforemny@posteo.de
