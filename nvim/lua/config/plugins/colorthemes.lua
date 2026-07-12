return {
	{
		"catppuccin/nvim",
		name = "catppuccin",
		config = function()
			require("catppuccin").setup({
				flavour = "mocha", -- latte, frappe, macchiato, mocha
				transparent_background = true,
				-- background = { -- :h background
					-- 	light = "latte",
					-- 	dark = "mocha",
					-- },
					term_colors = true, -- sets terminal colors (e.g. `g:terminal_color_0`)
					dim_inactive = {
						enabled = false, -- dims the background color of inactive window
						shade = "dark",
						percentage = 0.15, -- percentage of the shade to apply to the inactive window
					},
					styles = {
						sidebars = "transparent",
						floats = "transparent",
					},
				})
				-- vim.cmd.colorscheme "catppuccin"
			end,
		},
		{
			"folke/tokyonight.nvim",
			lazy = false,
			priority = 1000,
			config = function()
				require("tokyonight").setup({
					style = "night", -- storm, moon, night, day
					transparent = true, -- Enable transparent background
					terminal_colors = true,
					styles = {
						comments = { italic = true },
						keywords = { italic = true },
						functions = {},
						variables = {},
						sidebars = "transparent", -- sidebar transparency
						floats = "transparent", -- float window transparency
					},
					sidebars = { "qf", "help", "terminal" }, -- transparency for these
					day_brightness = 0.3,
					hide_inactive_statusline = false,
					dim_inactive = false,
					lualine_bold = false,
				})
				-- vim.cmd.colorscheme("tokyonight")
			end,
		}, 
		{ 
			"ellisonleao/gruvbox.nvim",
			priority = 1000,
			config = function()
				require("gruvbox").setup({
				  terminal_colors = true, -- add neovim terminal colors
				  undercurl = true,
				  underline = true,
				  bold = true,
				  italic = {
					 strings = true,
					 emphasis = true,
					 comments = true,
					 operators = false,
					 folds = true,
				  },
				  strikethrough = true,
				  invert_selection = false,
				  invert_signs = false,
				  invert_tabline = false,
				  inverse = true, -- invert background for search, diffs, statuslines and errors
				  contrast = "hard", -- can be "hard", "soft" or empty string
				  palette_overrides = {},
				  overrides = {},
				  dim_inactive = false,
				  transparent_mode = true,
				})
				-- vim.cmd("colorscheme gruvbox")
				-- vim.cmd.colorscheme "catppuccin"
			end
		}
	}
