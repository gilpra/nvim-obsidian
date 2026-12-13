-- Native completion untuk obsidian.nvim (tanpa blink.cmp / nvim-cmp).
-- Completion disediakan oleh in-process LSP "obsidian-ls"; di sini kita
-- hanya mengaktifkan vim.lsp.completion untuk client tersebut.

local map = vim.keymap.set

local group = vim.api.nvim_create_augroup("ObsidianCompletion", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = group,
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not client or client.name ~= "obsidian-ls" then
			return
		end

		-- Buffer-local, supaya completeopt global (options.lua) tidak berubah.
		-- noselect : tidak ada item terpilih otomatis, mencegah salah-accept
		--            dan pembuatan note baru yang tidak disengaja
		-- fuzzy    : fuzzy matching bawaan Neovim
		-- nosort   : pertahankan urutan dari server
		-- popup    : tampilkan preview/dokumentasi note di jendela popup
		vim.bo[ev.buf].completeopt = "menu,menuone,noselect,fuzzy,nosort,popup"

		vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
	end,
})

-- Completion popup (insert mode)
map("i", "<Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, desc = "Completion: next item" })

map("i", "<S-Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, desc = "Completion: previous item" })

-- Enter hanya menerima item jika sudah ada yang dipilih; kalau tidak, newline biasa.
map("i", "<CR>", function()
	if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
		return "<C-y>"
	end
	return "<CR>"
end, { expr = true, desc = "Completion: accept selected item" })
