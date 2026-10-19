-- Git in the sign column

return {
	"lewis6991/gitsigns.nvim",
	opts = {
		on_attach = function(bufnr)
			local gs = package.loaded["gitsigns"]

			local function map(mode, lhs, rhs, opts)
				opts = opts or {}
				opts.buffer = bufnr
				vim.keymap.set(mode, lhs, rhs, opts)
			end

			-- Hunk navigation; in diff mode, keep the built-in change jumps
			map("n", "]c", function()
				if vim.wo.diff then
					vim.cmd.normal({ "]c", bang = true })
				else
					gs.nav_hunk("next")
				end
			end, { desc = "Next hunk" })
			map("n", "[c", function()
				if vim.wo.diff then
					vim.cmd.normal({ "[c", bang = true })
				else
					gs.nav_hunk("prev")
				end
			end, { desc = "Previous hunk" })

			-- Staging a hunk that is already staged unstages it
			map("n", "<leader>hs", gs.stage_hunk, { desc = "[H]unk [S]tage/unstage" })
			map("n", "<leader>hr", gs.reset_hunk, { desc = "[H]unk [R]eset" })
			map("v", "<leader>hs", function()
				gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, { desc = "[H]unk [S]tage/unstage" })
			map("v", "<leader>hr", function()
				gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, { desc = "[H]unk [R]eset" })
			map("n", "<leader>hS", gs.stage_buffer, { desc = "[H]unk [S]tage buffer" })
			map("n", "<leader>hp", gs.preview_hunk, { desc = "[H]unk [P]review" })
			map("n", "<leader>hi", gs.preview_hunk_inline, { desc = "[H]unk preview [I]nline" })
			map("n", "<leader>hb", function()
				gs.blame_line({ full = true })
			end, { desc = "[H]unk [B]lame" })
			map("n", "<leader>tb", gs.toggle_current_line_blame, { desc = "[T]oggle [B]lame for current line" })
			map("n", "<leader>hd", gs.diffthis, { desc = "[H]unk [D]iff against index" })
			map("n", "<leader>hD", function()
				gs.diffthis("~")
			end, { desc = "[H]unk [D]iff against last commit" })
		end,
	},
}
