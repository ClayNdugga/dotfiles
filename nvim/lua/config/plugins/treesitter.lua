return {
	{

		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter.configs").setup({
				ensure_installed = {
					"c", "lua", "javascript", "typescript", "python",
					"vim", "vimdoc", "query", "markdown", "markdown_inline"
				},
				sync_install = false,
				auto_install = true,
				highlight = {
					enable = true,
					additional_vim_regex_highlighting = false,
				},
			})
		end,
	},
	{
		'nvim-treesitter/nvim-treesitter-context',
		dependencies = { 'nvim-treesitter/nvim-treesitter' },
		config = function()
			require('treesitter-context').setup({
				enable = true,
				max_lines = 3, -- How many lines the window should span
				min_window_height = 0,
				line_numbers = true,
				multiline_threshold = 20,
				trim_scope = 'outer',
				mode = 'cursor', -- Line used to calculate context. 'cursor', 'topline'
				separator = nil,
			})
		end
	}
}
