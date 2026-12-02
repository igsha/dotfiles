{ config, lib, pkgs, ... }:

{
  virtualisation = {
    containers.registries.settings = {
      registries.search = {
        registries = [ "docker.io" "quay.io" ];
      };
    };
    docker = {
      enable = true;
      autoPrune.enable = true;
      rootless.enable = true;
      daemon.settings = lib.optionalAttrs config.networking.nftables.enable {
        "firewall-backend" = "nftables";
      };
      extraPackages = lib.optionals config.networking.nftables.enable [
        pkgs.nftables
      ];
    };
    libvirtd.enable = true;
    podman.enable = true;
  };

  programs.virt-manager.enable = true;

  environment.systemPackages = with pkgs; [
    virtiofsd
  ];
}
