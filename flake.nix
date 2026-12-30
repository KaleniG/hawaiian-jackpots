{
  description = "Hawaiian Jackpots, an iPhone game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        hawaiian-jackpots = pkgs.callPackage ./package.nix { };
        default = hawaiian-jackpots;
      };

      overlays.default = final: _prev: {
        hawaiian-jackpots = final.callPackage ./package.nix { };
      };

      # programs.hawaiian-jackpots.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./hawaiian-jackpots} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
