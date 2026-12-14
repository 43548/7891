-- 基础服务定义
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local function GetCamera()
    return Workspace.CurrentCamera
end

-- 安全加载 UI 库
local UI_Library_URL = "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
local Library
do
    local ok, src = pcall(function()
        return game:HttpGet(UI_Library_URL)
    end)
    if not ok or type(src) ~= "string" or src == "" then
        warn("[JX] WindUI 下载失败，请检查网络或链接")
        return
    end
    local ok2, res = pcall(function()
        return loadstring(src)()
    end)
    if not ok2 or not res then
        warn("[JX] WindUI 加载失败: " .. tostring(res))
        return
    end
    Library = res
end
-- ============================================================
-- 下载并转换背景图
-- ============================================================
local BG_URL = "https://raw.githubusercontent.com/ylt410/Liquid-glass-script/refs/heads/main/E7B068E4-0859-420F-A6B1-AF519C804C39.png"

local function ResolveBg(url)
    if not url or url == "" then return nil end
    if string.find(url, "rbxassetid://") or string.find(url, "rbxasset://") then
        return url
    end
    if string.find(url, "http") then
        local ok, body = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(body) == "string" and #body > 0 then
            local name = "jx_bg.png"
            local wrote = pcall(function()
                writefile(name, body)
            end)
            if wrote then
                local ok2, asset = pcall(function()
                    return getcustomasset(name)
                end)
                if ok2 and asset then
                    return asset
                end
            end
        end
    end
    return nil
end

local BG_ASSET = ResolveBg(BG_URL)

-- ============================================================
-- 创建窗口（带背景图）
-- ============================================================
local Window = Library:CreateWindow({
    ["Folder"] = "MyTestHub",
    ["Title"] = "JX脚本",
    ["Author"] = "作者：无解",
    ["Icon"] = "rbxassetid://7734068321",
    HideSearchBar = false,

    -- 背景图
    ["Background"] = BG_ASSET,
    BackgroundImageTransparency = 0.25, -- 0=不透明，1=全透明
})

-- 安全取滑块数值
local function ToNumber(Value, Default)
    if type(Value) == "number" then
        return Value
    elseif type(Value) == "table" then
        local v = Value.Value or Value[1]
        if type(v) == "number" then
            return v
        end
    end
    return Default
end

local function GetHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

-------------------------------------------------------------------------
-- Tab: 公告 (Announcements)
-------------------------------------------------------------------------
local Tab_Announcements = Window:Tab({
    ["Locked"] = false,
    ["Title"] = "公告",
    ["Icon"] = "rbxassetid://7734068321",
})

Tab_Announcements:Section({
    TextSize = 17,
    ["Title"] = "QQ群772490407",
    TextXAlignment = "Left",
})

-------------------------------------------------------------------------
-- Tab: 通用 (General)
-------------------------------------------------------------------------
local Tab_General = Window:Tab({
    ["Locked"] = false,
    ["Title"] = "通用",
    ["Icon"] = "rbxassetid://7734068321",
})

Tab_General:Slider({
    ["Title"] = "速度设置",
    ["Step"] = 1,
    ["Value"] = { Min = 16, Default = 16, Max = 1000 },
    ["Callback"] = function(Value)
        local speed = ToNumber(Value, 16)
        local hum = GetHumanoid()
        if hum then
            hum.WalkSpeed = speed
        end
    end
})

Tab_General:Slider({
    ["Title"] = "跳跃设置",
    ["Step"] = 1,
    ["Value"] = { Min = 50, Default = 50, Max = 200 },
    ["Callback"] = function(Value)
        local jump = ToNumber(Value, 50)
        local hum = GetHumanoid()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = jump
        end
    end
})

Tab_General:Slider({
    ["Title"] = "头部大小",
    ["Step"] = 0.1,
    ["Value"] = { Min = 0.5, Default = 1, Max = 100 },
    ["Callback"] = function(Value)
        local size = ToNumber(Value, 1)
        local char = LocalPlayer.Character
        local head = char and char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            head.Size = Vector3.new(size, size, size)
            pcall(function()
                head.BodyPartSize = Vector3.new(size, size, size)
            end)
        end
    end
})

