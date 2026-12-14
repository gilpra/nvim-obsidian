local vault = vim.fn.expand("~/Documents/obsidian-vaults")

local function sync()
	if vim.fn.executable("vault-sync") == 0 then
		return
	end

	vim.system({ "vault-sync" }, { text = true }, function(res)
		if res.code ~= 0 then
			vim.schedule(function()
				vim.notify("vault-sync gagal:\n" .. (res.stderr or ""), vim.log.levels.WARN)
			end)
		end
	end)
end

vim.api.nvim_create_autocmd("VimEnter", {
	group = vim.api.nvim_create_augroup("VaultSync", { clear = true }),
	callback = function()
		if vim.startswith(vim.fn.getcwd(), vault) then
			sync()
		end
	end,
})
