-- Setup nvim-cmp.
local ok, lint = pcall(require, "lint")
if not ok then
	return nil
end

-- curl -X POST --user "$JENKINS_AUTH" -F "jenkinsfile=<Jenkinsfile" "$JENKINS_URL/pipeline-model-converter/validate"
-- curl -X POST --user alan.canniff@psonic.com.au:113b84d040af81a4dd8e6e05198e894549 -F jenkinsfile=<Jenkinsfile https://jenkins.psonic.com.au:8443/pipeline-model-converter/validate

-- USER = "alan.canniff@psonic.com.au"
-- TOKEN = "113b84d040af81a4dd8e6e05198e894549"
-- JENKINS_URL = "https://jenkins.psonic.com.au:8443/"
--
-- lint.linters.jenkinsfile = {
-- 	cmd = "curl",
-- 	stdin = false,
-- 	append_fname = false,
-- 	args = {
-- 		"-X",
-- 		"POST",
-- 		"--user",
-- 		USER .. ":" .. TOKEN,
-- 		"-F",
-- 		"jenkinsfile=<" .. vim.api.nvim_buf_get_name(0),
-- 		JENKINS_URL .. "pipeline-model-converter/validate",
-- 	},
-- 	stream = nil, -- ('stdout' | 'stderr' | 'both') configure the stream to which the linter outputs the linting result.
-- 	ignore_exitcode = false, -- set this to true if the linter exits with a code != 0 and that's considered normal.
-- 	env = nil, -- custom environment table to use with the external process. Note that this replaces the *entire* environment, it is not additive.
-- 	parser = your_parse_function,
-- }

--
-- return {
--   cmd = is_windows and 'cmakelint.cmd' or 'cmakelint',
--   stdin = false,
--   args = {'--quiet'},
--   ignore_exitcode = true,
--   parser = require('lint.parser').from_pattern(pattern, groups, nil, {
--     ['source'] = 'cmakelint',
--     ['severity'] = vim.diagnostic.severity.WARN,
--   }),
-- }
