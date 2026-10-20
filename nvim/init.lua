-- Leader key is SPACE
vim.g.mapleader = " "

-- Norwegian layout: ø and æ act as [ and ] for all previous/next jumps
vim.keymap.set({ "n", "x", "o" }, "ø", "[", { remap = true })
vim.keymap.set({ "n", "x", "o" }, "æ", "]", { remap = true })

-- Search all subdirectories of the root
vim.opt.path:append("**")

-- Remember the position in the file when closing it
vim.api.nvim_create_autocmd("BufReadPost", {
	pattern = "*",
	callback = function()
		local last_pos = vim.fn.line("'\"")
		if last_pos > 1 and last_pos <= vim.fn.line("$") then
			vim.cmd("normal! g'\"")
		end
	end,
})

-- Look and feel
vim.opt.updatetime = 300 -- Milliseconds of inactivity before CursorHold fires (LSP reference highlights)
vim.opt.scrolloff = 5 -- Show a few lines above/below the cursor when scrolling to top/bottom

-- Wrap long lines
vim.opt.wrap = true

-- Line numbers and signs
vim.opt.number = true
vim.opt.numberwidth = 3
vim.opt.signcolumn = "yes"
vim.opt.relativenumber = true -- Show line numbers as relative to the current one
vim.opt.colorcolumn = "120"
vim.opt.textwidth = 120

-- Search options
vim.opt.ignorecase = true -- Ignore case when searching
vim.opt.smartcase = true -- Don't ignore case when search contains uppercase chars

-- Tab Options
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = false

-- Allow copy and paste from system clipboard
vim.opt.clipboard = "unnamed"

-- Delete empty space from the end of lines on every save
vim.api.nvim_create_autocmd("BufWritePre", {
	callback = function(ev)
		-- Two trailing spaces are a hard line break in Markdown
		if vim.bo[ev.buf].filetype == "markdown" then
			return
		end
		-- Keep the cursor where it is and the last search pattern intact
		local view = vim.fn.winsaveview()
		vim.cmd([[keeppatterns %s/\s\+$//e]])
		vim.fn.winrestview(view)
	end,
})

-- Turn off backup
vim.opt.backup = false
vim.opt.swapfile = false

-- Treesitter folding
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99

-- Load plugins
require("config.lazy")
