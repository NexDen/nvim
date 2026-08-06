return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "williamboman/mason.nvim", opts = {} },
      "williamboman/mason-lspconfig.nvim",
    },
  },

  {
    "seblj/roslyn.nvim",
    ft = "cs",
    config = function()
      vim.lsp.config("roslyn", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
        settings = {
          ["csharp|background_analysis"] = {
            dotnet_analyzer_diagnostics_scope = "fullSolution",
            dotnet_compiler_diagnostics_scope = "fullSolution",
          },
          dotnet = {
            projects = {
              enableFileBasedPrograms = false,
              enableFileBasedProgramsWhenAmbiguous = false,
            },
          },
        },
      })
      require("roslyn").setup({})
    end,
  },
  { "mfussenegger/nvim-dap" },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio",
      { "williamboman/mason.nvim", opts = {} },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup({
        layouts = {
          {
            elements = { "repl", "console", "breakpoints" },
            size = 10,
            position = "bottom",
          },
          -- ignore these windows since i dont want them
          {
            elements = { "scopes", "stacks", "watches" },
            size = 40,
            position = "left",
          },
        },
      })


      -- kill all dap-repl-N buffers since they can get desynced whenever nvim is
      -- force closed.
      dap.listeners.after.event_initialized["dapui_config"] = function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_get_name(buf):match("%[dap%-repl%-%d+%]$") then
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
        end
        dapui.open({ layout = 1 })
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

      dap.adapters.coreclr = {
        type = "executable",
        command = require("mason-registry").get_package("netcoredbg"):get_install_path() .. "/netcoredbg",
        args = { "--interpreter=vscode" },
      }

      local selected_dll
      local selected_env = "Development"

      local function project_dir(dll)
        return dll and dll:match("^(.*)/bin/")
      end

      -- read parameters from launchSettings.json
      local function launch_profiles(dll)
        local dir = project_dir(dll)
        if not dir then
          return {}
        end
        local f = io.open(dir .. "/Properties/launchSettings.json", "r")
        if not f then
          return {}
        end
        local content = f:read("*a")
        f:close()
        content = content:gsub("^\239\187\191", "") -- strip BOM
        local ok, decoded = pcall(vim.json.decode, content)
        if not ok or not decoded or not decoded.profiles then
          return {}
        end
        return decoded.profiles
      end

      dap.configurations.cs = {
        {
          type = "coreclr",
          name = "Launch",
          request = "launch",
          program = function()
            return selected_dll
          end,
          -- nvim takes the project folder as the current directory, not the project's
          -- starting directory. reinitialize the cwd to the project's bin/ folder
          cwd = function()
            return project_dir(selected_dll) or vim.fn.getcwd()
          end,
          env = function()
            local profile = launch_profiles(selected_dll)[selected_env] or {}
            local env = vim.deepcopy(profile.environmentVariables or {})
            env.ASPNETCORE_ENVIRONMENT = env.ASPNETCORE_ENVIRONMENT or selected_env
            env.DOTNET_ENVIRONMENT = env.DOTNET_ENVIRONMENT or selected_env
            if profile.applicationUrl then
              env.ASPNETCORE_URLS = profile.applicationUrl
            end
            return env
          end,
        },
      }

      local function select_dll(cb)
        local cwd = vim.fn.getcwd()
        local dlls = vim.fn.systemlist(string.format(
          "find %s -type f -name '*.dll' -path '*/bin/*' -not -path '*/obj/*' 2>/dev/null",
          vim.fn.shellescape(cwd)
        ))
        table.sort(dlls, function(a, b)
          return vim.fn.getftime(a) > vim.fn.getftime(b)
        end)

        if #dlls == 0 then
          local path = vim.fn.input("Path to dll: ", cwd .. "/bin/Debug/", "file")
          if path ~= "" then
            cb(path)
          end
          return
        end

        -- last used dll floats to the top
        if selected_dll and vim.tbl_contains(dlls, selected_dll) then
          for i, dll in ipairs(dlls) do
            if dll == selected_dll then
              table.remove(dlls, i)
              break
            end
          end
          table.insert(dlls, 1, selected_dll)
        end

        vim.ui.select(dlls, {
          prompt = "Select dll to debug:",
          format_item = function(item)
            local label = item:sub(#cwd + 2)
            if item == selected_dll then
              label = label .. " \226\152\133"
            end
            return label
          end,
        }, function(choice)
          if choice then
            cb(choice)
          end
        end)
      end
        
      -- show build output if there are any errors
      local function show_build_output(text)
        vim.cmd("botright split")
        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_win_set_buf(0, buf)
        vim.bo[buf].buftype = "nofile"
        vim.bo[buf].bufhidden = "wipe"
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, "\n"))
        vim.bo[buf].modifiable = false
        vim.cmd("normal! G")
      end
        
      -- rebuild selected project before every launch
      local function build_project(dll, cb)
        local dir = project_dir(dll)
        local csproj = dir and vim.fn.glob(dir .. "/*.csproj", false, true)[1]
        if not csproj then
          cb(true)
          return
        end
        vim.cmd(":wa") -- save all files before build start
        vim.notify("Building " .. vim.fn.fnamemodify(csproj, ":t:r") .. "...", vim.log.levels.INFO)
        vim.system({ "dotnet", "build", csproj }, { text = true }, function(result)
          vim.schedule(function()
            if result.code ~= 0 then
              vim.notify("Build failed", vim.log.levels.ERROR)
              show_build_output((result.stdout or "") .. (result.stderr or ""))
              cb(false)
            else
              cb(true)
            end
          end)
        end)
      end

      local function select_env(cb)
        local names = {}
        for name, profile in pairs(launch_profiles(selected_dll)) do
          if profile.commandName == "Project" then
            table.insert(names, name)
          end
        end
        if #names == 0 then
          names = { "Development", "Production" }
        end
        table.sort(names)

        -- last used environment floats to the top
        local envs = {}
        if vim.tbl_contains(names, selected_env) then
          table.insert(envs, selected_env)
        end
        for _, name in ipairs(names) do
          if name ~= selected_env then
            table.insert(envs, name)
          end
        end

        vim.ui.select(envs, {
          prompt = "Select environment:",
        }, function(choice)
          cb(choice or selected_env)
        end)
      end


      -- kill stale debuggers
      local function free_stale_port(dll, url)
        local port = url and url:match(":(%d+)$")
        if not port then
          return
        end
        local dll_name = vim.fn.fnamemodify(dll, ":t")
        for _, pid in ipairs(vim.fn.systemlist(string.format("lsof -ti tcp:%s -sTCP:LISTEN", port))) do
          if pid ~= "" then
            local cmdline = vim.fn.system("tr '\\0' ' ' < /proc/" .. pid .. "/cmdline 2>/dev/null")
            if cmdline:find(dll_name, 1, true) then
              vim.notify(
                string.format("Killing stale process on port %s (pid %s)", port, pid),
                vim.log.levels.WARN
              )
              vim.fn.system("kill -9 " .. pid)
            end
          end
        end
      end

      vim.keymap.set("n", "<F9>", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
      vim.keymap.set("n", "<leader>dv", function()
        dapui.toggle({ layout = 2 })
      end, { desc = "Debug: Toggle Scopes/Stacks/Watches" })
      vim.keymap.set("n", "<F5>", function()
        if dap.session() then
          dap.continue()
          return
        end
        select_dll(function(dll)
          selected_dll = dll
          build_project(dll, function(ok)
            if not ok then
              return
            end
            select_env(function(env)
              selected_env = env
              free_stale_port(dll, (launch_profiles(dll)[env] or {}).applicationUrl)
              dap.continue()
            end)
          end)
        end)
      end, { desc = "Debug: Start/Continue" })
      vim.keymap.set("n", "<S-F5>", dap.terminate, { desc = "Debug: Stop" })
      vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: Step Over" })
      vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: Step Into" })
      vim.keymap.set("n", "<S-F11>", dap.step_out, { desc = "Debug: Step Out" })
    end,
  },

  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        cs = { "csharpier" },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "c_sharp" } },
  },
}
