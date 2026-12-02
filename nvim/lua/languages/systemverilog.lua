vim.lsp.enable('slang_server')

local running = false

-- Run against an explicit project file list, never an isolated buffer.
vim.api.nvim_create_user_command('SVLint', function(args)
    if running then
        vim.notify('SVLint is already running', vim.log.levels.WARN)
        return
    end

    local filelist
    if args.args ~= '' then
        filelist = vim.fn.fnamemodify(vim.fn.expand(args.args), ':p')
    else
        filelist = vim.fs.find('verilator.f', {
            path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)),
            upward = true,
            type = 'file',
        })[1]
    end
    if not filelist or vim.fn.filereadable(filelist) ~= 1 then
        vim.notify('Create a project verilator.f or use :SVLint path/to/filelist.f', vim.log.levels.ERROR)
        return
    end
    if vim.fn.executable('verilator') ~= 1 then
        vim.notify('verilator is not on PATH; activate the Nix configuration', vim.log.levels.ERROR)
        return
    end

    local root = vim.fs.dirname(filelist)
    running = true
    vim.notify('Linting ' .. filelist)
    vim.system({ 'verilator', '--lint-only', '--sv', '-Wall', '-f', filelist }, {
        cwd = root,
        text = true,
    }, vim.schedule_wrap(function(result)
        running = false
        local items = {}
        for line in ((result.stdout or '') .. '\n' .. (result.stderr or '')):gmatch('[^\r\n]+') do
            local severity, file, lnum, col, message = line:match('^%%([%w%-]+): (.-):(%d+):(%d+):%s*(.*)')
            if not severity then
                severity, file, lnum, message = line:match('^%%([%w%-]+): (.-):(%d+):%s*(.*)')
            end
            if severity then
                local path = vim.startswith(file, '/') and file or vim.fs.joinpath(root, file)
                items[#items + 1] = {
                    filename = path,
                    lnum = tonumber(lnum),
                    col = tonumber(col) or 1,
                    type = vim.startswith(severity, 'Error') and 'E' or 'W',
                    text = severity .. ': ' .. message,
                }
            elseif line:match('^%%') then
                items[#items + 1] = { text = line, valid = 0 }
            end
        end
        -- Keep unexpected failures (including invocation errors) visible.
        if result.code ~= 0 and #items == 0 then
            items[1] = {
                text = vim.trim((result.stderr or '') .. '\n' .. (result.stdout or '')),
                valid = 0,
            }
        end
        vim.fn.setqflist({}, ' ', { title = 'SVLint: ' .. filelist, items = items })
        if #items > 0 then
            vim.cmd.copen()
        else
            vim.notify('SVLint passed')
        end
    end))
end, { nargs = '?', complete = 'file', desc = 'Lint a Verilator project file list into quickfix' })

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('SystemVerilogKeys', { clear = true }),
    pattern = { 'verilog', 'systemverilog' },
    callback = function(args)
        vim.keymap.set('n', '<leader>lv', '<cmd>SVLint<cr>', {
            buffer = args.buf,
            desc = 'Lint Verilator project',
        })
    end,
})
