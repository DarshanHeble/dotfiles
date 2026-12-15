require "nvchad.options"

-- add yours here!

-- local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!

-- Python host & jupytext PATH for Jupyter/Molten
local jupyter_venv = vim.fn.expand "~/.local/share/nvim/jupyter-venv/bin"
vim.g.python3_host_prog = jupyter_venv .. "/python"
vim.env.PATH = jupyter_venv .. ":" .. vim.env.PATH
