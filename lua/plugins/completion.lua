local map = vim.keymap.set

local group = vim.api.nvim_create_augroup("ObsidianCompletion", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = group,
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not client or client.name ~= "obsidian-ls" then
			return
		end
		vim.bo[ev.buf].completeopt = "menu,menuone,noselect,fuzzy,nosort,popup"
		vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
	end,
})

map("i", "<Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, desc = "Completion: next item" })

map("i", "<S-Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, desc = "Completion: previous item" })

map("i", "<CR>", function()
	if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
		return "<C-y>"
	end
	return "<CR>"
end, { expr = true, desc = "Completion: accept selected item" })