Tab_General:Slider({
    ["Title"] = "重力设置",
    ["Step"] = 1,
    ["Value"] = { Min = 0, Default = 196.2, Max = 196.2 },
    ["Callback"] = function(Value)
        local grav = ToNumber(Value, 196.2)
        Workspace.Gravity = grav
    end
})

Tab_General:Slider({
    ["Title"] = "超广角设置",
    ["Step"] = 1,
    ["Value"] = { Min = 20, Default = 70, Max = 120 },
    ["Callback"] = function(Value)
        local fov = ToNumber(Value, 70)
        local cam = GetCamera()
        if cam then
            cam.FieldOfView = fov
        end
    end
})

Tab_General:Toggle({
    ["Title"] = "穿墙",
    ["Desc"] = "穿墙",
    ["Callback"] = function(Value)
        if Value then
            if _G.__noclipConn then _G.__noclipConn:Disconnect() end
            _G.__noclipConn = RunService.Stepped:Connect(function()
                local char = LocalPlayer.Character
                if not char then return end
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end)
        else
            if _G.__noclipConn then
                _G.__noclipConn:Disconnect()
                _G.__noclipConn = nil
            end
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end
})

Tab_General:Toggle({
    ["Title"] = "无限跳",
    ["Desc"] = "无限跳",
    ["Callback"] = function(Value)
        if Value then
            if _G.__infJumpConn then _G.__infJumpConn:Disconnect() end
            _G.__infJumpConn = UserInputService.JumpRequest:Connect(function()
                local hum = GetHumanoid()
                if hum and hum:GetState() ~= Enum.HumanoidStateType.Jumping then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end)
        else
            if _G.__infJumpConn then
                _G.__infJumpConn:Disconnect()
                _G.__infJumpConn = nil
            end
        end
    end
})

