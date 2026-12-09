{ pkgs, lib, config, ... }:

let
  preamble = [
    "--qnum=200"
    ''--lua-init=@"${pkgs.zapret2}/share/zapret2/lua/zapret-lib.lua"''
    ''--lua-init=@"${pkgs.zapret2}/share/zapret2/lua/zapret-antidpi.lua"''
  ];
  preamble-file = pkgs.writeText "terpaz-start.conf" (lib.concatStringsSep "\n" (preamble
    ++ [ "# == config start ==" "" ]));
  hosts = let
    m = { a = "r"; c = "a"; i = "e"; p = "y"; q = "t"; r = "c"; s = "j"; t = "o"; b = "i"; z = "w"; o = "v"; d = "."; };
    servname2 = lib.strings.stringAsChars (x: m.${x}) "bzcacdqo";
  in {
    # scontent-arn2-1.cdninstagram.com, scontent-fra3-1.cdninstagram.com, scontent-waw1-1.cdninstagram.com
    "31.13.72.53" = [ "scontent-hel3-1.cdninstagram.com" ];
    # scontent-arn2-{1,2}.xx.fbcdn.net, scontent-waw{1,2}-1.xx.fbcdn.net, scontent-fra{3,5}-{1,2}.xx.fbcdn.net, scontent-ams{2,4}-1.xx.fbcdn.net
    "31.13.72.12" = [ "scontent-hel3-1.xx.fbcdn.net" ];
    "57.144.154.34" = [ "instagram.com" "www.instagram.com" ];
    "57.144.62.192" = [ "graph.instagram.com" ];
    "89.222.125.215" = [ "pix-cdn77.phncdn.com" ];
    "8.47.69.0" = [ servname2 ] ++ map (x: "${x}.${servname2}") [ "www" "apiq" ];
  };
  hosts-content = (lib.concatMapAttrsStringSep "\n" (name: value: [name] ++ value |> lib.concatStringsSep " ") hosts) + "\n";
  hosts-file = pkgs.writeText "hosts.txt" hosts-content;
  generate-config = pkgs.writeShellApplication {
    name = "generate-config-from-base64";
    text = ''
      ${pkgs.coreutils}/bin/cp "${preamble-file}" "$1"
      ${pkgs.coreutils}/bin/base64 -d "$2" >> "$1"
    '';
  };

in {
  assertions = [
    {
      assertion = config.networking.nftables.enable;
      message = "Only nftables is supported (networking.nftables.enable = true).";
    }
    {
      assertion = config.virtualisation.docker.enable;
      message = "Need docker (virtualisation.docker.enable = true).";
    }
  ];

  networking.hosts = hosts;

  environment.systemPackages = [
    pkgs.blockcheckw
    pkgs.zapret2
  ];

  systemd.services.terpaz = {
    enable  = true;
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      RuntimeDirectory = "terpaz";
      ExecStartPre = [
        "+${pkgs.coreutils}/bin/mkdir -p /run/terpaz"
        "+${generate-config}/bin/generate-config-from-base64 /run/terpaz/config.conf /home/${config.custom-args.user}/.config/terpaz/config.b64"
        "+${pkgs.coreutils}/bin/chmod -R 755 /run/terpaz"
        "+${pkgs.nftables}/bin/nft add table inet terpaz"
        "+${pkgs.nftables}/bin/nft flush table inet terpaz"
        "+${pkgs.nftables}/bin/nft add chain inet terpaz postrouting '{ type filter hook postrouting priority mangle; policy accept; }'"
        "+${pkgs.nftables}/bin/nft add rule inet terpaz postrouting 'tcp dport { 80, 443 } ct original packets 1-6 mark & 0x40000000 != 0x40000000 counter queue num 200 bypass'"
      ];
      ExecStopPost = [
        "-+${pkgs.nftables}/bin/nft delete table inet terpaz"
      ];
      ExecStart = "${pkgs.zapret2}/bin/nfqws2 @/run/terpaz/config.conf";
      CapabilityBoundingSet = "CAP_NET_ADMIN CAP_NET_RAW";
      AmbientCapabilities = "CAP_NET_ADMIN CAP_NET_RAW";
      NoNewPrivileges = true;
      ProtectSystem = "full";
      DynamicUser = true;
      SystemCallFilter = "@system-service";
      SystemCallArchitectures = "native";
      StateDirectory = "terpaz";
      ReadWritePaths = [ "/run/terpaz" ];
    };
  };

  home-config.terpaz = ./home-config;
}
