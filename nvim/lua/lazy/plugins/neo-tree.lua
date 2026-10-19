-- File explorer

return {
	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		lazy = false, -- Neo-tree lazily loads itself
		dependencies = {
			"nvim-lua/plenary.nvim",
			"MunifTanjim/nui.nvim",
			"nvim-tree/nvim-web-devicons",
		},
		keys = {
			{ "<leader>nt", "<cmd>Neotree filesystem toggle<cr>", desc = "Toggle Neotree filesystem" },
			{ "<leader>ng", "<cmd>Neotree git_status toggle<cr>", desc = "Toggle Neotree git status" },
			{ "<leader>nb", "<cmd>Neotree buffers toggle<cr>", desc = "Toggle Neotree buffers" },
			{ "<leader>no", "<cmd>Neotree document_symbols toggle<cr>", desc = "Toggle Neotree symbol outline" },
			{ "<leader>nf", "<cmd>Neotree reveal<cr>", desc = "Reveal file in Neotree" },
		},
		opts = {
			close_if_last_window = true,
			window = {
				width = 30,
				position = "left",
				mappings = {
					["s"] = "vsplit_with_window_picker",
					["S"] = "split_with_window_picker",
					["<cr>"] = "open_with_window_picker",
				},
			},
			sources = {
				"filesystem",
				"git_status",
				"buffers",
				"document_symbols",
			},
			filesystem = {
				use_libuv_file_watcher = true,
			},
		},
	},
	{
		"antosha417/nvim-lsp-file-operations",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-neo-tree/neo-tree.nvim", -- makes sure that this loads after Neo-tree.
		},
		config = function()
			require("lsp-file-operations").setup()
		end,
	},
	{
		"s1n7ax/nvim-window-picker",
		version = "2.*",
		config = function()
			-- NOTE For color of the picker bar, see the config of the nightfox plugin

			require("window-picker").setup({
				filter_rules = {
					include_current_win = false,
					autoselect_one = true,
					-- filter using buffer options
					bo = {
						-- if the file type is one of following, the window will be ignored
						filetype = { "neo-tree", "neo-tree-popup", "notify" },
						-- if the buffer type is one of following, the window will be ignored
						buftype = { "terminal", "quickfix" },
					},
				},
			})
		end,
	},
}
