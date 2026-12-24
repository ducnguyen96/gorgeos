local exclude = {
	-- VCS & OS
	"**/.git",
	"**/.hg",
	"**/.svn",
	"**/.DS_Store",
	"**/Thumbs.db",
	-- JS / TS / Web
	"**/node_modules",
	"**/bower_components",
	"**/.pnpm-store",
	"**/.pnp.*",
	"**/dist",
	"**/build",
	"**/out",
	"**/.next",
	"**/.nuxt",
	"**/.output",
	"**/.svelte-kit",
	"**/.angular",
	"**/.astro",
	"**/.vite",
	"**/.turbo",
	"**/.parcel-cache",
	"**/.cache",
	"**/.nx",
	"**/.webpack",
	"**/coverage",
	"**/.nyc_output",
	"**/storybook-static",
	"*.tsbuildinfo",
	-- Python
	"**/__pycache__",
	"**/.venv",
	"**/venv",
	"**/.virtualenv",
	"**/virtualenv",
	"**/site-packages",
	"**/__pypackages__",
	"**/.eggs",
	"*.egg-info",
	"**/.pytest_cache",
	"**/.mypy_cache",
	"**/.ruff_cache",
	"**/.tox",
	"**/.nox",
	"**/.hypothesis",
	"**/.ipynb_checkpoints",
	"**/htmlcov",
	"*.pyc",
	"*.pyo",
	"*.pyd",
	-- Rust / Java / Kotlin / Scala / JVM
	"**/target",
	"**/.gradle",
	"**/.bsp",
	"**/.bloop",
	"**/.metals",
	"*.class",
	"*.jar",
	"*.war",
	"*.ear",
	-- Go / PHP / Ruby
	"**/vendor",
	"**/.bundle",
	-- C / C++ / CMake / Zig
	"**/cmake-build-*",
	"**/CMakeFiles",
	"**/.zig-cache",
	"**/zig-out",
	"*.o",
	"*.obj",
	"*.a",
	"*.so",
	"*.dylib",
	"*.dll",
	"*.exe",
	"*.pdb",
	-- C# / .NET
	"**/obj",
	"**/.vs",
	"**/TestResults",
	-- Elixir
	"**/_build",
	"**/deps",
	"**/.elixir_ls",
	-- Dart / Flutter
	"**/.dart_tool",
	"**/.pub-cache",
	-- Swift / Xcode / iOS / Android
	"**/.build",
	"**/.swiftpm",
	"**/DerivedData",
	"**/Pods",
	"**/Carthage",
	"**/.cxx",
	-- Terraform / LaTeX / Godot
	"**/.terraform",
	"*.tfstate",
	"*.tfstate.*",
	"*.aux",
	"*.bbl",
	"*.blg",
	"*.fdb_latexmk",
	"*.fls",
	"*.lof",
	"*.lot",
	"*.synctex.gz",
	"*.toc",
	"**/.godot",
	"**/.mono",
	"*.uid",
	"*.import",
}

local external_exts = {
	-- Video
	mp4 = true,
	mkv = true,
	mov = true,
	webm = true,
	avi = true,
	-- Audio
	mp3 = true,
	wav = true,
	flac = true,
	m4a = true,
	ogg = true,
	-- Document & Image
	pdf = true,
	png = true,
	jpg = true,
	jpeg = true,
	gif = true,
	webp = true,
}

local function open_external(picker, item)
	item = item or picker:current()
	local path = item and Snacks.picker.util.path(item)
	if not path then
		return
	end
	picker:close()
	vim.ui.open(path)
end

local function confirm_or_open_external(picker, item, action)
	item = item or picker:current()
	local path = item and not item.dir and Snacks.picker.util.path(item)
	local ext = path and path:match("%.([^%.]+)$")
	if ext and external_exts[ext:lower()] then
		open_external(picker, item)
		return
	end
	return Snacks.picker.actions.jump(picker, item, action)
end

local function picker_source_opts(extra)
	return vim.tbl_deep_extend("force", {
		hidden = true,
		ignored = true,
		exclude = vim.deepcopy(exclude),
	}, extra or {})
end

return {
	"folke/snacks.nvim",
	---@type snacks.Config
	opts = {
		image = {
			enabled = true,
		},
		picker = {
			actions = {
				system_open = open_external,
			},
			win = {
				input = {
					keys = {
						["<c-o>"] = { "system_open", mode = { "i", "n" } },
					},
				},
				list = {
					keys = {
						["<c-o>"] = "system_open",
					},
				},
			},
			sources = {
				explorer = picker_source_opts(),
				files = picker_source_opts({
					confirm = confirm_or_open_external,
				}),
				grep = picker_source_opts(),
				grep_word = picker_source_opts(),
			},
		},
	},
}
