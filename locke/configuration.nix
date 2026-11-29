# Native machine settings; shared settings live one directory above.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # "To use the latest ZFS-compatible Kernel currently available:"
  # Note this might jump back and forth as kernels are added or removed.
  # https://wiki.nixos.org/wiki/ZFS#Selecting_the_latest_ZFS-compatible_Kernel
  zfsCompatibleKernelPackages = lib.filterAttrs (
    name: kernelPackages:
    (builtins.match "linux_[0-9]+_[0-9]+" name) != null
    && (builtins.tryEval kernelPackages).success
    && (!kernelPackages.${config.boot.zfs.package.kernelModuleAttribute}.meta.broken)
  ) pkgs.linuxKernel.packages;
  latestKernelPackage = lib.last (
    lib.sort (a: b: (lib.versionOlder a.kernel.version b.kernel.version)) (
      builtins.attrValues zfsCompatibleKernelPackages
    )
  );
in
{
  imports = [
    ./hardware-configuration.nix
    ./tmux.nix
  ];
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    kernelPackages = latestKernelPackage;
    zfs.forceImportRoot = false;
    # initrd.luks.devices."luks-2c66f21c-f35d-406f-abc9-2bf63e973cc5".device =
    #  "/dev/disk/by-uuid/2c66f21c-f35d-406f-abc9-2bf63e973cc5";
  };

  networking.hostName = "locke";
  networking.networkmanager.enable = true;
  users.users.jdb.extraGroups = [ "networkmanager" ];
  services = {
    xserver.enable = true;
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
    xserver.xkb = {
      layout = "us";
      variant = "";
    };
    printing.enable = true;
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

  };
  security.rtkit.enable = true; # ?

  programs.firefox.enable = true;
  environment.systemPackages = with pkgs; [
    proton-vpn
    protonmail-desktop
    spotify
  ];
}
