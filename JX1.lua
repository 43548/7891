-- 基础服务定义
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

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
-- 背景图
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
warn("[JX] BG_ASSET =", tostring(BG_ASSET))

-- ============================================================
-- 创建窗口
-- ============================================================
local Window = Library:CreateWindow({
    ["Folder"] = "MyTestHub",
    ["Title"] = "JX脚本",
    ["Author"] = "作者：无解",
    ["Icon"] = "rbxassetid://7734068321",
    HideSearchBar = false,
    BackgroundImageTransparency = 0.25,
})

local function FindMainContainer()
    local container = nil
    if Window and Window.UIElements then
        container = Window.UIElements.Main or Window.UIElements.MainContainer
    end
    if not container then
        local root = game:GetService("CoreGui")
        local folder = root:FindFirstChild("MyTestHub") or root
        for _, v in ipairs(folder:GetDescendants()) do
            if v:IsA("Frame") and (v.Name == "Main" or v.Name == "MainFrame" or v.Name == "Window") then
                container = v
                break
            end
        end
    end
    return container
end

-- 底图
task.spawn(function()
    task.wait(0.3)
    if not BG_ASSET then return end
    local container = FindMainContainer()
    if not container then return end

    local bg = Instance.new("ImageLabel")
    bg.Name = "JX_Background"
    bg.Image = BG_ASSET
    bg.BackgroundTransparency = 1
    bg.Size = UDim2.fromScale(1, 1)
    bg.Position = UDim2.fromScale(0, 0)
    bg.ZIndex = 0
    bg.ScaleType = Enum.ScaleType.Crop
    bg.Parent = container

    for _, desc in ipairs(container:GetDescendants()) do
        if desc ~= bg and desc:IsA("GuiObject") then
            desc.ZIndex = math.max(desc.ZIndex, 1)
        end
    end
end)

