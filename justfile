export XDG_DATA_HOME := env("XDG_DATA_HOME", home_directory() / ".local/share")
export VIMRUNTIME := `nvim --clean --headless +'lua io.write(vim.env.VIMRUNTIME)' +qa`

default: check

# Everything CI runs
check: fmt-check typecheck smoke

fmt:
    stylua .

fmt-check:
    stylua --check .

# Strict LuaLS type check against $VIMRUNTIME and installed plugins
typecheck:
    lua-language-server --check . --configpath="{{justfile_directory()}}/.luarc.json" --checklevel=Information --check_format=pretty

smoke *args:
    tests/run-smoke.sh {{args}}

# Use the tracked git hooks
hooks:
    git config core.hooksPath .githooks
