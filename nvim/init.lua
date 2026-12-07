-- Options {{{

local is_windows = vim.fn.has("win32") == 1
vim.g.is_windows = is_windows and 1 or 0 -- read as g:is_windows by after/plugin/asynctask.vim

if is_windows then
	vim.g.python3_host_prog = "c:/Windows/py.exe"
else
	-- venv must contain pynvim: python3 -m venv --clear venv && venv/bin/pip install pynvim
	local venv_python = vim.fn.stdpath("config") .. "/venv/bin/python"
	if vim.fn.executable(venv_python) == 1 then
		vim.g.python3_host_prog = venv_python
	end
end

vim.o.shortmess = "caAOstT"
vim.o.cursorline = true
vim.o.cursorcolumn = true

vim.o.foldmarker = "{{{,}}}"
vim.o.foldmethod = "marker"
vim.o.foldnestmax = 1

vim.o.showmode = false -- Don't show the mode in the command line

vim.o.backup = true
vim.opt.backupdir = vim.opt.backupdir - "."

vim.o.wrap = false

vim.o.cmdheight = 2
vim.o.confirm = true
vim.o.showmatch = true
vim.o.wildmode = "longest:full,list:full"
vim.o.title = true

vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true

vim.o.virtualedit = "all"
vim.o.history = 10000
vim.o.scrolloff = 3
vim.o.sidescrolloff = 5
vim.o.sidescroll = 5
vim.o.visualbell = true
vim.o.infercase = false

--Set highlight on search
vim.o.hlsearch = true

--Make line numbers default
vim.wo.number = true

--Enable mouse mode
vim.o.mouse = "nv"

--Enable break indent
vim.o.breakindent = true

--Save undo history
vim.opt.undofile = true

--Case insensitive searching UNLESS /C or capital in search
vim.o.ignorecase = true
vim.o.smartcase = true

--Decrease update time
vim.o.updatetime = 250
vim.wo.signcolumn = "yes"

--Set colorscheme
vim.o.termguicolors = true

-- Set completeopt to have a better completion experience
vim.o.completeopt = "menuone,noselect"

-- Limit the height of the pumenu
vim.opt.pumheight = 10

-- set listchars=tab:▸\ ,trail:·,extends:>,precedes:<,nbsp:+
vim.o.list = true
vim.opt.listchars = vim.opt.listchars + { tab = "▸ ", trail = "·" }
-- vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.o.timeoutlen = 300
vim.o.lazyredraw = true

-- disable some of the built in plugins
-- vim.g.loaded_netrwPlugin = 1
-- vim.g.loaded_netrw = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tar = 1
vim.g.loaded_zipPlugin = 1
vim.g.loaded_zip = 1
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_ruby_provider = 0
-- 	- "none": No border.
-- - "single": A single line box.
-- - "double": A double line box.
-- - "rounded": Like "single", but with rounded corners ("╭" etc.).
-- - "solid": Adds padding by a single whitespace cell.
-- - "shadow": A drop shadow effect by blending with the background.
-- vim.o.winborder = "single"

vim.diagnostic.config({
	virtual_text = false,
	virtual_lines = false,
	signs = true,
	underline = true,
	update_in_insert = false,
	severity_sort = false,
})
-- }}}

