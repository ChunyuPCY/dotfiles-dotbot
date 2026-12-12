-- justfile 的 recipe 主体默认用 4 个空格缩进。
-- 覆盖 LazyVim 全局的 2 空格设置（只对 just 文件生效）。
vim.opt_local.expandtab = true
vim.opt_local.tabstop = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.softtabstop = 4
