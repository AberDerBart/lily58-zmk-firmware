{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    zmk-nix = {
      url = "github:lilyinstarlight/zmk-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, zmk-nix }: let
    forAllSystems = nixpkgs.lib.genAttrs (nixpkgs.lib.attrNames zmk-nix.packages);
    src = nixpkgs.lib.sourceFilesBySuffices self [ ".board" ".cmake" ".conf" ".defconfig" ".dts" ".dtsi" ".json" ".keymap" ".overlay" ".shield" ".yml" "_defconfig" ];
    zephyrDepsHash = "sha256-gsqiTDJLAihVyBXVFlgXwqRmlREcFJctKpl4tEWmVlY="; # replace with the hash from the first build's error
  in {
    packages = forAllSystems (system: let
      zmk = zmk-nix.legacyPackages.${system};
    in rec {
      default = firmware;

      firmware = zmk.buildSplitKeyboard {
        name = "firmware";
        inherit src zephyrDepsHash;
        board = "nice_nano_v2";
        shield = {
          left = "lily58_left";
          right = "lily58_right nice_view_adapter nice_view_cs_p008 nice_view";
        };
        centralPart = "right";
        enableZmkStudio = true;
      };

      settings_reset = zmk.buildKeyboard {
        name = "settings_reset";
        inherit src zephyrDepsHash;
        board = "nice_nano_v2";
        shield = "settings_reset";
      };

      flash = zmk-nix.packages.${system}.flash.override { inherit firmware; };
      update = zmk-nix.packages.${system}.update;
    });

    devShells = forAllSystems (system: {
      default = zmk-nix.devShells.${system}.default;
    });
  };
}