-- Commands  {{{

-- local DiagnosticToggleState = false
vim.api.nvim_create_user_command("DiagnosticToggle", function()
	local current = vim.diagnostic.config().virtual_lines
	local config
	if not current then
		config = { current_line = true }
	else
		config = false
	end

	vim.diagnostic.config({ virtual_lines = config })
end, { force = true, desc = "Toggle the diagnostic 'virtual_lines'" })

vim.api.nvim_create_user_command("GetHighlightGroups", function()
	local synstack = vim.fn.synstack(vim.fn.line("."), vim.fn.col("."))
	local result = {}
	for _, syn in ipairs(synstack) do
		table.insert(result, vim.fn.synIDattr(syn, "name"))
	end
	print(vim.inspect(result))
end, { force = true, desc = "Print the highlight groupd under the cursor" })

-- nnoremap  \cd :cd %:p:h<CR>|:pwd
vim.api.nvim_create_user_command(
	"Cd",
	"cd %:p:h",
	{ force = true, desc = "cd to the directory of the current file" }
)

-- taken from "sbulav/nredir.nvim"
vim.api.nvim_create_user_command("Redir", function(opts)
	local function removeAscii(text)
		for k, v in pairs(text) do
			-- Remove all the ansi escape characters
			text[k] = string.gsub(v, "[\27\155][][()#;?%d]*[A-PRZcf-ntqry=><~]", "")
		end
		return text
	end

	local function starts_with(str, start)
		return str:sub(1, #start) == start
	end

	local cmd = opts.args
	local result = {}

	if cmd == nil or cmd == "" then
		table.insert(result, "Attempt to execute empty command!")
	elseif starts_with(cmd, "!") then
		-- System command
		result = removeAscii(vim.fn.systemlist(string.sub(cmd, 2)))
	else
		-- Vim EX command
		result = vim.fn.split(vim.fn.execute(cmd), "\n")
	end

	vim.api.nvim_command("botright vnew")
	local buf = vim.api.nvim_get_current_buf()

	vim.api.nvim_buf_set_name(0, "Redir '" .. cmd .. "'")

	vim.opt_local.buftype = "nofile"
	vim.opt_local.swapfile = false
	vim.opt_local.bufhidden = "wipe"
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, result)
end, { force = true, nargs = 1, complete = "command", desc = "Redirect cmd output to buffer" })

-- vim.api.nvim_create_user_command("Testing", function(opts)
-- 	local gitlab = require("gitlab")
-- 	gitlab.report_jobs()
-- end, { force = true, nargs = 0, bang = true })

-- vim.api.nvim_create_user_command("Testing", function(opts)
-- 	-- local Terminal = require("toggleterm.terminal").Terminal
-- 	-- local lazygit = Terminal:new({ cmd = "lazygit", hidden = true })
-- end, { force = true, nargs = 0, bang = true })
-- }}}

-- Keymaps {{{

vim.keymap.set("n", "<Space>o", "moo<Esc>`o", { desc = "Add line below without moving cursor" })
vim.keymap.set("n", "<Space>O", "moO<Esc>`o", { desc = "Add line above without moving cursor" })

vim.keymap.set("n", "\\/", function()
	local line = vim.fn.getline(".")
	line = vim.fn.substitute(line, "\\", "/", "g")
	vim.fn.setline(".", line)
end, { silent = true, desc = "Swap \\ with /" })

vim.keymap.set("n", "\\\\", function()
	local line = vim.fn.getline(".")
	line = vim.fn.substitute(line, "/", "\\", "g")
	vim.fn.setline(".", line)
end, { silent = true, desc = "Swap / with \\" })

-- Make the mouse behave the way that I want
vim.keymap.set("n", "<RightDrag>", "<Nop>")
vim.keymap.set("n", "<RightRelease>", "<MiddleRelease>")
vim.keymap.set("n", "<RightMouse>", "<MiddleMouse>")

vim.keymap.set("i", "<RightDrag>", "<Nop>")
vim.keymap.set("i", "<RightRelease>", "<MiddleRelease>")
vim.keymap.set("i", "<RightMouse>", "<MiddleMouse>")

vim.keymap.set({ "n", "i", "x", "c", "t" }, "<LeftRelease>", '"+y')

vim.keymap.set("n", "'", "`", { desc = "Make ' go to exact postition" })
vim.keymap.set("n", "`", "'", { desc = "make ` go to begining of line" })

--Remap for dealing with word wrap
vim.keymap.set("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

vim.keymap.set("n", "S", ":%s/<C-r><C-w>//g<left><left>", { desc = "Substitute word under cursor" })

vim.keymap.set(
	"n",
	"<leader>e",
	vim.diagnostic.open_float,
	{ desc = "Show diagnostic [E]rror messages" }
)
vim.keymap.set(
	"n",
	"<leader>q",
	vim.diagnostic.setloclist,
	{ desc = "Open diagnostic [Q]uickfix list" }
)

vim.keymap.set(
	"n",
	"<C-]>",
	"g<C-]>",
	{ desc = "jump to the tag directly when there is only one match" }
)

vim.keymap.set("c", "<C-p>", function()
	return vim.fn.wildmenumode() == 1 and "<C-p>" or "<Up>"
end, { expr = true })

vim.keymap.set("c", "<C-n>", function()
	return vim.fn.wildmenumode() == 1 and "<C-n>" or "<Down>"
end, { expr = true })
-- }}}

-- {{{ My Autocmds

local general_group = vim.api.nvim_create_augroup("general", { clear = true })

vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
	group = general_group,
	pattern = "Jenkinsfile*",
	callback = function()
		vim.opt.filetype = "groovy"
	end,
})

vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
	group = general_group,
	pattern = "exture-fep.ini",
	callback = function()
		vim.opt.filetype = "json"
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = general_group,
	pattern = "netrw",
	callback = function()
		vim.opt_local.bufhidden = "delete"
	end,
	desc = "Delete hidden netrw buffers",
})

