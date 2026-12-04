local function augroup(name)
    return vim.api.nvim_create_augroup('user_' .. name, { clear = true })
end

-- Highlight on yank
vim.api.nvim_create_autocmd('TextYankPost', {
    group = augroup('highlight_yank'),
    callback = function()
        (vim.hl or vim.highlight).on_yank()
    end,
})

-- Resize splits if window got resized
vim.api.nvim_create_autocmd({ 'VimResized' }, {
    group = augroup('resize_splits'),
    callback = function()
        local current_tab = vim.fn.tabpagenr()
        vim.cmd('tabdo wincmd =')
        vim.cmd('tabnext ' .. current_tab)
    end,
})

-- Wrap in text filetypes
vim.api.nvim_create_autocmd('FileType', {
    group = augroup('wrap'),
    pattern = {
        'text',
        'plaintex',
        'gitcommit',
        'markdown',
    },
    callback = function()
        vim.opt_local.wrap = true
    end,
})

-- Auto create directory when saving a file
vim.api.nvim_create_autocmd({ 'BufWritePre' }, {
    group = augroup('auto_create_dir'),
    callback = function(event)
        if event.match:match('^%w%w+:[/][/]') then
            return
        end

        local file = vim.uv.fs_realpath(event.match) or event.match
        vim.fn.mkdir(vim.fn.fnamemodify(file, ':p:h'), 'p')
    end,
})

-- Keep .nvim.lua trusted after edits, then restart
vim.api.nvim_create_autocmd({ 'BufWritePost' }, {
    group = augroup('trust_project_config'),
    pattern = '.nvim.lua',
    callback = function(args)
        vim.secure.trust({ action = 'allow', path = args.file })
        vim.cmd.restart()
    end,
})

-- Set filetype for .env files
vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
    group = augroup('env_filetype'),
    pattern = {
        '*.env',
        '.env.*',
    },
    callback = function()
        vim.opt_local.filetype = 'sh'
    end,
})