-- ============================================================
-- 标题栏脚本名右侧：诞生于2026.12.3 蓝色胶囊
-- 左下角：个人信息卡
-- ============================================================
task.spawn(function()
    task.wait(0.5)
    local main = FindMainContainer()
    if not main then
        warn("[JX] 找不到主窗口容器")
        return
    end

    -- 1. 定位标题栏里的脚本名 TextLabel（左上角皇冠右侧）
    local titleLabel = nil
    local bestTop = math.huge
    for _, v in ipairs(main:GetDescendants()) do
        if v:IsA("TextLabel") then
            local txt = v.Text or ""
            if string.find(txt, "JX脚本", 1, true) then
                local topY = v.AbsolutePosition.Y
                if topY < bestTop then
                    bestTop = topY
                    titleLabel = v
                end
            end
        end
    end

    if titleLabel and titleLabel.Parent then
        local host = titleLabel.Parent
        local old = host:FindFirstChild("JX_BirthBadge")
        if old then old:Destroy() end

        -- 测量真实文字宽度，避免固定宽度 TextLabel 把胶囊推远
        local textW = titleLabel.TextBounds.X
        if not textW or textW <= 0 then
            local okSize, size = pcall(function()
                return TextService:GetTextSize(
                    titleLabel.Text,
                    titleLabel.TextSize,
                    titleLabel.Font,
                    Vector2.new(10000, 10000)
                )
            end)
            textW = okSize and size.X or 64
        end

        local badgeTextStr = "诞生于2026.12.3"
        local badgeH = 22
        local badgeW = math.floor(textW) + 46

        local badge = Instance.new("Frame")
        badge.Name = "JX_BirthBadge"
        badge.BackgroundColor3 = Color3.fromRGB(64, 102, 215)
        badge.BackgroundTransparency = 0
        badge.BorderSizePixel = 0
        badge.Size = UDim2.new(0, badgeW, 0, badgeH)
        badge.ZIndex = (titleLabel.ZIndex or 1) + 5
        badge.ClipsDescendants = false

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = badge

        -- 日历小图标
        local iconFrame = Instance.new("Frame")
        iconFrame.Name = "CalIcon"
        iconFrame.BackgroundTransparency = 1
        iconFrame.Size = UDim2.new(0, 12, 0, 12)
        iconFrame.AnchorPoint = Vector2.new(0, 0.5)
        iconFrame.Position = UDim2.new(0, 10, 0.5, 0)
        iconFrame.ZIndex = badge.ZIndex + 1
        iconFrame.Parent = badge

        local iconStroke = Instance.new("UIStroke")
        iconStroke.Color = Color3.fromRGB(255, 255, 255)
        iconStroke.Thickness = 1.2
        iconStroke.Parent = iconFrame

        local iconCorner = Instance.new("UICorner")
        iconCorner.CornerRadius = UDim.new(0, 2)
        iconCorner.Parent = iconFrame

        local iconBar = Instance.new("Frame")
        iconBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        iconBar.BorderSizePixel = 0
        iconBar.Size = UDim2.new(1, 0, 0, 2)
        iconBar.Position = UDim2.new(0, 0, 0, 3)
        iconBar.ZIndex = badge.ZIndex + 2
        iconBar.Parent = iconFrame

        -- 文字
        local dateText = Instance.new("TextLabel")
        dateText.Name = "Text"
        dateText.BackgroundTransparency = 1
        dateText.Size = UDim2.new(1, -28, 1, 0)
        dateText.Position = UDim2.new(0, 26, 0, 0)
        dateText.Font = Enum.Font.GothamBold
        dateText.TextSize = 11
        dateText.TextColor3 = Color3.fromRGB(255, 255, 255)
        dateText.TextXAlignment = Enum.TextXAlignment.Left
        dateText.Text = badgeTextStr
        dateText.ZIndex = badge.ZIndex + 1
        dateText.Parent = badge

        local hostList = host:FindFirstChildOfClass("UIListLayout")
        if hostList then
            badge.LayoutOrder = (titleLabel.LayoutOrder or 0) + 1
            badge.Parent = host
        else
            badge.Parent = host
            local relX = (titleLabel.AbsolutePosition.X - host.AbsolutePosition.X)
                + textW + 10
            local relY = (titleLabel.AbsolutePosition.Y - host.AbsolutePosition.Y)
                + (titleLabel.AbsoluteSize.Y - badgeH) / 2
            badge.Position = UDim2.new(0, relX, 0, relY)
        end
    else
        warn("[JX] 未定位到标题栏脚本名标签")
    end

    -- 2. 左下角个人信息卡
    local oldCard = main:FindFirstChild("JX_ProfileCard")
    if oldCard then oldCard:Destroy() end

    local profile = Instance.new("Frame")
    profile.Name = "JX_ProfileCard"
    profile.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
    profile.BackgroundTransparency = 0.15
    profile.BorderSizePixel = 0
    profile.Size = UDim2.new(0, 178, 0, 48)
    profile.AnchorPoint = Vector2.new(0, 1)
    profile.Position = UDim2.new(0, 12, 1, -14)
    profile.ZIndex = 100
    profile.Parent = main

    local pCorner = Instance.new("UICorner")
    pCorner.CornerRadius = UDim.new(0, 10)
    pCorner.Parent = profile

    local avatar = Instance.new("ImageLabel")
    avatar.Name = "Avatar"
    avatar.BackgroundColor3 = Color3.fromRGB(48, 52, 62)
    avatar.BorderSizePixel = 0
    avatar.Image = "rbxassetid://7734068321"
    avatar.Size = UDim2.new(0, 36, 0, 36)
    avatar.AnchorPoint = Vector2.new(0, 0.5)
    avatar.Position = UDim2.new(0, 6, 0.5, 0)
    avatar.ZIndex = 101
    avatar.Parent = profile

    local aCorner = Instance.new("UICorner")
    aCorner.CornerRadius = UDim.new(1, 0)
    aCorner.Parent = avatar

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "Name"
    nameLabel.BackgroundTransparency = 1
    nameLabel.Size = UDim2.new(1, -52, 0, 19)
    nameLabel.Position = UDim2.new(0, 48, 0, 5)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 13
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Text = "无解"
    nameLabel.ZIndex = 101
    nameLabel.Parent = profile

    local subLabel = Instance.new("TextLabel")
    subLabel.Name = "Sub"
    subLabel.BackgroundTransparency = 1
    subLabel.Size = UDim2.new(1, -52, 0, 16)
    subLabel.Position = UDim2.new(0, 48, 0, 25)
    subLabel.Font = Enum.Font.Gotham
    subLabel.TextSize = 11
    subLabel.TextColor3 = Color3.fromRGB(165, 170, 180)
    subLabel.TextXAlignment = Enum.TextXAlignment.Left
    subLabel.Text = "JX脚本"
    subLabel.ZIndex = 101
    subLabel.Parent = profile
end)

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
-- Tab: 公告
-------------------------------------------------------------------------
local Tab_Announcements = Window:Tab({
    ["Locked"] = false,
    ["Title"] = " 公告",
})

Tab_Announcements:Section({
    TextSize = 17,
    ["Title"] = "QQ群772490407 本脚本是免费的 请勿倒卖😡",
    TextXAlignment = "Left",
})

