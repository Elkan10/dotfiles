{self, inputs, ...}: {
    flake-file.inputs = {
        nvf.url = "github:NotAShelf/nvf";
        nvim-ghost = {
            url = "github:subnut/nvim-ghost.nvim";
            flake = false;
        };
    };
    
    perSystem = {pkgs, ...}: {
        packages.myNeovim = (inputs.nvf.lib.neovimConfiguration {
            inherit pkgs;
            modules = [ (inputs.import-tree ../../nvim) ];
            extraSpecialArgs = { flakeInputs = inputs; };
        }).neovim;
    };

    flake.nixosModules.neovim = {pkgs, ...}: {
        environment.systemPackages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.myNeovim
        ];
        environment.sessionVariables = {
            EDITOR = "nvim";
        };
    };
}
