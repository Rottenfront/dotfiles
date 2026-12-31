local gh = function(x) return 'https://github.com/' .. x end
local autocmd = vim.api.nvim_create_autocmd

local lspconfig = function(name, config)
    vim.lsp.config(name, config)
    vim.lsp.enable(name)
end

-----------------------------------------------------------
--- PLUGINS
-----------------------------------------------------------

vim.pack.add({
    gh('neovim/nvim-lspconfig'),

    gh('saghen/blink.lib'),
    gh('saghen/blink.cmp'),


    gh('nvim-treesitter/nvim-treesitter'),
    gh('nvim-treesitter/nvim-treesitter-textobjects'),

    {
        src = gh('mfussenegger/nvim-lint'),
        name = 'lint',
    },

    gh('stevearc/conform.nvim'),
})

-----------------------------------------------------------
--- LSP CONFIG
-----------------------------------------------------------

vim.diagnostic.config({
    virtual_text = {
        prefix = "●",
    },
    signs = true,
    underline = true,
    update_in_insert = false,
})

local signs = { Error = "E", Warn = "W", Hint = "H", Info = "I" }
for type, icon in pairs(signs) do
    local hl = "DiagnosticSign" .. type
    vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
end
autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        if client.name == "qmlls" then
            local ns = vim.lsp.diagnostic.get_namespace(client.id)

            vim.diagnostic.config({
                virtual_text = false,
                signs = false,
                underline = false,
            }, ns)
        end
    end,
})


-----------------------------------------------------------
--- LSP SERVERS
-----------------------------------------------------------


require('languages.cc')
require('languages.haskell')
require('languages.python')
require('languages.rust')
require('languages.tex')
require('languages.systemverilog')

lspconfig('jsonls', {
    cmd = { 'vscode-json-language-server', '--stdio' }
})

vim.filetype.add({
    extension = { re = 'reason', rei = 'reason' },
})

lspconfig('ocamllsp', {
    -- Neovim detects .ml, .mli, .mll and .mly as ocaml. The server config
    -- derives their distinct LSP language IDs from the filename.
    filetypes = { 'ocaml', 'reason', 'dune' },
})

lspconfig('lua_ls', {
    cmd = { "lua-language-server" }
})

lspconfig('nib', {
    cmd = { 'nib', 'lsp' },
    filetypes = { 'nix' },
    root_markers = { '.nib.toml', '.nib', 'flake.nix', '.git' },
})

-----------------------------------------------------------
--- BLINK
-----------------------------------------------------------

local cmp = require('blink.cmp')
cmp.build():pwait()
cmp.setup({
    keymap = {
        preset = "enter",
    },
    appearance = {
        use_nvim_cmp_as_default = false,
    },
    fuzzy = {
        implementation = 'rust',
        sorts = {
            'exact',
            'score',
            'sort_text'
        }
    },
    sources = {
        default = {
            "lsp",
            "path",
            "snippets",
            "buffer",
        },
        providers = {
            lsp = {
                name = "LSP",
                enabled = true,
            },
            path = {
                opts = {
                    get_cwd = function(_)
                        return vim.fn.getcwd()
                    end,
                },
            },
        },
    },
    completion = {
        menu = {
            enabled = true,
            max_height = 10,
            border = "rounded",
        },
        documentation = {
            auto_show = true,
            window = {
                border = "rounded",
            },
        },
    },
    cmdline = {
        enabled = true,
        completion = {
            list = { selection = { preselect = false } },
        },
        keymap = {
            preset = "default",
        },
    },
    term = {
        enabled = true,
    }
})


local treesitter = require('nvim-treesitter')
treesitter.setup({})
vim.treesitter.language.register('systemverilog', { 'verilog', 'systemverilog' })

local function start_treesitter(buf)
    if not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].buftype ~= '' then
        return
    end
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if lang and pcall(vim.treesitter.start, buf, lang) then
        if vim.treesitter.query.get(lang, 'indents') then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end
end

autocmd('FileType', {
    group = vim.api.nvim_create_augroup('TreesitterStart', { clear = true }),
    callback = function(args) start_treesitter(args.buf) end,
})

treesitter.install({
    "bash",
    "c",
    "cmake",
    "cpp",
    "haskell",
    "json",
    "latex",
    "lua",
    "ocaml",
    "python",
    "qmljs",
    "rust",
    "systemverilog",
    "toml",
    "typst",
    "vim",
    "yaml",
}):await(vim.schedule_wrap(function(err)
    if err then
        vim.notify(tostring(err), vim.log.levels.WARN)
        return
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        start_treesitter(buf)
    end
end))

require("nvim-treesitter-textobjects").setup({})

-----------------------------------------------------------
--- LINTING
-----------------------------------------------------------

local lint = require("lint")

lint.linters_by_ft = {
    rust = { "clippy" },
}

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
    callback = function()
        lint.try_lint()
    end,
})

require('conform').setup({
    formatters_by_ft = {
        haskell = { "fourmolu", lsp_format = "fallback" },
        nix = { "nixfmt" },
        tex = { "tex-fmt" },
        verilog = { "verible" },
        systemverilog = { "verible" },
    },
    formatters = {
        nixfmt = {
            prepend_flags = { "--width", "100" },
        },
        verible = {
            prepend_args = { "--column_limit=100", "--indentation_spaces=4" },
        },
    },
    format_on_save = function(buf)
        -- These options will be passed to conform.format()
        local ft = vim.bo[buf].filetype
        return {
            timeout_ms = (ft == 'verilog' or ft == 'systemverilog') and 2000 or 500,
            lsp_format = "fallback",
        }
    end,
})
