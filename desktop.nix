{pkgs, lib, ...}: {
  boot.plymouth.enable = true;
  services.desktopManager.plasma6.enable = true;
  services.displayManager = {
    defaultSession = lib.mkOverride 90 "aerothemeplasma";
    sddm = {
      enable = true;
      # The greeter imports QtMultimedia and Plasma’s keyboard layout QML.
      extraPackages = with pkgs.kdePackages; [qtmultimedia plasma-workspace];
    };
  };
  programs.aeroshell = {
    enable = true;
    fonts.segoe.enable = true;
    polkit.enable = true;
    aerothemeplasma = {
      enable = true;
      sddm.enable = true;
      plymouth.enable = true;
    };
  };
  environment.systemPackages = [pkgs.libreoffice-qt];
}
