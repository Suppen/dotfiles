-- AI Code completion

-- INFO: Supermaven has apparently died. This was expected, as it was discontinued. It has been disabled. This file is
-- kept because of the alternatives listed below. I just need to start using one of them
--
-- Alternatives:
-- * Copilot
-- * Windsurf
-- * minutet-ai
-- * llama.vim

return {
	"supermaven-inc/supermaven-nvim",
	enabled = false,
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		disable_inline_completion = true,
	},
}