vim.api.nvim_create_autocmd("FileType", {
	group = general_group,
	pattern = "*",
	callback = function()
		vim.opt.formatoptions = vim.opt.formatoptions + { "j", "c" }
		vim.opt.formatoptions = vim.opt.formatoptions - { "r", "o" }
	end,
	desc = "Set some global formatting options",
})

vim.api.nvim_create_autocmd("BufEnter", {
	group = general_group,
	pattern = "*",
	callback = function()
		if vim.o.filetype ~= "help" then
			vim.opt.cursorcolumn = true
			vim.opt.cursorline = true
			vim.opt.number = true
		end
	end,
	desc = "Set line number and disable cursorline / column",
})

vim.api.nvim_create_autocmd("BufLeave", {
	group = general_group,
	pattern = "*",
	callback = function()
		if vim.o.filetype ~= "help" then
			vim.opt.cursorcolumn = false
			vim.opt.cursorline = false
			vim.opt.relativenumber = false
			vim.opt.number = true
		end
	end,
	desc = "Set line number and disable cursorline / column",
})

vim.api.nvim_create_autocmd("TermEnter", {
	group = general_group,
	pattern = "*",
	callback = function()
		if vim.o.filetype ~= "fzf" then
			vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { buffer = true })
			-- vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { desc = "Enable Esc in terminal mode" })
			vim.keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], { buffer = true })
		end
	end,
	desc = "Set esc in the terminal window",
})

local bigfile_group = vim.api.nvim_create_augroup("BigFileSettings", { clear = true })

vim.api.nvim_create_autocmd({ "BufReadPre" }, {
	group = bigfile_group,
	pattern = "*",
	callback = function(ev)
		-- Set threshold (e.g., 2 MB)
		local max_filesize = 8 * 1024 * 1024
		local check, err = vim.uv.fs_stat(ev.match)

		if check and check.size > max_filesize then
			-- Disable heavy UI/editing options
			vim.opt_local.syntax = "off"
			vim.opt_local.swapfile = false
			vim.opt_local.bufhidden = "unload"
			-- vim.opt_local.undolevels = -1
			vim.opt_local.foldmethod = "manual"

			-- Checked by the treesitter FileType autocmd, which then skips this buffer
			vim.b[ev.buf].bigfile = true
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = bigfile_group,
	callback = function(ev)
		if vim.b[ev.buf].bigfile then
			-- The built-in FileType handler sets 'syntax' after this autocmd, overriding
			-- the "off" from BufReadPre, so switch it off once that has run.
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(ev.buf) then
					vim.bo[ev.buf].syntax = "OFF"
				end
			end)

			-- Note: You may also need to configure your LSP launch logic
			-- to check vim.bo.filetype or file size before attaching.
		end
	end,
})

