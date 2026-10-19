-- Display of available keybindings

return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		-- Names for key prefixes
		spec = {
			{ "<leader>d", group = "Debug" },
			{ "<leader>f", group = "Find" },
			{ "<leader>h", group = "Git hunks" },
			{ "<leader>n", group = "Neo-tree" },
			{ "<leader>t", group = "Toggle" },
			{ "<leader>w", group = "Workspace" },
			{ "<leader>x", group = "Trouble" },
		},
	},
	keys = {
		{
			"<leader>?",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Buffer Local Keymaps (which-key)",
		},
	},
}
