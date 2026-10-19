-- AI Code completion

-- WARNING: I expect this to explode at any moment. Supermaven has been bought by Cursor, which has no plans of
-- continuing it
--
-- Alternatives:
-- * Copilot
-- * Windsurf
-- * minutet-ai
-- * llama.vim

return {
	"supermaven-inc/supermaven-nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		disable_inline_completion = true,
	},
}
