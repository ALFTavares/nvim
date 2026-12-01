-- Debugging with nvim-dap.
-- C# / .NET: netcoredbg (AUR: netcoredbg) as the debug adapter.
local dap = require("dap")

dap.adapters.coreclr = {
    type = "executable",
    command = "netcoredbg",
    args = { "--interpreter=vscode" },
}

-- Nearest .csproj above the current file, or nil.
local function find_csproj()
    local buf_dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
    local found = vim.fs.find(function(name)
        return name:match("%.csproj$")
    end, { path = buf_dir, upward = true, limit = 1 })
    return found[1]
end

-- Build the current project in Debug, then return the path of its .dll.
-- Asks for the path when there's no project or the build output isn't found.
local function build_and_find_dll()
    local csproj = find_csproj()
    if not csproj then
        return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
    end

    vim.notify("dotnet build " .. vim.fs.basename(csproj))
    local result = vim.system({ "dotnet", "build", csproj, "-c", "Debug" }, { text = true }):wait()
    if result.code ~= 0 then
        vim.notify("dotnet build failed:\n" .. (result.stdout or "") .. (result.stderr or ""), vim.log.levels.ERROR)
        return dap.ABORT
    end

    local dir = vim.fs.dirname(csproj)
    local name = vim.fn.fnamemodify(csproj, ":t:r")
    -- Newest match first, in case several target frameworks were built.
    local dlls = vim.fn.glob(dir .. "/bin/Debug/net*/" .. name .. ".dll", false, true)
    table.sort(dlls, function(a, b)
        return vim.fn.getftime(a) > vim.fn.getftime(b)
    end)
    if dlls[1] then
        return dlls[1]
    end
    return vim.fn.input("Path to dll: ", dir .. "/bin/Debug/", "file")
end

dap.configurations.cs = {
    {
        type = "coreclr",
        name = "Build and launch project",
        request = "launch",
        program = build_and_find_dll,
        cwd = function()
            local csproj = find_csproj()
            return csproj and vim.fs.dirname(csproj) or vim.fn.getcwd()
        end,
        env = { ASPNETCORE_ENVIRONMENT = "Development" },
    },
    {
        type = "coreclr",
        name = "Attach to process",
        request = "attach",
        processId = require("dap.utils").pick_process,
    },
}

local map = vim.keymap.set
map("n", "<F5>", dap.continue, { desc = "Debug: start/continue" })
map("n", "<F10>", dap.step_over, { desc = "Debug: step over" })
map("n", "<F11>", dap.step_into, { desc = "Debug: step into" })
map("n", "<F12>", dap.step_out, { desc = "Debug: step out" })
map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Debug: toggle breakpoint" })
map("n", "<leader>dB", function()
    dap.set_breakpoint(vim.fn.input("Condition: "))
end, { desc = "Debug: conditional breakpoint" })
map("n", "<leader>dr", dap.repl.toggle, { desc = "Debug: toggle REPL" })
map("n", "<leader>dl", dap.run_last, { desc = "Debug: run last" })
map("n", "<leader>dt", dap.terminate, { desc = "Debug: terminate" })
map({ "n", "v" }, "<leader>dh", function()
    require("dap.ui.widgets").hover()
end, { desc = "Debug: inspect value" })
map("n", "<leader>ds", function()
    local widgets = require("dap.ui.widgets")
    widgets.centered_float(widgets.scopes)
end, { desc = "Debug: show scopes" })