-- }}}

-- Package {{{

-- vim.pack.add() takes a LIST of specs. Strings must be full URLs.
-- Using a helper to avoid repeating https://github.com/ everywhere.
local gh = function(x)
	return "https://github.com/" .. x
end

-- Build steps run after install/update via PackChanged autocmd
vim.api.nvim_create_autocmd("PackChanged", {
	-- Must be defined before the first vim.pack.add() so it also fires on install.
	-- Event data is { kind, spec, path, active } -- see :h PackChanged
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if kind ~= "install" and kind ~= "update" then
			return
		end
		-- Parsers for a fresh install are handled by nvim-treesitter.install() below;
		-- on update, rebuild installed parsers to match the new queries.
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd(name)
			end
			vim.cmd("TSUpdate")
		end
	end,
})

-- Colorscheme must load first (replaces priority = 1000)
vim.pack.add({ gh("rktjmp/lush.nvim") })
vim.pack.add({ gh("alancanniff/twotone") })
vim.cmd.colorscheme("twotone")

-- hexmode reads these when it loads, so they must be set before vim.pack.add
vim.g.hexmode_patterns = "*.erf,*.bin,*.exe,*.dat,*.o"
vim.g.hexmode_autodetect = 1

-- Simple plugins — no build steps, no setup needed
vim.pack.add({
	gh("fidian/hexmode"),
	gh("justinmk/vim-dirvish"),
	gh("machakann/vim-sandwich"),
	gh("tommcdo/vim-lion"),
	gh("tpope/vim-eunuch"),
	gh("tpope/vim-repeat"),
	gh("tpope/vim-fugitive"),
	gh("skywind3000/asyncrun.vim"),
	gh("skywind3000/asynctasks.vim"),
})

-- lua_ls: Neovim runtime + plugin types when editing this config (replaces lazydev).
-- Other Lua projects are left alone; give them a .luarc.json.
vim.lsp.config("lua_ls", {
	on_init = function(client)
		local root = client.workspace_folders and client.workspace_folders[1].name
		if root ~= vim.fn.stdpath("config") then
			return
		end
		-- Only the lua/ dirs of loaded plugins: whole plugin dirs pull in their
		-- test mocks (e.g. spies on vim.api), and removed plugins linger on disk.
		local library = { vim.env.VIMRUNTIME }
		for _, plugin in ipairs(vim.pack.get()) do
			if plugin.active then
				table.insert(library, plugin.path .. "/lua")
			end
		end
		client.config.settings.Lua =
			vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
				runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
				workspace = { checkThirdParty = false, library = library },
			})
	end,
	settings = { Lua = {} },
})

-- LSP (deps first)
vim.pack.add({
	gh("williamboman/mason.nvim"),
	gh("williamboman/mason-lspconfig.nvim"),
	gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
	gh("neovim/nvim-lspconfig"),
	gh("hrsh7th/cmp-nvim-lsp"),
})
do
	require("mason").setup()
	-- Non-LSP tools used by conform / nvim-lint
	require("mason-tool-installer").setup({
		ensure_installed = {
			"stylua",
			"shellcheck",
			"shfmt",
			"shellharden",
			"markdownlint",
		},
	})
	-- Applies to every server; per-server tweaks go in vim.lsp.config("<name>", {...})
	vim.lsp.config("*", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
	})
	-- mason-lspconfig v2 calls vim.lsp.enable() for every Mason-installed server
	require("mason-lspconfig").setup()
end

