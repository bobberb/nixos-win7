{
  description = "A Windows 7-style Aero desktop for NixOS";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/a70507a5bf7d2cf17e49402ec3da4471a4d2867d";
    flake-parts = {
      url = "github:hercules-ci/flake-parts/63bf28d1422cb81de4e64a29cb4c7b92ca5d97fc";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    aero = {
      url = "github:nyakase/aerothemeplasma-nix/50464ed585a4aec676029b922e7413ec89b74049";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
  };
  outputs = {self, nixpkgs, aero, ...}: let
    test = file: nixpkgs.legacyPackages.x86_64-linux.testers.runNixOSTest (import file {inherit self;});
  in {
    nixosModules.default.imports = [aero.nixosModules.aerothemeplasma-nix ./desktop.nix];
    checks.x86_64-linux = {
      boot-gallery = test ./boot-gallery.nix;
      gallery = test ./gallery.nix;
    };
  };
}
