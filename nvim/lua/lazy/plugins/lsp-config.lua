-- LSP stuff

--------------
-- Mappings --
--------------

-- Use LspAttach autocommand to only map the following keys
-- after the language server attaches to the current buffer
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspConfig", {}),
	callback = function(ev)
		-- Enable inlay hints
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client.server_capabilities.inlayHintProvider then
			vim.lsp.inlay_hint.enable(true, { buffer = ev.buf })
		end

		-- in lsp-config.lua, inside the LspAttach callback
		if client.server_capabilities.documentHighlightProvider then
			local group = vim.api.nvim_create_augroup("lsp_document_highlight_" .. ev.buf, { clear = true })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				buffer = ev.buf,
				group = group,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd("CursorMoved", {
				buffer = ev.buf,
				group = group,
				callback = vim.lsp.buf.clear_references,
			})
		end

		-- Buffer local mappings.
		-- See `:help vim.lsp.*` for documentation on any of the below functions
		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { silent = true, buffer = ev.buf, desc = desc })
		end

		map("gD", vim.lsp.buf.declaration, "Go to [D]eclaration")
		map("gd", vim.lsp.buf.definition, "Go to [D]efinition")
		map("gy", vim.lsp.buf.type_definition, "Go to [T]ype [D]efinition")
		map("gi", vim.lsp.buf.implementation, "Go to [I]mplementation")
		--map("gr", vim.lsp.buf.references) --Handled by telescope
		map("K", vim.lsp.buf.hover, "Show Hover")
		map("<C-k>", vim.lsp.buf.signature_help, "Signature Help")
		map("<leader>wa", vim.lsp.buf.add_workspace_folder, "Add Workspace Folder")
		map("<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove Workspace Folder")
		map("<leader>wl", function()
			print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
		end, "List Workspace Folders")
		map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
		map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
		map("<leader>gf", function()
			vim.lsp.buf.format({
				async = true,
				filter = function(client)
					-- JS/TS formatting is handled by Prettier via conform.nvim
					return client.name ~= "ts_ls" and client.name ~= "eslint"
				end,
			})
		end, "[F]ormat buffer")

		-- Add key binding to organize imports in TypeScript
		if client.name == "ts_ls" then
			map("<leader>oi", function()
				vim.lsp.buf.code_action({
					apply = true,
					context = { only = { "source.organizeImports" } },
				})
			end, "[O]rganize [I]mports")
		end

		-- Apply ESLint auto-fixes on save
		if client.name == "eslint" then
			vim.api.nvim_create_autocmd("BufWritePre", {
				buffer = ev.buf,
				command = "LspEslintFixAll",
			})
		end
	end,
})

return {
	-- Mason LSP manager
	{
		"williamboman/mason.nvim",
		opts = {
			ui = {
				icons = {
					package_installed = "✓",
					package_pending = "➜",
					package_uninstalled = "✗",
				},
			},
		},
	},
	-- LSP config
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason.nvim",
			"saghen/blink.cmp",
		},
		config = function()
			vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { noremap = true, silent = true })

			local capabilities = require("blink.cmp").get_lsp_capabilities()

			local servers = {
				"lua_ls",
				"ts_ls",
				"eslint",
				"html",
				"cssls",
				"tailwindcss",
				"hls",
				-- Rust is handled by rustaceanvim
			}
			for _, server in ipairs(servers) do
				vim.lsp.enable(server)
				vim.lsp.config(server, { capabilities = capabilities })
			end
		end,
	},
}
