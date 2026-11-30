-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Display dasboard
vim.keymap.set("n", "<leader>=", ":lua Snacks.dashboard()<CR>", { desc = "Dashboard" })

-- Exit insert mode
vim.keymap.set("i", "jj", "<ESC>", { silent = true })

-- Esc to exit terminal mode
vim.keymap.set("t", "<esc>", "<C-\\><C-n>", { desc = "exit terminal" }) -- that way Esc in terminal mode allows exiting to normal mode, I hate doing ctrl-\,ctrl-n to do that

-- source vim config
vim.keymap.set("n", "<leader>uv", ":source $HOME/.config/nvim/init.lua <CR>", { desc = "Source nvim config" })

-- in visual mode, move selected line down or up
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", {desc = "Move selection down"})
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", {desc = "Move selection up"})

-- Keep cursor centered when scrolling
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

-- in visual mode, does NOT overwrite your clipboard and paste the content of clipboard
--vim.keymap.set("x", "<leader>p", [["_dP]])
vim.keymap.set({ "n", "x" }, "=p", [["0P]], { desc = "Paste from yank register" })

-- don't put deleted selection to clipboard
vim.keymap.set({ "n", "v" }, "=d", '"_d', { desc = "Delete, don't put to clipboard" })

-- indent paragraph with cursor stays in place
vim.keymap.set("n", "=a", "ma=ap'a", { desc = "Indent current paragraph, cursor in place" })

-- next search keeps cursor centered
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- scroll in insert mode
vim.keymap.set("i", "<C-E>", "<C-X><C-E>", { silent = true })
vim.keymap.set("i", "<C-Y>", "<C-X><C-Y>", { silent = true })

-- resize window
vim.keymap.set("n", "<C-+>", [[<cmd>vertical resize +5<cr>]]) -- agrandit la fenêtre verticalement
vim.keymap.set("n", "<C-->", [[<cmd>vertical resize -5<cr>]]) -- réduit la taille de la fenêtre verticalement
vim.keymap.set("n", "<C->>", [[<cmd>horizontal resize +2<cr>]]) -- agrandit la fenêtre horizontalement en appuyant sur Shift et =
vim.keymap.set("n", "<C-<>", [[<cmd>horizontal resize -2<cr>]]) -- réduit la taille de la fenêtre horizontalement en appuyant sur Shift et -

-- start Ipython
local repl = require("python_interactive")
vim.keymap.set("n", "<leader>ci", repl.start_python, { desc = "Start IPython" })
vim.keymap.set("n", "<leader>cp", repl.start_python_autoreload, { desc = "Start IPython with autoreload" })