-------------------------------------------------------------------------
-- Tab: 通用
-------------------------------------------------------------------------
local Tab_General = Window:Tab({
    ["Locked"] = false,
    ["Title"] = " 通用",
})

Tab_General:Slider({
    ["Title"] = "速度设置",
    ["Step"] = 1,
    ["Value"] = { Min = 16, Default = 16, Max = 1000 },
    ["Callback"] = function(Value)
        local speed = ToNumber(Value, 16)
        local hum = GetHumanoid()
        if hum then hum.WalkSpeed = speed end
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
        Workspace.Gravity = ToNumber(Value, 196.2)
    end
})

Tab_General:Slider({
    ["Title"] = "超广角设置",
    ["Step"] = 1,
    ["Value"] = { Min = 20, Default = 70, Max = 120 },
    ["Callback"] = function(Value)
        local cam = GetCamera()
        if cam then cam.FieldOfView = ToNumber(Value, 70) end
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
                                    Box = box, Name = nameText, Distance = distText, Highlight = hl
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
                                d.Distance.Position = Vector2.new(headScreen.X, headScre                                d.Distance.Text = "[" .. distanceNum .. "m]"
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

-------------------------------------------------------------------------
-- Tab: 其他
-------------------------------------------------------------------------
local Tab_Other = Window:Tab({
    ["Locked"] = false,
    ["Title"] = " 其他",
})

Tab_Other:Button({
    ["Title"] = "老外撸管脚本r6",
    ["Desc"] = "撸管",
    ["Callback"] = function()
        loadstring(game:HttpGet("https://pastefy.app/YZoglOyJ/raw"))()
    end
})

Tab_Other:Button({
    ["Title"] = "老外撸管脚本r15",
    ["Desc"] = "撸管",
    ["Callback"] = function()
        loadstring(game:HttpGet("https://pastefy.app/YZoglOyJ/raw"))()
    end
})

Tab_Other:Button({
    ["Title"] = "帧率显示",
    ["Desc"] = "显示",
    ["Callback"] = function()
        if LocalPlayer.PlayerGui:FindFirstChild("FPSGui") then return end
        local ScreenGui = Instance.new("ScreenGui")
        ScreenGui.Name = "FPSGui"
        ScreenGui.ResetOnSpawn = false
        ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local TextLabel = Instance.new("TextLabel")
        TextLabel.Name = "FPSLabel"
        TextLabel.Size = UDim2.new(0, 100, 0, 50)
        TextLabel.Position = UDim2.new(0, 10, 0, 10)
        TextLabel.BackgroundTransparency = 1
        TextLabel.Font = Enum.Font.SourceSansBold
        TextLabel.Text = "帧率: 0"
        TextLabel.TextSize = 20
        TextLabel.TextColor3 = Color3.new(1, 1, 1)
        TextLabel.Parent = ScreenGui
        ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
        RunService.RenderStepped:Connect(function()
            local fps = math.floor(1 / RunService.RenderStepped:Wait())
            TextLabel.Text = "帧率: " .. fps
        end)
    end
})

Tab_Other:Button({
    ["Title"] = "时间显示",
    ["Desc"] = "显示",
    ["Callback"] = function()
        if game.CoreGui:FindFirstChild("LBLG") then return end
        local ScreenGui = Instance.new("ScreenGui")
        ScreenGui.Name = "LBLG"
        ScreenGui.Parent = game.CoreGui
        ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local TextLabel = Instance.new("TextLabel")
        TextLabel.Name = "LBL"
        TextLabel.Parent = ScreenGui
        TextLabel.BackgroundColor3 = Color3.new(1, 1, 1)
        TextLabel.BackgroundTransparency = 1
        TextLabel.BorderColor3 = Color3.new(0, 0, 0)
        TextLabel.Position = UDim2.new(0.75, 0, 0.01, 0)
        TextLabel.Size = UDim2.new(0, 133, 0, 30)
        TextLabel.Font = Enum.Font.GothamSemibold
        TextLabel.TextColor3 = Color3.new(1, 1, 1)
        TextLabel.TextScaled = true
        TextLabel.TextSize = 14
        TextLabel.TextWrapped = true
        RunService.Heartbeat:Connect(function()
            local currentTime = os.date("%H时%M分%S秒")
            TextLabel.Text = "北京时间:" .. currentTime
        end)
    end
})

-- 蓝色边框
task.spawn(function()
    task.wait(0.8)
    local main = FindMainContainer()
    if main then
        local stroke = Instance.new("UIStroke")
        stroke.Name = "JX_BlueBorder"
        stroke.Color = Color3.fromRGB(0, 170, 255)
        stroke.Thickness = 1.5
        stroke.Parent = main
    end
end)
