{ _ }:
{
  services.resilio = {
    enable = true;
    checkForUpdates = false;
    deviceName = "locke";
    enableWebUI = true;
    httpListenAddr = "127.0.0.1";
    httpListenPort = 8888;
    directoryRoot = "/home/jdb";
    listeningPort = 4444;
    downloadLimit = 0;
    uploadLimit = 0;
  };
  users.users.rslsync = {
    isSystemUser = true;
    extraGroups = [
      "jdb"
      "rslsync"
    ];
  };
  # systemd.tmpfiles.rules = [ "Z /home/jdb 0775 jdb jdb -" ];
  networking.firewall.allowedTCPPorts = [ 4444 ];
}
