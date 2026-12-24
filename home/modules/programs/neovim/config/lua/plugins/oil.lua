local hidden_names = {
	-- VCS & OS
	[".git"] = true,
	[".hg"] = true,
	[".svn"] = true,
	[".DS_Store"] = true,
	["Thumbs.db"] = true,
	-- JS / TS / Web
	["node_modules"] = true,
	["bower_components"] = true,
	[".pnpm-store"] = true,
	["dist"] = true,
	["build"] = true,
	["out"] = true,
	[".next"] = true,
	[".nuxt"] = true,
	[".output"] = true,
	[".svelte-kit"] = true,
	[".angular"] = true,
	[".astro"] = true,
	[".vite"] = true,
	[".turbo"] = true,
	[".parcel-cache"] = true,
	[".cache"] = true,
	[".nx"] = true,
	[".webpack"] = true,
	["coverage"] = true,
	[".nyc_output"] = true,
	["storybook-static"] = true,
	-- Python
	["__pycache__"] = true,
	[".venv"] = true,
	["venv"] = true,
	[".virtualenv"] = true,
	["virtualenv"] = true,
	["site-packages"] = true,
	["__pypackages__"] = true,
	[".eggs"] = true,
	[".pytest_cache"] = true,
	[".mypy_cache"] = true,
	[".ruff_cache"] = true,
	[".tox"] = true,
	[".nox"] = true,
	[".hypothesis"] = true,
	[".ipynb_checkpoints"] = true,
	["htmlcov"] = true,
	-- Rust / Java / Kotlin / Scala / JVM
	["target"] = true,
	[".gradle"] = true,
	[".bsp"] = true,
	[".bloop"] = true,
	[".metals"] = true,
	-- Go / PHP / Ruby
	["vendor"] = true,
	[".bundle"] = true,
	-- C / C++ / CMake / Zig
	["CMakeFiles"] = true,
	[".zig-cache"] = true,
	["zig-out"] = true,
	-- C# / .NET
	["obj"] = true,
	[".vs"] = true,
	["TestResults"] = true,
	-- Elixir
	["_build"] = true,
	["deps"] = true,
	[".elixir_ls"] = true,
	-- Dart / Flutter
	[".dart_tool"] = true,
	[".pub-cache"] = true,
	-- Swift / Xcode / iOS / Android
	[".build"] = true,
	[".swiftpm"] = true,
	["DerivedData"] = true,
	["Pods"] = true,
	["Carthage"] = true,
	[".cxx"] = true,
	-- Terraform / Godot
	[".terraform"] = true,
	[".godot"] = true,
	[".mono"] = true,
}

local hidden_patterns = {
	-- JS / TS / Web
	"^%.pnp%..*$",
	"%.tsbuildinfo$",
	-- Python
	"%.egg%-info$",
	"%.pyc$",
	"%.pyo$",
	"%.pyd$",
	-- JVM
	"%.class$",
	"%.jar$",
	"%.war$",
	"%.ear$",
	-- C / C++ / CMake
	"^cmake%-build%-",
	"%.o$",
	"%.obj$",
	"%.a$",
	"%.so$",
	"%.dylib$",
	"%.dll$",
	"%.exe$",
	"%.pdb$",
	-- Terraform
	"%.tfstate$",
	"%.tfstate%..*$",
	-- LaTeX
	"%.aux$",
	"%.bbl$",
	"%.blg$",
	"%.fdb_latexmk$",
	"%.fls$",
	"%.lof$",
	"%.lot$",
	"%.synctex%.gz$",
	"%.toc$",
	-- Godot
	"%.uid$", -- .uid files
	"%.import$", -- .import files
	"godot.*%.tmp$", -- godot temp files
}

return {
	"stevearc/oil.nvim",
	---@module 'oil'
	---@type oil.SetupOpts
	opts = {
		view_options = {
			show_hidden = false,
			is_hidden_file = function(name, _)
				local clean = name:gsub("/$", "")
				if hidden_names[clean] then
					return true
				end
				for _, pat in ipairs(hidden_patterns) do
					if clean:match(pat) then
						return true
					end
				end
				return false
			end,
		},
	},
	-- Optional dependencies
	dependencies = { { "nvim-mini/mini.icons", opts = {} } },
	-- dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if you prefer nvim-web-devicons
	-- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
	lazy = false,
}
