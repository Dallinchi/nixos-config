# Description:
# Early OOM Daemon for Linux.
# earlyoom checks the amount of available memory and free swap up to 10 times a second (less often if there is a lot of free memory).
# By default if both are below 10%, it will kill the largest process (highest oom_score).
# The percentage value is configurable via command line arguments.

{
  flake.modules.nixos.earlyoom = {...}: {
    services.systembus-notify.enable = true;

    services.earlyoom = {
      enable = true;
      freeMemThreshold = 10; # Trigger when free RAM drops below 10%
      freeSwapThreshold = 10; # Trigger when free swap drops below 10%
      enableNotifications = true; # Optional: send desktop notifications when killing
    };
  };
}

