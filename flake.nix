{
  inputs = {
    nixpkgs.url = "git+https://github.com/NixOS/nixpkgs?shallow=1&ref=nixos-25.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    {
      overlays.emacs-and-tools = final: super:
        let emacs-and-tools =
              final.callPackage ./pkgs/emacs-and-tools {};
        in { inherit emacs-and-tools; };
        
      nixosConfigurations.doge = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          { config.nixpkgs.overlays = [ self.overlays.emacs-and-tools ]; }
          ./configuration.nix
        ];
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages."${system}";
      in
      {
        formatter = pkgs.nixfmt-rfc-style;
        checks.mordi = pkgs.hello;
      }
    );
}
