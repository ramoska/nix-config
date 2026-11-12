-- Gutter diff markers (like PhpStorm's change bars) against the working-copy
-- parent (@-) in jj repos, falling back to git's index in plain git repos.

local function jj_source()
	local function refresh(buf_id)
		local path = vim.api.nvim_buf_get_name(buf_id)
		if path == "" then
			return
		end
		local dir = vim.fs.dirname(path)
		local fileset = 'file:"' .. vim.fs.basename(path):gsub('[\\"]', "\\%0") .. '"'
		-- --ignore-working-copy: don't snapshot on every call (fast, no lock contention)
		vim.system(
			{ "jj", "file", "show", "--ignore-working-copy", "-r", "@-", "--", fileset },
			{ cwd = dir, text = true },
			vim.schedule_wrap(function(res)
				if not vim.api.nvim_buf_is_valid(buf_id) then
					return
				end
				-- Missing in @- (new file) -> empty reference, so everything shows as added
				local ref = res.code == 0 and res.stdout or ""
				pcall(MiniDiff.set_ref_text, buf_id, ref)
			end)
		)
	end

	local group = vim.api.nvim_create_augroup("MiniDiffJj", { clear = true })

	return {
		name = "jj",
		attach = function(buf_id)
			local path = vim.api.nvim_buf_get_name(buf_id)
			if path == "" or vim.fs.root(path, ".jj") == nil then
				return false -- let the next source (git) try
			end
			refresh(buf_id)
			-- @- changes after `jj new`, `jj squash`, etc., so re-read on focus/enter
			vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained" }, {
				group = group,
				buffer = buf_id,
				callback = function()
					refresh(buf_id)
				end,
			})
		end,
		detach = function(buf_id)
			pcall(vim.api.nvim_clear_autocmds, { group = group, buffer = buf_id })
		end,
	}
end

return {
	{
		"nvim-mini/mini.icons",
		opts = {},
		lazy = false,
		specs = {
			{ "nvim-tree/nvim-web-devicons", enabled = false, optional = true },
		},
		init = function()
			package.preload["nvim-web-devicons"] = function()
				require("mini.icons").mock_nvim_web_devicons()
				return package.loaded["nvim-web-devicons"]
			end
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			options = {
				theme = "auto",
				component_separators = "|",
				section_separators = "",
			},
		},
	},
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {},
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer Local Keymaps (which-key)",
			},
		},
	},
	{
		"nvim-mini/mini.diff",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			local diff = require("mini.diff")
			diff.setup({
				view = {
					style = "sign",
					signs = { add = "▎", change = "▎", delete = "▁" },
				},
				source = { jj_source(), diff.gen_source.git() },
			})

			vim.keymap.set("n", "<leader>go", diff.toggle_overlay, { desc = "Toggle diff overlay" })
		end,
	},
}
