-- Keymaps Configuration
-- This file defines custom keybindings for general navigation,
-- LSP, and Telescope fuzzy finder, inspired by VSCode-like shortcuts.

-- <leader> is set in `init.lua`.

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })

-- Telescope keymaps
local fzf = require("fzf-lua")

-- Open command palette (like VSCode)
vim.keymap.set("n", "<leader>:", fzf.commands, { desc = "Command palette" })

-- Toggle file explorer
vim.keymap.set("n", "<leader>fe", ":NvimTreeToggle<CR>", { noremap = true, silent = true })

-- useful fzf-lua bindings
vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Find buffers" })
vim.keymap.set("n", "<leader>gr", fzf.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fg", fzf.git_files, { desc = "Git files" })
vim.keymap.set("n", "<leader>ss", fzf.lsp_document_symbols, { desc = "Document symbols" })
vim.keymap.set("n", "<leader>xx", fzf.diagnostics_workspace, { desc = "Diagnostics" })

-- Press 'gl' to show the full diagnostic message in a floating window
vim.keymap.set('n', 'gl', vim.diagnostic.open_float)