-- ruff/ty: run the project's uv-managed binary (<project>/.venv/bin/<tool>),
-- not a Mason one, so diagnostics and format-on-save match the version the
-- project pins. Walks up from the LSP root, so a sub-package without its own
-- venv uses its parent's; outside any uv project it falls back to PATH.
for _, tool in ipairs({ "ruff", "ty" }) do
	vim.lsp.config(tool, {
		cmd = function(dispatchers, config)
			local exe = tool
			local dir = config.root_dir or vim.fn.getcwd()
			while dir do
				if vim.fn.executable(dir .. "/.venv/bin/" .. tool) == 1 then
					exe = dir .. "/.venv/bin/" .. tool
					break
				end
				local parent = vim.fs.dirname(dir)
				dir = parent ~= dir and parent or nil
			end
			return vim.lsp.rpc.start({ exe, "server" }, dispatchers, {
				cwd = config.cmd_cwd,
				env = config.cmd_env,
				detached = config.detached,
			})
		end,
	})
	vim.lsp.enable(tool)
end

-- FZF
vim.pack.add({ gh("junegunn/fzf") })
vim.pack.add({ gh("junegunn/fzf.vim") })

-- Gutentags (conditional on ctags being available)
if vim.fn.executable("ctags") == 1 then
	-- gutentags reads these when it loads, so they must be set before vim.pack.add
	vim.g.gutentags_add_ctrlp_root_markers = 0
	vim.g.gutentags_file_list_command = { markers = { [".git"] = "git ls-files" } }
	vim.g.gutentags_trace = 0
	vim.g.gutentags_cache_dir = vim.fn.stdpath("cache") .. "/gutentags"
	vim.fn.mkdir(vim.g.gutentags_cache_dir, "p", tonumber("700", 8))
	vim.pack.add({ gh("ludovicchabant/vim-gutentags") })
end

