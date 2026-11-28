{pkgs, flakeInputs, ...}: 
let
    simple-websocket-server = pkgs.python3Packages.buildPythonPackage rec {
        pname = "simple-websocket-server";
        version = "0.4.4"; 
        pyproject = true;
        build-system = [ pkgs.python3Packages.setuptools ];
        src = pkgs.python3Packages.fetchPypi {
            inherit pname version;
            hash = "sha256-0IOqpp7vy2/IfACdcgwMfW/o2VE13Bj4VaVohXbDOuY=";
        };
        doCheck = false;
    };
    ghostPython = pkgs.python3.withPackages (ps : [ps.pynvim ps.requests simple-websocket-server]);
in
    {
    vim = {
        extraPlugins.nvim-ghost = {
            package = pkgs.vimUtils.buildVimPlugin {
                name = "nvim-ghost";
                src = flakeInputs.nvim-ghost;
            };
            setup = /* lua */ ''
                vim.g.nvim_ghost_use_script = 1
                vim.g.nvim_ghost_python_executable = "${ghostPython}/bin/python";

                vim.cmd([[
                    augroup nvim_ghost_user_autocommands
                    au User *overleaf.com setfiletype tex
                    au User *github.com,*reddit.com setfiletype markdown
                    augroup END
                    ]])
                '';
        };
    };
}
