require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- Project and Dashboard shortcuts
map("n", "<leader>fp", "<cmd>Telescope find_files cwd=~/Projects<cr>", { desc = "Find file in Projects" })
map("n", "<leader>db", "<cmd>NvDash<cr>", { desc = "Open Dashboard" })

-- Jupyter / Molten shortcuts
map("n", "<leader>ji", ":MoltenInit<CR>", { desc = "Jupyter: Init kernel", silent = true })
map("n", "<leader>jl", ":MoltenEvaluateLine<CR>", { desc = "Jupyter: Run line", silent = true })
map("v", "<leader>jv", ":<C-u>MoltenEvaluateVisual<CR>gv", { desc = "Jupyter: Run selection", silent = true })
map("n", "<leader>jr", ":MoltenReevaluateCell<CR>", { desc = "Jupyter: Re-run cell", silent = true })
map("n", "<leader>jd", ":MoltenDelete<CR>", { desc = "Jupyter: Delete cell output", silent = true })
map("n", "<leader>jo", ":MoltenEnterOutput<CR>", { desc = "Jupyter: Enter output", silent = true })
