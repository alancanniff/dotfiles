-- Setup nvim-cmp.
local ok, lint = pcall(require, "lint")
if not ok then
	return nil
end
