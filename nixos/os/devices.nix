{
  pkgs,
  ...
}:

{
  # networking
  networking = {
    hostName = "Libertas";
    wireless.iwd.enable = true;
    networkmanager = {
      enable = true;
      wifi = {
        backend = "iwd";
        scanRandMacAddress = false;
        powersave = false;
      };
    };
    proxy = {
      httpProxy = "http://127.0.0.1:10808";
      httpsProxy = "http://127.0.0.1:10808";
      noProxy = "localhost,127.0.0.1,192.168.0.0/16,fe80::/10";
    };
    firewall = {
      enable = true;
      allowedTCPPorts = [
        5173
        5005
      ];
    };
    # interfaces.wlan0.macAddress = "";
  };
  services.resolved.enable = true;

  # bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # The Realtek RTL8821CE (rtw88) drops off the PCIe bus during ASPM L1 and deep power-save transitions, which kills the radio until reboot, so disable both as the kernel's DMI quirk does for affected machines.
  boot.extraModprobeConfig = ''
    options rtw88_pci disable_aspm=1
    options rtw88_core disable_lps_deep=1
  '';

  # bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false; # don't auto enable
  };
  services.blueman.enable = true;

  # audio
  security.rtkit.enable = true; # needed by pipewire
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  services.pulseaudio.enable = false;

  # power management
  powerManagement.powertop.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.printing = {
    enable = true;
    drivers = with pkgs; [ hplip ];
  };

  # touchpad
  services.libinput = {
    enable = true;
    touchpad.disableWhileTyping = false;
  };
}
