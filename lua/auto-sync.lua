local SCRIPT = vim.fn.stdpath("config") .. "/scripts/vault-sync"

local function handle_result(res)
	vim.schedule(function()
		local out = vim.trim(res.stdout or "")
		local err = vim.trim(res.stderr or "")

		if res.code ~= 0 then
			local reason = err ~= "" and err or "no error message"
			vim.notify(("Vault sync failed (exit %d):\n%s"):format(res.code, reason), vim.log.levels.WARN)
			return
		end

		local count = out:match("^committed:(%d+)")
		if count then
			local n = tonumber(count)
			vim.notify(
				("Vault synced: %d %s committed and pushed"):format(n, n == 1 and "file" or "files"),
				vim.log.levels.INFO
			)
		end
	end)
end

vim.api.nvim_create_autocmd("VimEnter", {
	group = vim.api.nvim_create_augroup("VaultSync", { clear = true }),
	callback = function()
		if vim.fn.executable(SCRIPT) == 0 then
			vim.notify("Vault sync script not found or not executable:\n" .. SCRIPT, vim.log.levels.WARN)
			return
		end
		vim.system({ SCRIPT }, { text = true }, handle_result)
	end,
})
