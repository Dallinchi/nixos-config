{
  flake.modules.nixos.wireshark = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      wireshark
    ];
  };
}
