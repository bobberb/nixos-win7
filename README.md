# NixOS Win7

[Win98](https://github.com/bobberb/nixos-win98) · [XP](https://github.com/bobberb/nixos-xp) · **Win7**

A Windows 7-style desktop on NixOS, built around [AeroThemePlasma](https://github.com/aeroshell-desktop/aerothemeplasma). This is a separate Plasma 6 Wayland session with its own shell, not just a colour scheme. It includes the PlymouthVista boot animation in 7 style, matching SDDM greeter, Segoe UI, UAC-style authentication prompts and the Qt build of LibreOffice.

| Boot | Sign in |
| --- | --- |
| ![PlymouthVista](screenshots/boot.png) | ![SDDM](screenshots/login.png) |

![Aero desktop](screenshots/desktop.png)

![Start menu](screenshots/start.png)

![Dolphin file manager](screenshots/files.png)

![KWrite and KCalc](screenshots/apps.png)

![LibreOffice Writer](screenshots/writer.png)

## Install

Use a fresh account first. The setup wizard changes shared Plasma settings, including those used by stock Plasma. Back up your profile and avoid applying other desktop themes or conflicting plasma-manager settings to that account.

Add the input to your flake:

```nix
inputs.win7.url = "github:bobberb/nixos-win7";
```

With `win7` in scope in `outputs`, add `win7.nixosModules.default` to your system's `modules` list. The module enables Plasma 6, SDDM and Plymouth and selects the Aero session. Remove competing login themes and duplicate LibreOffice installations first. No Home Manager module is needed.

Rebuild, reboot and select **AeroThemePlasma** at sign-in. Complete the first-login wizard. Keep the pinned Plasma version when trying the configuration: the shell is built against Plasma internals. Lucida Console is not bundled; see [upstream installation notes](https://github.com/nyakase/aerothemeplasma-nix) for encrypted boot prompts.

## Reproduce the screenshots

The desktop gallery uses [Afterglow](afterglow.svg), an original Aero-inspired wallpaper. The module leaves your wallpaper alone.

On x86-64 Linux with KVM available to the Nix builder:

```sh
nix build .#checks.x86_64-linux.boot-gallery -o result-boot
nix build .#checks.x86_64-linux.gallery -o result-desktop
```

The [boot VM](boot-gallery.nix) holds Plymouth on screen before starting SDDM. The [desktop VM](gallery.nix) uses a disposable auto-login account with preconfigured Aero preferences instead of stepping through the wizard. Neither auto-login nor the demo files are part of the [installed module](desktop.nix). Graphics effects can differ on real hardware.

## Contributions and credits

Preserve the default Aero appearance. For changes inspired by other projects, include the source, licence and comparable VM screenshots. Keep alternative styles optional.

The desktop and artwork come from the AeroThemePlasma and AeroShell contributors, packaged by [nyakase and contributors](https://github.com/nyakase/aerothemeplasma-nix). Boot animation by [PlymouthVista](https://github.com/furkrn/PlymouthVista). This repository's Nix integration is [GPL-3.0](LICENSE); upstream software, fonts and artwork retain their respective licences.
