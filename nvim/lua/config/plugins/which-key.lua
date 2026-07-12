return {
	"folke/which-key.nvim",
	opts = {
		preset = "modern",
	},
	config = function()
		require("which-key").setup()
	end,
}
