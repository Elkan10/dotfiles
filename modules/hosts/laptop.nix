{ inputs, self, ... }:
{
    flake.nixosConfigurations.laptop = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            inputs.disko.nixosModules.disko
            self.nixosModules.laptop-disko
            self.nixosModules.laptop-hardware
            self.nixosModules.lanzaboote
            self.nixosModules.laptop-options 
            self.nixosModules.basic-settings
            self.nixosModules.battery-control

            self.nixosModules.firefox
            self.nixosModules.noctalia
            self.nixosModules.hyprland

            self.nixosModules.terminal
            self.nixosModules.bash

            self.nixosModules.languages
            self.nixosModules.neovim
            self.nixosModules.kanata

            self.nixosModules.proton-vpn
            self.nixosModules.distrobox

            self.nixosModules.minecraft
        ];
    };

    flake.nixosModules.laptop-options = {
        networking.hostName = "laptop";
        my-hyprland.monitors = [
            {
                output = "eDP-1";
                mode = "1920x1080@60";
                position = "0x0";
                scale = 1.0;
                workspaces = [ 1 2 3 ];
            }
        ];
    };

    flake-file.inputs = { 
        disko.url = "github:nix-community/disko";
    };

    flake.nixosModules.laptop-disko = {...}: {
        disko.devices = {
            disk.main = {
                type = "disk";
                device = "/dev/nvme0n1";
                content = {
                    type = "gpt";
                    partitions = {
                        ESP = {
                            size = "512M";
                            type = "EF00";
                            content = {
                                type = "filesystem";
                                format = "vfat";
                                mountpoint = "/boot";
                                mountOptions = [ "umask=0077" ];
                            };
                        };
                        luks = {
                            size = "100%";
                            content = {
                                type = "luks";
                                name = "crypted";
                                settings.allowDiscards = true;
                                content = {
                                    type = "lvm_pv";
                                    vg = "pool";
                                };
                            };
                        };
                    };
                };
            };
            lvm_vg.pool = {
                type = "lvm_vg";
                lvs = {
                    swap = {
                        size = "8G";
                        content = {
                            type = "swap";
                            resumeDevice = true;
                        };
                    };
                    root = {
                        size = "100%FREE";
                        content = {
                            type = "filesystem";
                            format = "ext4";
                            mountpoint = "/";
                        };
                    };
                };
            };
        };
    };

    flake.nixosModules.laptop-hardware = {lib, ...}: {
        boot.initrd.availableKernelModules = [ "xhci_pci" "thunderbolt" "nvme" "usb_storage" "sd_mod" ];
        boot.initrd.kernelModules = [ ];
        boot.kernelModules = [ "kvm-intel" ];
        boot.extraModulePackages = [ ];

        nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
        hardware.cpu.intel.updateMicrocode = true;
        
        hardware.bluetooth = {
            enable = true;
            powerOnBoot = true;
            settings = {
                General.Experimental = true;
                General.Enable = "Source,Sink,Media,Socket";
                Policy.AutoEnable = true;
            };
        };

        services.fwupd.enable = true;
    };
}
