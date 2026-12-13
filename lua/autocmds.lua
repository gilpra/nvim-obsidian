local augroup = vim.api.nvim_create_augroup("ObsidianConfig", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

-- Highlight yanked text.
autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
	end,
})

-- Close special buffers with q.
autocmd("FileType", {
	group = augroup,
	pattern = { "help", "checkhealth", "query", "qf", "lspinfo" },
	callback = function(args)
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = args.buf, silent = true })
	end,
})

-- Reload buffers after checking out another branch in Neogit.
autocmd("User", {
	group = augroup,
	pattern = "NeogitBranchCheckout",
	callback = function()
		vim.schedule(function()
			vim.cmd("checktime")
		end)
	end,
})
