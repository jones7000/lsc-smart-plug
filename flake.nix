{
  description = "ESPHome dev shell for LSC Smart Connect power plugs (BK7231N)";

  inputs = {
    # nixos-unstable ships ESPHome 2026.11.x (contains the LibreTiny pulse_counter fix)
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs:
        {
          default = pkgs.mkShell {
            packages = [ pkgs.esphome ];

            shellHook = ''
              echo "ESPHome $(esphome version | cut -d' ' -f2)"
            '';
          };
        });
    };
}
