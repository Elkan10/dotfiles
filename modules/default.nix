{inputs, ...}: {
    imports = [ 
        inputs.flake-file.flakeModules.dendritic 
        inputs.flake-file.flakeModules.auto-follow
    ];

    flake-file.inputs = {
        flake-file.url = "github:denful/flake-file";

        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        flake-parts.url = "github:hercules-ci/flake-parts";
        import-tree.url = "github:vic/import-tree";
        wrappers.url = "github:lassulus/wrappers";
    };
}
