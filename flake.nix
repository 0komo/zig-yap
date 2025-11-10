{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flakelight.url = "github:nix-community/flakelight";
    flakelight.inputs.nixpkgs.follows = "nixpkgs";

    zig-flake.url = "github:silversquirl/zig-flake";
    zig-flake.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs = { flakelight, zig-flake, ... }@inputs:
    flakelight ./. {
      inherit inputs;
      devShell.packages = pkgs: with zig-flake.packages.${pkgs.system}; [
        zig_0_15_2
        zig_0_15_2.zls
      ];
    };
}
