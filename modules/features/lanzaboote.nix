{inputs, ...}: {
    flake-file.inputs = {
        lanzaboote.url = "github:nix-community/lanzaboote/v1.1.0";
    };

    flake.nixosModules.lanzaboote = {pkgs, lib, ...}: {
        imports = [
            inputs.lanzaboote.nixosModules.lanzaboote
        ];

        environment.systemPackages = [
            pkgs.sbctl
        ];

        boot.loader.systemd-boot.enable = lib.mkForce false;

        boot.lanzaboote = {
            enable = true;
            pkiBundle = "/var/lib/sbctl";
        };
    };
}
