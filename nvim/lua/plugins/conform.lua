local formatters_by_ft = {
	typescript = { "prettierd" },
	typescriptreact = { "prettierd" },
	javascript = { "prettierd" },
	javascriptreact = { "prettierd" },
	json = { "prettierd" },
	css = { "prettierd" },
	html = { "prettierd" },
	markdown = { "prettierd" },
	lua = { "stylua" },
}

-- Install a formatter through Mason (formatter and Mason package names match)
local checked = {}
local function ensure_installed(name)
	if checked[name] then
		return
	end
	checked[name] = true

	local registry = require("mason-registry")
	registry.refresh(function()
		local ok, pkg = pcall(registry.get_package, name)
		if not ok then
			vim.notify(name .. " not found in the Mason registry", vim.log.levels.ERROR)
		elseif not pkg:is_installed() then
			pkg:install({}, function(success, err)
				if not success then
					vim.schedule(function()
						vim.notify("Installing " .. name .. " failed: " .. tostring(err), vim.log.levels.ERROR)
					end)
				end
			end)
		end
	end)
end

return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	init = function()
		-- Install a filetype's formatters the first time a file of that type is opened
		vim.api.nvim_create_autocmd("FileType", {
			pattern = vim.tbl_keys(formatters_by_ft),
			callback = function(ev)
				for _, name in ipairs(formatters_by_ft[ev.match]) do
					ensure_installed(name)
				end
			end,
		})
	end,
	opts = {
		formatters_by_ft = formatters_by_ft,
		-- Default format options
		default_format_opts = {
			lsp_format = "fallback",
		},
		-- Format on save
		format_on_save = {
			timeout_ms = 500,
			lsp_format = "fallback",
		},
	},
}
