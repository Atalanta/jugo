{
  description = "Jugo FT4 and FT8";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  inputs.libjugo = {
    url = "github:Atalanta/libjugo";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, libjugo }:
    let
      systems = builtins.attrNames libjugo.packages;
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in {
      packages = libjugo.packages;

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [ (pkgs.ruby.withPackages (gems: [ gems.rspec gems.pry ])) ]
            ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.alsa-utils ];
          JUGO_FT8_LIB = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/lib/libjugo${pkgs.stdenv.hostPlatform.extensions.sharedLibrary}";
          JUGO_FT8_TEST_WAVS = "${libjugo.inputs.ft8_lib}/test/wav";
        };
      });
    };
}
