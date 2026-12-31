{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.libjugo = {
    url = "github:Atalanta/libjugo";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, libjugo }:
    let pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = [ (pkgs.ruby.withPackages (gems: [ gems.rspec ])) ];
        JUGO_FT8_LIB = "${libjugo.packages.x86_64-linux.default}/lib/libjugo.so";
        JUGO_FT8_RECORDING = "${libjugo.inputs.ft8_lib}/test/wav/191111_110130.wav";
        JUGO_FT4_RECORDING = "${libjugo}/tests/fixtures/reply_800hz_snr-14.wav";
      };
    };
}
