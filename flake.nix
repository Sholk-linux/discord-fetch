{
  description = "Like fastfetch, but for your Discord status";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      mkDiscordFetch = pkgs: pkgs.rustPlatform.buildRustPackage {
        pname = "discord-fetch";
        version = "0.2.0";
        src = self;
        cargoLock.lockFile = ./Cargo.lock;

        meta = with pkgs.lib; {
          description = "Like fastfetch, but for your Discord status";
          homepage = "https://github.com/Sholk-linux/discord-fetch";
          license = licenses.gpl3Only;
          maintainers = [ ];
          mainProgram = "discord-fetch";
          platforms = platforms.linux ++ platforms.darwin;
        };
      };
    in {
      packages = nixpkgs.lib.genAttrs systems (system:
        let package = mkDiscordFetch nixpkgs.legacyPackages.${system};
        in {
          discord-fetch = package;
          default = package;
        });

      overlays.default = final: prev: {
        discord-fetch = mkDiscordFetch final;
      };

      homeModules = {
        default = ./nix/home-manager.nix;
        discord-fetch = ./nix/home-manager.nix;
      };

      apps = nixpkgs.lib.genAttrs systems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.discord-fetch}/bin/discord-fetch";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            cargo
            rustc
            rustfmt
            clippy
          ];
        };
      });
    };
}
