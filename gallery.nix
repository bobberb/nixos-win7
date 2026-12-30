{self}: {
  name = "win7-gallery";
  node.pkgsReadOnly = false;
  enableOCR = true;
  nodes.desktop = {pkgs, ...}: {
    imports = [self.nixosModules.default];
    virtualisation = { memorySize = 5120; cores = 4; };
    environment.etc."afterglow.png".source = pkgs.runCommand "afterglow.png" {} ''
      ${pkgs.librsvg}/bin/rsvg-convert ${./afterglow.svg} -o "$out"
    '';
    programs.ydotool.enable = true;
    services.displayManager.autoLogin = { enable = true; user = "demo"; };
    users.users.demo = { isNormalUser = true; uid = 1000; };
    environment.systemPackages = with pkgs.kdePackages; [dolphin kate kcalc];
    # Seed only the disposable account with the wizard's user preferences.
    system.activationScripts.demo = {
      deps = ["users"];
      text = ''
        dir=/home/demo/.config
        mkdir -p "$dir/Kvantum"
        printf '[OOTB]\nwizardRun=true\n' > "$dir/aerothemeplasmarc"
        printf '[General]\ntheme=Windows7Aero\n' > "$dir/Kvantum/kvantum.kvconfig"
        printf '[Daemon]\nAutolock=false\n' > "$dir/kscreenlockerrc"
        printf '[Mouse]\ncursorTheme=aero-drop\ncursorSize=32\n' > "$dir/kcminputrc"
        printf '[KDE]\nLookAndFeelPackage=authui7\n[General]\nfont=Segoe UI,9\nmenuFont=Segoe UI,9\ntoolBarFont=Segoe UI,9\n' > "$dir/kdeglobals"
        chown -R demo:users "$dir"
      '';
    };
  };
  testScript = ''
    desktop.start()
    desktop.wait_for_unit("graphical.target")
    desktop.wait_until_succeeds("pgrep -u demo aeroshell", timeout=180)
    def launch(command: str) -> None:
        desktop.succeed("runuser -u demo -- env XDG_RUNTIME_DIR=/run/user/1000 systemd-run --user --collect /run/current-system/sw/bin/" + command)

    def capture(name: str, text: str) -> None:
        desktop.wait_for_text(text, timeout=180)
        desktop.sleep(4)
        desktop.screenshot(name)

    launch("plasma-apply-lookandfeel -a authui7")
    desktop.wait_until_succeeds("journalctl -b -t aeroshell | grep -i SevenStart", timeout=420)
    desktop.succeed("runuser -u demo -- env XDG_RUNTIME_DIR=/run/user/1000 systemd-run --user --wait --collect /run/current-system/sw/bin/plasma-apply-wallpaperimage /etc/afterglow.png")
    desktop.sleep(5)
    launch("dolphin")
    capture("files", "Documents|Downloads")
    desktop.send_key("alt-f4")
    desktop.sleep(15)
    desktop.screenshot("desktop")
    # Clamp the relative pointer to the bottom left, then aim inside the orb.
    desktop.succeed("ydotool mousemove -- -3000 3000")
    desktop.sleep(2)
    desktop.succeed("ydotool mousemove -- 10 -10")
    desktop.sleep(2)
    desktop.succeed("ydotool click 0xC0")
    desktop.sleep(20)
    desktop.screenshot("start")
    desktop.send_key("esc")
    desktop.sleep(4)
    launch("libreoffice --writer --nologo")
    capture("writer", "Page Style|characters|Styles Table")
    desktop.send_key("alt-f4")
    desktop.sleep(5)
    desktop.succeed("runuser -u demo -- sh -c 'printf \"Welcome to NixOS Win7\\n\\nDesktop notes\\n\\n- Plasma 6\\n- AeroThemePlasma\\n- Aero icons\\n\" > /home/demo/Notes.txt'")
    launch("kwrite /home/demo/Notes.txt")
    desktop.wait_for_text("Desktop notes|Aero icons|Welcome to NixOS", timeout=180)
    desktop.send_key("meta_l-left")
    desktop.sleep(2)
    launch("kcalc")
    desktop.wait_until_succeeds("pgrep -u demo kcalc", timeout=90)
    desktop.sleep(15)
    desktop.send_key("meta_l-right")
    desktop.sleep(3)
    desktop.send_chars("7")
    desktop.sleep(12)
    desktop.screenshot("apps")
  '';
}
