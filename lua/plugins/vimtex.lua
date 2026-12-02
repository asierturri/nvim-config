return {
    "lervag/vimtex",
    tag = "v2.16", -- Compatible with the installed Neovim 0.12.3.
    lazy = false,
    init = function()
        -- Also support editor sessions launched before MiKTeX/Perl were installed.
        if vim.fn.has("win32") == 1 then
            for _, directory in ipairs({
                vim.env.LOCALAPPDATA .. "/Programs/MiKTeX/miktex/bin/x64",
                "C:/Program Files/MiKTeX/miktex/bin/x64",
                "C:/Strawberry/perl/bin",
            }) do
                if vim.fn.isdirectory(directory) == 1 then
                    vim.env.PATH = vim.env.PATH .. ";" .. directory
                end
            end
        end

        vim.g.vimtex_compiler_method = "latexmk"
        vim.g.vimtex_compiler_latexmk = {
            continuous = 1,
            options = {
                "-verbose",
                "-file-line-error",
                "-synctex=1",
                "-interaction=nonstopmode",
            },
        }
        -- Open the PDF explicitly with :VimtexView; compiling stays in the background.
        vim.g.vimtex_view_automatic = 0
        vim.g.vimtex_view_method = "general"
        if vim.fn.has("win32") == 1 then
            vim.g.vimtex_view_general_viewer = "cmd"
            vim.g.vimtex_view_general_options = '/c start "" "@pdf"'
        end

        local group = vim.api.nvim_create_augroup("latex_auto_compile", { clear = true })
        vim.api.nvim_create_autocmd("User", {
            group = group,
            pattern = "VimtexEventInitPost",
            callback = function()
                if vim.fn.executable("latexmk") == 0 then
                    vim.notify("LaTeX: latexmk no está disponible en PATH", vim.log.levels.WARN)
                    return
                end
                -- Do not toggle off a compiler already started by another project buffer.
                vim.cmd([[
                    if !b:vimtex.compiler.is_running()
                        VimtexCompile
                    endif
                ]])
            end,
        })
    end,
}
