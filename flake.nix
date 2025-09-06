
{
  inputs = {
    nixpkgs.url = "git+https://github.com/NixOS/nixpkgs?shallow=1&ref=nixos-25.05";
    emacs-and-tools = {
      url = "git+https://github.com/plutotulp/emacs-and-tools.git?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      emacs-and-tools,
      flake-utils,
    }:
    {
      inherit nixpkgs;

      overlays.emacs-and-tools = emacs-and-tools.overlays.default;

      nixosConfigurations.doge = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          emacs-and-tools.nixosModules.default
          ./configuration.nix
        ];
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = builtins.attrValues self.overlays;
        };
      in
      {
        formatter = pkgs.nixfmt-rfc-style;
        checks.mordi = pkgs.hello;
        packages = {
          inherit (pkgs) emacs-and-tools;
        };
      }
    );
}