-- Gitsigns
vim.pack.add({ gh("lewis6991/gitsigns.nvim") })
require("gitsigns").setup({
	signs = {
		add = { text = "+" },
		change = { text = "~" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
	},
})

-- Snippets: friendly-snippets (VSCode format) plus our own snippets/<filetype>.json.
-- mini.snippets default keys: expand <C-j>, next/prev tabstop <C-l>/<C-h>, stop <C-c>, choices <C-n>/<C-p>.
vim.pack.add({ gh("rafamadriz/friendly-snippets"), gh("nvim-mini/mini.snippets") })
do
	local snippets = require("mini.snippets")
	local gen = snippets.gen_loader
	local own_dir = vim.fn.stdpath("config") .. "/snippets/"
	snippets.setup({
		snippets = {
			gen.from_runtime("global.json"), -- date, time, uuid, ... in every buffer
			-- Language is the treesitter language at the cursor, which can differ
			-- from the filetype (sh buffers are "bash", markdown text is "markdown_inline").
			gen.from_lang({
				lang_patterns = {
					bash = { "shell/**/*.json" },
					markdown_inline = { "**/markdown.json" },
				},
			}),
			-- Own snippets last so they win over friendly-snippets on the same prefix.
			-- Uncached, so edits to snippets/*.json apply without a restart.
			function(context)
				local file = own_dir .. vim.bo[context.buf_id].filetype .. ".json"
				return gen.from_file(file, { cache = false })(context)
			end,
		},
	})
	-- Serve snippets to nvim-cmp through cmp-nvim-lsp; cmp does the matching.
	snippets.start_lsp_server({ match = false })
end

-- Treesitter (main branch). setup() only takes install_dir; highlighting and
-- indent are enabled per buffer by the FileType autocmd below.
-- :TSUpdate on plugin update is handled by the PackChanged autocmd above.
vim.pack.add({ { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" } })
do
	local ts = require("nvim-treesitter")
	-- Async; already-installed parsers are skipped
	ts.install({
		"bash",
		"c",
		"diff",
		"html",
		"lua",
		"luadoc",
		"markdown",
		"markdown_inline",
		"query",
		"vim",
		"vimdoc",
	})

	local available -- cached: get_available() fires a User autocmd on every call
	local function is_available(lang)
		available = available or ts.get_available()
		return vim.tbl_contains(available, lang)
	end

	local function attach(buf, lang, ft)
		if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
			return
		end
		if ft == "ruby" then
			-- keep regex highlighting alongside treesitter, and vim's own indent
			vim.bo[buf].syntax = ft
		elseif vim.treesitter.query.get(lang, "indents") then
			vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end

	vim.api.nvim_create_autocmd("FileType", {
		group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
		callback = function(ev)
			if vim.b[ev.buf].bigfile then
				return
			end
			local lang = vim.treesitter.language.get_lang(ev.match)
			if not lang then
				return
			end
			if vim.treesitter.language.add(lang) then
				attach(ev.buf, lang, ev.match)
			elseif is_available(lang) then
				-- auto_install: fetch the missing parser, then attach
				ts.install(lang):await(vim.schedule_wrap(function()
					attach(ev.buf, lang, ev.match)
				end))
			end
		end,
		desc = "Start treesitter highlighting/indent, installing missing parsers",
	})
end

-- Lualine — full config lives in after/plugin/lualine.lua
vim.pack.add({ gh("nvim-lualine/lualine.nvim") })

-- Conform (autoformat) — FormatToggle/Disable/Enable commands in after/plugin/conform.lua
vim.pack.add({ gh("stevearc/conform.nvim") })
require("conform").setup({
	notify_on_error = false,
	format_on_save = function(bufnr)
		if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
			return
		end
		local disable_filetypes = { c = true, cpp = true }
		return {
			timeout_ms = 500,
			lsp_fallback = not disable_filetypes[vim.bo[bufnr].filetype],
		}
	end,
	formatters_by_ft = {
		lua = { "stylua" },
		sh = { "shfmt", "shellharden" },
		markdown = { "markdownlint" },
		json = { "jq" },
	},
	formatters = {
		shfmt = {
			prepend_args = { "-i", "4", "-ci", "-bn" },
		},
		jq = {
			args = { "--indent", "2" },
		},
	},
})

-- nvim-cmp completion (deps first, then setup)
vim.pack.add({
	gh("hrsh7th/cmp-path"),
	gh("hrsh7th/cmp-buffer"),
})
vim.pack.add({ gh("hrsh7th/nvim-cmp") })
do
	local cmp = require("cmp")

	cmp.setup({
		snippet = {
			-- Expand LSP and mini.snippets items with mini.snippets' session
			-- (from the cmp-mini-snippets README).
			expand = function(args)
				local insert = MiniSnippets.config.expand.insert or MiniSnippets.default_insert
				insert({ body = args.body })
				cmp.resubscribe({ "TextChangedI", "TextChangedP" })
				require("cmp.config").set_onetime({ sources = {} })
			end,
		},
		completion = { autocomplete = false, completeopt = "menuone,noselect" },
		mapping = cmp.mapping.preset.insert({
			["<C-n>"] = cmp.mapping.select_next_item(),
			["<C-p>"] = cmp.mapping.select_prev_item(),
			["<C-b>"] = cmp.mapping.scroll_docs(-4),
			["<C-f>"] = cmp.mapping.scroll_docs(4),
			["<C-y>"] = cmp.mapping.confirm({ select = true }),
			["<C-Space>"] = cmp.mapping.complete({}),
		}),
		sources = {
			{ name = "nvim_lsp" }, -- includes snippets via mini.snippets' LSP server
			{
				name = "buffer",
				option = {
					get_bufnrs = function()
						return vim.api.nvim_list_bufs()
					end,
				},
			},
			{ name = "path" },
		},
	})
end

-- nvim-lint — was event = {"BufReadPre","BufNewFile"} lazy load;
-- the config body already creates its own autocmd so eager load loses nothing
vim.pack.add({ gh("mfussenegger/nvim-lint") })
do
	local lint = require("lint")
	lint.linters_by_ft = {
		markdown = { "markdownlint" },
		sh = { "shellcheck" },
	}

	local shellcheck = require("lint").linters.shellcheck
	shellcheck.args = {
		"--format=json",
		"--source-path=SCRIPTDIR",
		"-x",
		"-",
	}

	local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
	vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
		group = lint_augroup,
		callback = function()
			require("lint").try_lint()
		end,
	})
end

vim.cmd("packadd nvim.undotree")

--- }}}
