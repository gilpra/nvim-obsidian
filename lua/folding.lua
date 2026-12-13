vim.o.viewoptions = "folds,cursor"

local group = vim.api.nvim_create_augroup("MarkdownFolding", { clear = true })

local function is_real_file(buf)
	return vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= ""
end

-- Enable fold treesitter
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = "markdown",
	callback = function()
		vim.opt_local.foldmethod = "expr"
		vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
		_G.obsidian_foldtext = function()
			local first = vim.trim(vim.fn.getline(vim.v.foldstart))
			local count = vim.v.foldend - vim.v.foldstart + 1
			return first .. " [" .. count .. " lines] "
		end
		vim.wo.foldtext = "v:lua.obsidian_foldtext()"
		vim.opt_local.foldlevel = 99
	end,
})

-- Save state
vim.api.nvim_create_autocmd("BufWinLeave", {
	group = group,
	pattern = "*.md",
	callback = function(args)
		if is_real_file(args.buf) then
			vim.cmd("silent! mkview")
		end
	end,
})

-- Recovery state
vim.api.nvim_create_autocmd("BufWinEnter", {
	group = group,
	pattern = "*.md",
	callback = function(args)
		if not is_real_file(args.buf) then
			return
		end
		local ok, parser = pcall(vim.treesitter.get_parser, args.buf)
		if ok and parser then
			parser:parse(true)
		end
		vim.cmd("silent! loadview")
	end,
})