Tab_General:Toggle({
    ["Title"] = "透视",
    ["Desc"] = "方框+名称+距离+高亮",
    ["Callback"] = function(Value)
        local espColor = Color3.fromRGB(0, 255, 0)

        local function ClearESP()
            if _G.__espConn then
                _G.__espConn:Disconnect()
                _G.__espConn = nil
            end
            for _, d in pairs(_G.__espDrawings or {}) do
                if d.Box then d.Box:Remove() end
                if d.Name then d.Name:Remove() end
                if d.Distance then d.Distance:Remove() end
                if d.Highlight then d.Highlight:Destroy() end
            end
            _G.__espDrawings = {}
        end

        if Value then
            ClearESP()

            _G.__espConn = RunService.RenderStepped:Connect(function()
                local cam = GetCamera()
                if not cam then return end

                local allPlayers = Players:GetPlayers()

                -- 清理离开的玩家
                for player, drawings in pairs(_G.__espDrawings) do
                    if not player.Parent or not table.find(allPlayers, player) then
                        if drawings.Box then drawings.Box:Remove() end
                        if drawings.Name then drawings.Name:Remove() end
                        if drawings.Distance then drawings.Distance:Remove() end
                        if drawings.Highlight then drawings.Highlight:Destroy() end
                        _G.__espDrawings[player] = nil
                    end
                end

                for _, player in ipairs(allPlayers) do
                    if player ~= LocalPlayer then
                        local char = player.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        local head = char and char:FindFirstChild("Head")
                        local hum = char and char:FindFirstChildOfClass("Humanoid")

                        if char and hrp and head and hum and hum.Health > 0 then
                            if not _G.__espDrawings[player] then
                                local box = Drawing.new("Square")
                                box.Thickness = 1.5
                                box.Color = espColor
                                box.Filled = false
                                box.Transparency = 1

                                local nameText = Drawing.new("Text")
                                nameText.Size = 16
                                nameText.Center = true
                                nameText.Outline = true
                                nameText.Color = espColor
                                nameText.Font = 2

                                local distText = Drawing.new("Text")
                                distText.Size = 14
                                distText.Center = true
                                distText.Outline = true
                                distText.Color = espColor
                                distText.Font = 2

                                local hl = Instance.new("Highlight")
                                hl.Name = "__ESP"
                                hl.FillColor = espColor
                                hl.OutlineColor = espColor
                                hl.FillTransparency = 0.6
                                hl.OutlineTransparency = 0
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                hl.Adornee = char
                                hl.Parent = char

                                _G.__espDrawings[player] = {
                                    Box = box,
                                    Name = nameText,
                                    Distance = distText,
                                    Highlight = hl
                                }
                            end

                            local d = _G.__espDrawings[player]

                            if d.Highlight.Adornee ~= char then
                                d.Highlight.Adornee = char
                                d.Highlight.Parent = char
                            end

                            local headPos = head.Position + Vector3.new(0, 0.5, 0)
                            local rootPos = hrp.Position - Vector3.new(0, 3, 0)

                            local headScreen, headVisible = cam:WorldToViewportPoint(headPos)
                            local rootScreen, rootVisible = cam:WorldToViewportPoint(rootPos)

                            if headVisible and rootVisible and headScreen.Z > 0 then
                                local height = math.abs(rootScreen.Y - headScreen.Y)
                                local width = height / 2

                                d.Box.Size = Vector2.new(width, height)
                                d.Box.Position = Vector2.new(headScreen.X - width / 2, headScreen.Y)
                                d.Box.Visible = true

                                d.Name.Text = player.Name
                                d.Name.Position = Vector2.new(headScreen.X, headScreen.Y - 20)
                                d.Name.Visible = true

                                local distanceNum = 0
                                local lpRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                if lpRoot then
                                    distanceNum = math.floor((lpRoot.Position - hrp.Position).Magnitude)
                                end
                                d.Distance.Text = "[" .. distanceNum .. "m]"
                                d.Distance.Position = Vector2.new(headScreen.X, headScreen.Y - 3)
                                d.Distance.Visible = true
                            else
                                d.Box.Visible = false
                                d.Name.Visible = false
                                d.Distance.Visible = false
                            end
                        else
                            local d = _G.__espDrawings[player]
                            if d then
                                d.Box.Visible = false
                                d.Name.Visible = false
                                d.Distance.Visible = false
                                if d.Highlight then d.Highlight.Adornee = nil end
                            end
                        end
                    end
                end
            end)
        else
            ClearESP()
        end
    end
})

-- ==========================================
-- 给主窗口加蓝色细边框（贴脚本最底部）
-- ==========================================
task.defer(function()
    task.wait(0.5)

    local function addStroke(frame)
        if not frame or not frame:IsA("GuiObject") then return false end
        local stroke = frame:FindFirstChild("JX_BlueBorder")
        if not stroke then
            stroke = Instance.new("UIStroke")
            stroke.Name = "JX_BlueBorder"
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            stroke.Parent = frame
        end
        stroke.Color = Color3.fromRGB(0, 170, 255)
        stroke.Thickness = 1.5
        stroke.Transparency = 0
        return true
    end

    local done = false

    -- 优先拿 WindUI 的主容器
    pcall(function()
        if Window and Window.UIElements then
            local main = Window.UIElements.Main or Window.UIElements.MainContainer
            if main then
                done = addStroke(main)
            end
        end
    end)

    -- 兜底遍历 MyTestHub
    if not done then
        local root = (gethui and gethui()) or game:GetService("CoreGui")
        local folder = root:FindFirstChild("MyTestHub") or root
        for _, v in ipairs(folder:GetDescendants()) do
            if v:IsA("Frame") and (v.Name == "Main" or v.Name == "MainFrame" or v.Name == "Window") then
                if addStroke(v) then break end
            end
        end
    end
end)
