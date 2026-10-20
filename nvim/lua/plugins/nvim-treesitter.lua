-- Great awareness of the code

local ensure_installed = {
	"typescript",
	"javascript",
	"tsx",
	"json",
	"html",
	"css",
	"scss",
	"lua",
	"rust",
	"toml",
	"dockerfile",
	"gitignore",
	"markdown",
}

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- The main branch does not support lazy loading
		build = ":TSUpdate",
		dependencies = {
			"mason-org/mason.nvim", -- Provides the tree-sitter CLI and puts it on the PATH
		},
		config = function()
			local ts = require("nvim-treesitter")

			-- Parsers are built with the tree-sitter CLI; install it through Mason first if it's missing
			local registry = require("mason-registry")
			registry.refresh(function()
				local ok, pkg = pcall(registry.get_package, "tree-sitter-cli")
				if not ok then
					vim.notify("tree-sitter-cli not found in the Mason registry", vim.log.levels.ERROR)
				elseif pkg:is_installed() then
					ts.install(ensure_installed)
				else
					pkg:install({}, function(success, err)
						vim.schedule(function()
							if success then
								ts.install(ensure_installed)
							else
								vim.notify("Installing tree-sitter-cli failed: " .. tostring(err), vim.log.levels.ERROR)
							end
						end)
					end)
				end
			end)

			-- The main branch no longer enables features itself; start them per buffer
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
				callback = function(ev)
					local lang = vim.treesitter.language.get_lang(ev.match)
					if not lang then
						return
					end

					-- Replacement for auto_install: fetch missing parsers in the background.
					-- Highlighting kicks in the next time the file is opened (or after :e).
					if
						not vim.list_contains(ts.get_installed(), lang)
						and vim.list_contains(ts.get_available(), lang)
					then
						if registry.is_installed("tree-sitter-cli") then
							ts.install(lang)
						end
						return
					end

					if pcall(vim.treesitter.start, ev.buf, lang) then
						vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-context",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		config = function()
			require("treesitter-context").setup()
		end,
	},
}
