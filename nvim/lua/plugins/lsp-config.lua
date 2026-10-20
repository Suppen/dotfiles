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
		if client:supports_method("textDocument/inlayHint", ev.buf) then
			vim.lsp.inlay_hint.enable(true, { buffer = ev.buf })
		end

		-- Highlight references to the symbol under the cursor
		if client:supports_method("textDocument/documentHighlight", ev.buf) then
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
		-- Neovim's defaults: grn rename, gra code action, gri implementation; grr references is handled by telescope
		map("K", vim.lsp.buf.hover, "Show Hover")
		map("<C-k>", vim.lsp.buf.signature_help, "Signature Help")
		map("<leader>wa", vim.lsp.buf.add_workspace_folder, "Add Workspace Folder")
		map("<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove Workspace Folder")
		map("<leader>wl", function()
			print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
		end, "List Workspace Folders")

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
				group = vim.api.nvim_create_augroup("eslint_fix_all_" .. ev.buf, { clear = true }),
				command = "LspEslintFixAll",
			})
		end
	end,
})

return {
	-- Mason LSP manager
	{
		"mason-org/mason.nvim",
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
	-- Install servers through Mason and enable them
	-- (blink.cmp adds its completion capabilities to every server by itself)
	{
		"mason-org/mason-lspconfig.nvim",
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig",
			"saghen/blink.cmp",
		},
		opts = {
			ensure_installed = {
				"lua_ls",
				"ts_ls",
				"eslint",
				"html",
				"cssls",
				"tailwindcss",
				"jsonls",
			},
			automatic_enable = {
				exclude = {
					"rust_analyzer", -- Rust is handled by rustaceanvim
				},
			},
		},
	},
	-- LSP config
	{
		"neovim/nvim-lspconfig",
		config = function()
			-- HLS comes from ghcup to match the installed GHC, not from Mason, so enable it explicitly
			vim.lsp.enable("hls")

			-- Validate and complete JSON files (package.json, tsconfig.json, ...) against their official schemas
			vim.lsp.config("jsonls", {
				-- Load the schema catalogue only when jsonls actually starts
				before_init = function(_, config)
					config.settings.json.schemas = require("schemastore").json.schemas()
				end,
				settings = {
					json = {
						validate = { enable = true },
					},
				},
			})
		end,
	},
	-- JSON schema catalogue for jsonls
	{
		"b0o/SchemaStore.nvim",
		lazy = true,
	},
}
