--  See `:help lua-guide-autocommands`

local set = vim.opt_local

-- TODO: Has some issues when working on big projects.
-- Trigger a check when the window gains focus or a buffer is entered
--
-- vim.opt.autoread = true
-- vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
-- 	pattern = "*",
-- 	command = "checktime",
-- })
vim.opt.autoread = false

-- Set local settings for terminal buffers
vim.api.nvim_create_autocmd("TermOpen", {
	desc = "Terminal window config",
	group = vim.api.nvim_create_augroup("custom-term-open", {}),
	callback = function()
		set.number = false
		set.relativenumber = false
		set.scrolloff = 0
	end,
})

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})
