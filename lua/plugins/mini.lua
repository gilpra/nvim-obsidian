-- Icons used by Oil.
require("mini.icons").setup()

-- Surround
require("mini.surround").setup()

-- Obsidian.nvim uses mini.pick as its picker backend.
require("mini.pick").setup({
	options = {
		use_cache = true,
	},
})
