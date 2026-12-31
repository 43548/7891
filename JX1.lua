-- 基础服务定义
local Players          = game:GetService("Players")
local Workspace        = game:GetService("Workspace")
local Lighting         = game:GetService("Lighting")
local RunService       = game:GetService("RunService")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local StarterGui       = game:GetService("StarterGui")
local SoundService     = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Window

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

-- 创建窗口（底图改用代码直接绘制，避免图床链接失效与卡顿）
Window = Library:CreateWindow({
    ["Folder"] = "MyTestHub",
    ["Title"] = "JX Hub",
    ["Author"] = "作者：无解",
    ["Icon"] = "rbxassetid://7734068321",
    HideSearchBar = false,
    BackgroundImageTransparency = 1,
    User = {
        Enabled = true,
        Anonymous = false,
        Callback = function()
            local p = game.Players.LocalPlayer
            print("用户名: " .. p.Name)
            print("显示名: " .. p.DisplayName)
            print("用户ID: " .. p.UserId)
        end
    }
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

-- 底图兜底：纯代码绘制黑底「JX脚本」发光字
task.spawn(function()
    local container = nil
    for i = 1, 40 do
        container = FindMainContainer()
        if container then break end
        task.wait(0.1)
    end
    if not container then return end

    local oldBg = container:FindFirstChild("JX_Background")
    if oldBg then oldBg:Destroy() end

    local bg = Instance.new("Frame")
    bg.Name = "JX_Background"
    bg.BackgroundColor3 = Color3.fromRGB(7, 8, 10)
    bg.BorderSizePixel = 0
    bg.Size = UDim2.fromScale(1, 1)
    bg.Position = UDim2.fromScale(0, 0)
    bg.ZIndex = 0
    bg.ClipsDescendants = true
    bg.Parent = container

    local bgCorner = Instance.new("UICorner")
    local mainCorner = container:FindFirstChildOfClass("UICorner")
    bgCorner.CornerRadius = mainCorner and mainCorner.CornerRadius or UDim.new(0, 10)
    bgCorner.Parent = bg

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.BackgroundTransparency = 1
    title.AnchorPoint = Vector2.new(0.5, 0.5)
    title.Position = UDim2.fromScale(0.5, 0.44)
    title.Size = UDim2.fromScale(0.9, 0.28)
    title.Font = Enum.Font.GothamBlack
    title.Text = "JX脚本"
    title.TextSize = 58
    title.TextColor3 = Color3.fromRGB(235, 245, 255)
    title.ZIndex = 1
    title.Parent = bg

    local titleGrad = Instance.new("UIGradient")
    titleGrad.Rotation = 90
    titleGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(185, 220, 255)),
        ColorSequenceKeypoint.new(0.70, Color3.fromRGB(110, 165, 230)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(210, 235, 255)),
    })
    titleGrad.Parent = title

    local titleStroke = Instance.new("UIStroke")
    titleStroke.Color = Color3.fromRGB(110, 185, 255)
    titleStroke.Thickness = 2
    titleStroke.Transparency = 0.15
    titleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    titleStroke.Parent = title

    local sub = Instance.new("TextLabel")
    sub.Name = "SubTitle"
    sub.BackgroundTransparency = 1
    sub.AnchorPoint = Vector2.new(0.5, 0.5)
    sub.Position = UDim2.fromScale(0.5, 0.63)
    sub.Size = UDim2.fromScale(0.9, 0.1)
    sub.Font = Enum.Font.GothamMedium
    sub.Text = "科技不是高高在上还是服务于人民"
    sub.TextSize = 18
    sub.TextColor3 = Color3.fromRGB(225, 235, 245)
    sub.ZIndex = 1
    sub.Parent = bg

    for _, desc in ipairs(container:GetDescendants()) do
        if desc ~= bg and not desc:IsDescendantOf(bg) and desc:IsA("GuiObject") then
            if desc.ZIndex < 1 then desc.ZIndex = 1 end
            if desc:IsA("Frame") or desc:IsA("CanvasGroup") then
                local s = desc.AbsoluteSize
                local m = container.AbsoluteSize
                if m.X > 0 and m.Y > 0 and s.X > m.X * 0.35 and s.Y > m.Y * 0.35 then
                    if desc.BackgroundTransparency < 0.5 then
                        desc.BackgroundTransparency = 0.55
                    end
                end
            end
        end
    end
end)

local function ToNumber(Value, Default)
    local n = tonumber(Value)
    if type(Value) == "number" then return Value
    elseif type(Value) == "table" then
        local v = Value.Value or Value[1]
        if type(v) == "number" then return v
        elseif type(v) == "string" and tonumber(v) then return tonumber(v) end
    elseif n then return n end
    return Default
end

local function GetHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function CopyText(text)
    local fn = setclipboard or toclipboard
    if fn then pcall(fn, text) end
end

local function NotifyCopySuccess(content)
    CopyText(content)
end

local function getEnv()
    if type(getgenv) == "function" then
        local ok, env = pcall(getgenv)
        if ok and env then return env end
    end
    return _G
end

local flingDropdown, ImpersonateDropdown
local currentFlingTarget = nil
local selectedImpersonateName = ""
local AntiFlingEnabled = false
local SpinEnabled = false
local SpinSpeed = 360

local function getOtherPlayerNames()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p.Name) end
    end
    if #list == 0 then list = { "--" } end
    return list
end

local function refreshPlayerDropdown(dd)
    if not dd then return end
    local list = getOtherPlayerNames()
    if type(dd.SetValues) == "function" then
        pcall(function() dd:SetValues(list) end)
    elseif type(dd.Refresh) == "function" then
        pcall(function() dd:Refresh(list) end)
    end
end

local function powerfulFling(p)
    if not p or p == LocalPlayer then return end
    local char = p.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    task.spawn(function()
        pcall(function()
            local v1 = Instance.new("BodyAngularVelocity")
            v1.AngularVelocity = Vector3.new(math.random(-99999, 99999), math.random(-99999, 99999), math.random(-99999, 99999))
            v1.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            v1.P = 1250
            v1.Parent = hrp
            local v2 = Instance.new("BodyVelocity")
            v2.Velocity = Vector3.new(math.random(-500, 500), 2000, math.random(-500, 500))
            v2.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            v2.P = 1250
            v2.Parent = hrp
            task.wait(0.5)
            if v1 and v1.Parent then v1:Destroy() end
            if v2 and v2.Parent then v2:Destroy() end
        end)
    end)
end

local AntiFlingConn = nil
local function startAntiFling()
    if AntiFlingConn then AntiFlingConn:Disconnect() end
    AntiFlingConn = RunService.Heartbeat:Connect(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            pcall(function()
                if hrp.AssemblyAngularVelocity.Magnitude > 30 then
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end
    end)
end
local function stopAntiFling()
    if AntiFlingConn then AntiFlingConn:Disconnect(); AntiFlingConn = nil end
end

local SpinConn = nil
local function startSpin()
    if SpinConn then SpinConn:Disconnect() end
    SpinConn = RunService.RenderStepped:Connect(function(dt)
        if not SpinEnabled then return end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(SpinSpeed * dt), 0)
        end
    end)
end
local function stopSpin()
    SpinEnabled = false
    if SpinConn then SpinConn:Disconnect(); SpinConn = nil end
end

-------------------------------------------------------------------------
-- Tab: 简介
-------------------------------------------------------------------------
local Tab_Info = Window:Tab({ ["Locked"] = false, ["Title"] = " 简介" })
Tab_Info:Paragraph({
    ["Title"] = "作者：无解\n帮助者：AI",
    ["Desc"] = "支持服务器：\n1.黑暗欺骗\n2.森林中的99夜\n3.速度传奇\n4.力量传奇\n5.doors"
})

-------------------------------------------------------------------------
-- Tab: 公告
-------------------------------------------------------------------------
local Tab_Announcements = Window:Tab({ ["Locked"] = false, ["Title"] = " 公告" })

Tab_Announcements:Button({
    ["Title"] = "复制QQ群",
    ["Desc"] = "772490407",
    ["Callback"] = function()
        CopyText("772490407")
        NotifyCopySuccess("772490407")
    end
})

Tab_Announcements:Button({
    ["Title"] = "复制作者",
    ["Desc"] = "1814947817",
    ["Callback"] = function()
        CopyText("1814947817")
        NotifyCopySuccess("1814947817")
    end
})

-------------------------------------------------------------------------
-- Tab: 主要
-------------------------------------------------------------------------
local Tab_General = Window:Tab({ ["Locked"] = false, ["Title"] = " 主要" })

local InputState = { Speed = "16", Jump = "50", FastRun = "80", Head = "1", Gravity = "196.2", FOV = "70" }
local ToggleState = { Speed = false, Jump = false, FastRun = false, Head = false, Gravity = false, FOV = false }

Tab_General:Input({
    ["Title"] = "速度设置",
    ["Placeholder"] = "输入速度（默认16，范围16-1000）",
    ["Value"] = InputState.Speed,
    ["Callback"] = function(Value)
        InputState.Speed = tostring(Value or "")
        if ToggleState.Speed then
            local hum = GetHumanoid()
            if hum then hum.WalkSpeed = math.clamp(ToNumber(InputState.Speed, 16), 16, 1000) end
        end
    end
})

Tab_General:Toggle({
    ["Title"] = "开启速度设置",
    ["Desc"] = "开/关行走速度",
    ["Callback"] = function(Enabled)
        ToggleState.Speed = Enabled
        local hum = GetHumanoid()
        if hum then
            if Enabled then
                hum.WalkSpeed = math.clamp(ToNumber(InputState.Speed, 16), 16, 1000)
            else
                hum.WalkSpeed = 16
            end
        end
    end
})

Tab_General:Input({
    ["Title"] = "跳跃设置",
    ["Placeholder"] = "输入跳跃力（默认50，范围50-200）",
    ["Value"] = InputState.Jump,
    ["Callback"] = function(Value)
        InputState.Jump = tostring(Value or "")
        if ToggleState.Jump then
            local hum = GetHumanoid()
            if hum then
                hum.UseJumpPower = true
                hum.JumpPower = math.clamp(ToNumber(InputState.Jump, 50), 50, 200)
            end
        end
    end
})

Tab_General:Toggle({
    ["Title"] = "开启跳跃设置",
    ["Desc"] = "开/关跳跃力",
    ["Callback"] = function(Enabled)
        ToggleState.Jump = Enabled
        local hum = GetHumanoid()
        if hum then
            if Enabled then
                hum.UseJumpPower = true
                hum.JumpPower = math.clamp(ToNumber(InputState.Jump, 50), 50, 200)
            else
                hum.UseJumpPower = true
                hum.JumpPower = 50
            end
        end
    end
})

Tab_General:Input({
    ["Title"] = "设置快速奔跑",
    ["Placeholder"] = "输入快速奔跑速度（默认80）",
    ["Value"] = InputState.FastRun,
    ["Callback"] = function(Value)
        InputState.FastRun = tostring(Value or "")
    end
})

Tab_General:Toggle({
    ["Title"] = "开启快速奔跑(开/关)",
    ["Desc"] = "移动时持续加速",
    ["Callback"] = function(Enabled)
        ToggleState.FastRun = Enabled
        if Enabled then
            if _G.__fastRunConn then _G.__fastRunConn:Disconnect() end
            _G.__fastRunConn = RunService.Heartbeat:Connect(function()
                local char = LocalPlayer.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Parent and hum.MoveDirection.Magnitude > 0 then
                        local speed = ToNumber(InputState.FastRun, 80)
                        pcall(function() char:TranslateBy(hum.MoveDirection * speed / 0.5) end)
                    end
                end
            end)
        else
            if _G.__fastRunConn then _G.__fastRunConn:Disconnect(); _G.__fastRunConn = nil end
        end
    end
})

Tab_General:Input({
    ["Title"] = "头部大小",
    ["Placeholder"] = "输入头部尺寸（默认1，范围0.5-100）",
    ["Value"] = InputState.Head,
    ["Callback"] = function(Value)
        InputState.Head = tostring(Value or "")
        if ToggleState.Head then
            local headSize = math.clamp(ToNumber(InputState.Head, 1), 0.5, 100)
            local char = LocalPlayer.Character
            local head = char and char:FindFirstChild("Head")
            if head and head:IsA("BasePart") then
                head.Size = Vector3.new(headSize, headSize, headSize)
                pcall(function() head.BodyPartSize = Vector3.new(headSize, headSize, headSize) end)
            end
        end
    end
})

Tab_General:Toggle({
    ["Title"] = "开启头部大小",
    ["Desc"] = "开/关头部尺寸修改",
    ["Callback"] = function(Enabled)
        ToggleState.Head = Enabled
        local headSize = Enabled and math.clamp(ToNumber(InputState.Head, 1), 0.5, 100) or 1
        local char = LocalPlayer.Character
        local head = char and char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            head.Size = Vector3.new(headSize, headSize, headSize)
            pcall(function() head.BodyPartSize = Vector3.new(headSize, headSize, headSize) end)
        end
    end
})

Tab_General:Input({
    ["Title"] = "重力设置",
    ["Placeholder"] = "输入重力（默认196.2，范围0-196.2）",
    ["Value"] = InputState.Gravity,
    ["Callback"] = function(Value)
        InputState.Gravity = tostring(Value or "")
        if ToggleState.Gravity then
            Workspace.Gravity = math.clamp(ToNumber(InputState.Gravity, 196.2), 0, 196.2)
        end
    end
})

Tab_General:Toggle({
    ["Title"] = "开启重力设置",
    ["Desc"] = "开/关重力修改",
    ["Callback"] = function(Enabled)
        ToggleState.Gravity = Enabled
        if Enabled then
            Workspace.Gravity = math.clamp(ToNumber(InputState.Gravity, 196.2), 0, 196.2)
        else
            Workspace.Gravity = 196.2
        end
    end
})

Tab_General:Input({
    ["Title"] = "超广角设置",
    ["Placeholder"] = "输入FOV（默认70，范围20-120）",
    ["Value"] = InputState.FOV,
    ["Callback"] = function(Value)
        InputState.FOV = tostring(Value or "")
        if ToggleState.FOV then
            local cam = GetCamera()
            if cam then
                cam.FieldOfView = math.clamp(ToNumber(InputState.FOV, 70), 20, 120)
            end
        end
    end
})

Tab_General:Toggle({
    ["Title"] = "开启超广角设置",
    ["Desc"] = "开/关视野FOV修改",
    ["Callback"] = function(Enabled)
        ToggleState.FOV = Enabled
        local cam = GetCamera()
        if cam then
            if Enabled then
                cam.FieldOfView = math.clamp(ToNumber(InputState.FOV, 70), 20, 120)
            else
                cam.FieldOfView = 70
            end
        end
    end
})

-- 飞行功能（重写版）：BodyVelocity 抵消重力，悬停不掉落
local _flySpeed = 5
local _flyConn = nil
local _flyBV = nil

local function destroyFlyVelocity()
    if _flyBV then
        pcall(function() _flyBV:Destroy() end)
        _flyBV = nil
    end
end

Tab_General:Input({
    ["Title"] = "飞行速度",
    ["Desc"] = "输入数字设置速度",
    ["Placeholder"] = "默认 5",
    ["Value"] = "5",
    ["Callback"] = function(v)
        local n = tonumber(v)
        if n and n > 0 then _flySpeed = n end
    end
})

Tab_General:Toggle({
    ["Title"] = "启用飞行",
    ["Desc"] = "开启/关闭飞行",
    ["Callback"] = function(on)
        if _flyConn then _flyConn:Disconnect(); _flyConn = nil end
        destroyFlyVelocity()

        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.Velocity = Vector3.zero
        end

        if not on then return end

        local function attachBV(r)
            destroyFlyVelocity()
            local bv = Instance.new("BodyVelocity")
            bv.Name = "JX_FlyBV"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.zero
            bv.P = 12500
            bv.Parent = r
            _flyBV = bv
            return bv
        end

        if root then attachBV(root) end

        _flyConn = RunService.RenderStepped:Connect(function(dt)
            local c = LocalPlayer.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not (r and h and h.Health > 0) then
                destroyFlyVelocity()
                return
            end

            if not _flyBV or _flyBV.Parent ~= r then
                attachBV(r)
            end

            local dir = Vector3.zero
            local mv = h.MoveDirection

            if mv.Magnitude > 0.01 then
                local flatMv = Vector3.new(mv.X, 0, mv.Z)
                local cam = Workspace.CurrentCamera
                if flatMv.Magnitude > 0.01 and cam then
                    local lv = cam.CFrame.LookVector
                    local flatCam = Vector3.new(lv.X, 0, lv.Z)
                    if flatCam.Magnitude > 0.01 and flatMv.Unit:Dot(flatCam.Unit) > 0.5 then
                        dir = flatMv.Unit + Vector3.new(0, lv.Y, 0)
                    else
                        dir = flatMv.Unit
                    end
                else
                    dir = mv.Unit
                end
            else
                local cam = Workspace.CurrentCamera
                if cam then
                    local look = cam.CFrame.LookVector
                    local right = cam.CFrame.RightVector
                    local wasd = Vector3.zero
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then wasd += look end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then wasd -= look end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then wasd += right end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then wasd -= right end
                    if wasd.Magnitude > 0.01 then dir = wasd.Unit end
                end
            end

            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                dir += Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                dir -= Vector3.new(0, 1, 0)
            end

            if _flyBV then
                if dir.Magnitude > 0.01 then
                    _flyBV.Velocity = dir.Unit * _flySpeed
                else
                    _flyBV.Velocity = Vector3.zero
                end
            end
        end)
    end
})

-- 玩家传送（主要页）
do
    local selectedName = nil
    local dropdownObj = nil

    local function getRoot(plr)
        local char = plr and plr.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function getPlayerNames()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(list, p.Name) end
        end
        if #list == 0 then list = { "--" } end
        return list
    end

    local function refreshDropdown()
        if not dropdownObj then return end
        if selectedName and not Players:FindFirstChild(selectedName) then selectedName = nil end
        local list = getPlayerNames()
        if type(dropdownObj.SetValues) == "function" then
            pcall(function() dropdownObj:SetValues(list) end)
        elseif type(dropdownObj.Refresh) == "function" then
            pcall(function() dropdownObj:Refresh(list) end)
        end
    end

    local function tpToPlayer(target)
        if not target or target == LocalPlayer then return end
        local myRoot = getRoot(LocalPlayer)
        local tRoot = getRoot(target)
        if not myRoot or not tRoot then return end
        local pos = tRoot.Position
        local look = tRoot.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, 1) end
        flat = flat.Unit
        local dest = CFrame.lookAt(pos - flat * 3 + Vector3.new(0, 2, 0), pos + Vector3.new(0, 2, 0))
        task.spawn(function()
            local t = os.clock() + 0.15
            while os.clock() < t do
                local r = getRoot(LocalPlayer)
                if r then
                    pcall(function()
                        r.Anchored = false
                        r.AssemblyLinearVelocity = Vector3.zero
                        r.Velocity = Vector3.zero
                        r.RotVelocity = Vector3.zero
                        r.CFrame = dest
                    end)
                end
                RunService.Heartbeat:Wait()
            end
        end)
    end

    Tab_General:Button({
        ["Title"] = "传送最近玩家",
        ["Desc"] = "传送到离你最近的玩家",
        ["Callback"] = function()
            local myRoot = getRoot(LocalPlayer)
            if not myRoot then return end
            local nearest, best = nil, math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local r = getRoot(p)
                    if r then
                        local d = (r.Position - myRoot.Position).Magnitude
                        if d < best then best = d; nearest = p end
                    end
                end
            end
            if nearest then tpToPlayer(nearest) end
        end
    })

    dropdownObj = Tab_General:Dropdown({
        ["Title"] = "选定传送玩家",
        ["Desc"] = "展开选择玩家",
        ["Values"] = getPlayerNames(),
        ["Value"] = "--",
        ["Callback"] = function(val)
            if val and val ~= "--" then selectedName = val else selectedName = nil end
        end
    })

    Tab_General:Button({
        ["Title"] = "确定传送到此人",
        ["Desc"] = "传送到下拉框选中的玩家",
        ["Callback"] = function()
            local target = selectedName and Players:FindFirstChild(selectedName)
            if not target then
                refreshDropdown()
                return
            end
            tpToPlayer(target)
        end
    })

    Players.PlayerAdded:Connect(function() task.wait(0.2); refreshDropdown() end)
    Players.PlayerRemoving:Connect(function(p)
        if p.Name == selectedName then selectedName = nil end
        task.wait(0.1); refreshDropdown()
    end)
    task.spawn(function()
        while true do task.wait(3); refreshDropdown() end
    end)
end

-- 夜视
local NightVisionState = { Originals = nil, Effect = nil }
Tab_General:Toggle({
    ["Title"] = "夜视",
    ["Desc"] = "提亮场景亮度",
    ["Callback"] = function(Value)
        if Value then
            if not NightVisionState.Originals then
                NightVisionState.Originals = {
                    Ambient = Lighting.Ambient,
                    OutdoorAmbient = Lighting.OutdoorAmbient,
                    Brightness = Lighting.Brightness,
                    ClockTime = Lighting.ClockTime,
                    FogEnd = Lighting.FogEnd,
                    GlobalShadows = Lighting.GlobalShadows,
                }
            end
            Lighting.Ambient = Color3.fromRGB(170, 170, 170)
            Lighting.OutdoorAmbient = Color3.fromRGB(170, 170, 170)
            Lighting.Brightness = 2.5
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 100000
            if not NightVisionState.Effect or not NightVisionState.Effect.Parent then
                local cc = Instance.new("ColorCorrectionEffect")
                cc.Name = "JX_NightVision"
                cc.Brightness = 0.25
                cc.Contrast = 0.1
                cc.Saturation = 0.1
                cc.Parent = Lighting
                NightVisionState.Effect = cc
            else
                NightVisionState.Effect.Enabled = true
            end
        else
            if NightVisionState.Originals then
                Lighting.Ambient = NightVisionState.Originals.Ambient
                Lighting.OutdoorAmbient = NightVisionState.Originals.OutdoorAmbient
                Lighting.Brightness = NightVisionState.Originals.Brightness
                Lighting.ClockTime = NightVisionState.Originals.ClockTime
                Lighting.FogEnd = NightVisionState.Originals.FogEnd
                Lighting.GlobalShadows = NightVisionState.Originals.GlobalShadows
            end
            if NightVisionState.Effect then
                NightVisionState.Effect:Destroy()
                NightVisionState.Effect = nil
            end
        end
    end
})

-- 穿墙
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
            if _G.__noclipConn then _G.__noclipConn:Disconnect(); _G.__noclipConn = nil end
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end
})

-- 无限跳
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
            if _G.__infJumpConn then _G.__infJumpConn:Disconnect(); _G.__infJumpConn = nil end
        end
    end
})

-- 透视
Tab_General:Toggle({
    ["Title"] = "透视",
    ["Desc"] = "方框+名称+距离+高亮",
    ["Callback"] = function(Value)
        local espColor = Color3.fromRGB(0, 255, 0)
        local function ClearESP()
            if _G.__espConn then _G.__espConn:Disconnect(); _G.__espConn = nil end
            for _, d in pairs(_G.__espDrawings or {}) do
                if d.Box then pcall(function() d.Box:Remove() end) end
                if d.Name then pcall(function() d.Name:Remove() end) end
                if d.Distance then pcall(function() d.Distance:Remove() end) end
                if d.Highlight then pcall(function() d.Highlight:Destroy() end) end
            end
            _G.__espDrawings = {}
        end

        if Value then
            ClearESP()
            _G.__espDrawings = _G.__espDrawings or {}
            _G.__espConn = RunService.RenderStepped:Connect(function()
                local cam = GetCamera()
                if not cam then return end
                local allPlayers = Players:GetPlayers()
                for player, drawings in pairs(_G.__espDrawings) do
                    if not player.Parent or not table.find(allPlayers, player) then
                        if drawings.Box then pcall(function() drawings.Box:Remove() end) end
                        if drawings.Name then pcall(function() drawings.Name:Remove() end) end
                        if drawings.Distance then pcall(function() drawings.Distance:Remove() end) end
                        if drawings.Highlight then pcall(function() drawings.Highlight:Destroy() end) end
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
                                box.Visible = false

                                local nameText = Drawing.new("Text")
                                nameText.Size = 16
                                nameText.Center = true
                                nameText.Outline = true
                                nameText.Color = espColor
                                nameText.Font = 2
                                nameText.Visible = false

                                local distText = Drawing.new("Text")
                                distText.Size = 14
                                distText.Center = true
                                distText.Outline = true
                                distText.Color = espColor
                                distText.Font = 2
                                distText.Visible = false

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
                            if not d.Highlight or not d.Highlight.Parent then
                                local hl = Instance.new("Highlight")
                                hl.Name = "__ESP"
                                hl.FillColor = espColor
                                hl.OutlineColor = espColor
                                hl.FillTransparency = 0.6
                                hl.OutlineTransparency = 0
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                hl.Adornee = char
                                hl.Parent = char
                                d.Highlight = hl
                            end

                            local headTop = head.Position + Vector3.new(0, head.Size.Y / 2, 0)
                            local rootBottom = hrp.Position - Vector3.new(0, 3, 0)
                            local topScreen, topOn = cam:WorldToViewportPoint(headTop)
                            local botScreen, botOn = cam:WorldToViewportPoint(rootBottom)

                            if topOn and botOn and topScreen.Z > 0 and botScreen.Z > 0 then
                                local h = math.abs(botScreen.Y - topScreen.Y)
                                local w = h * 0.55
                                d.Box.Size = Vector2.new(w, h)
                                d.Box.Position = Vector2.new(topScreen.X - w / 2, topScreen.Y)
                                d.Box.Visible = true

                                d.Name.Text = player.DisplayName
                                d.Name.Position = Vector2.new(topScreen.X, topScreen.Y - 18)
                                d.Name.Visible = true

                                local dist = math.floor((cam.CFrame.Position - hrp.Position).Magnitude)
                                d.Distance.Text = string.format("[%d studs]", dist)
                                d.Distance.Position = Vector2.new(topScreen.X, botScreen.Y + 2)
                                d.Distance.Visible = true
                            else
                                d.Box.Visible = false
                                d.Name.Visible = false
                                d.Distance.Visible = false
                            end
                        elseif _G.__espDrawings[player] then
                            local d = _G.__espDrawings[player]
                            if d.Box then pcall(function() d.Box:Remove() end) end
                            if d.Name then pcall(function() d.Name:Remove() end) end
                            if d.Distance then pcall(function() d.Distance:Remove() end) end
                            if d.Highlight then pcall(function() d.Highlight:Destroy() end) end
                            _G.__espDrawings[player] = nil
                        end
                    end
                end
            end)
        else
            ClearESP()
        end
    end
})

-- 甩飞
do
    local selectedName = nil
    local dd

    dd = Tab_General:Dropdown({
        ["Title"] = "选定甩飞玩家",
        ["Desc"] = "展开选择目标",
        ["Values"] = getOtherPlayerNames(),
        ["Value"] = "--",
        ["Callback"] = function(val)
            if val and val ~= "--" then selectedName = val else selectedName = nil end
        end
    })
    flingDropdown = dd

    Tab_General:Button({
        ["Title"] = "甩飞选中玩家",
        ["Desc"] = "对选中玩家执行甩飞",
        ["Callback"] = function()
            local target = selectedName and Players:FindFirstChild(selectedName)
            if target then powerfulFling(target) end
        end
    })

    Players.PlayerAdded:Connect(function() task.wait(0.2); refreshPlayerDropdown(dd) end)
    Players.PlayerRemoving:Connect(function(p)
        if p.Name == selectedName then selectedName = nil end
        task.wait(0.1); refreshPlayerDropdown(dd)
    end)
end

-- 防甩飞
Tab_General:Toggle({
    ["Title"] = "防甩飞",
    ["Desc"] = "防止角色被甩飞",
    ["Callback"] = function(Enabled)
        AntiFlingEnabled = Enabled
        if Enabled then startAntiFling() else stopAntiFling() end
    end
})

-- 原地旋转
Tab_General:Toggle({
    ["Title"] = "原地旋转",
    ["Desc"] = "开启后角色原地旋转",
    ["Callback"] = function(Enabled)
        SpinEnabled = Enabled
        if Enabled then startSpin() else stopSpin() end
    end
})

-- 踏空行走
do
    local airWalkEnabled = false
    local airWalkConn = nil
    local airWalkPlatform = nil
    local airWalkLockedY = nil
    local airWalkLastPos = nil

    local function destroyAirWalkPlatform()
        if airWalkPlatform then
            pcall(function() airWalkPlatform:Destroy() end)
            airWalkPlatform = nil
        end
    end

    local function stopAirWalk()
        airWalkEnabled = false
        if airWalkConn then airWalkConn:Disconnect(); airWalkConn = nil end
        destroyAirWalkPlatform()
        airWalkLockedY = nil
        airWalkLastPos = nil
    end

    local function startAirWalk()
        stopAirWalk()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        airWalkEnabled = true
        airWalkLockedY = root.Position.Y
        airWalkConn = RunService.Heartbeat:Connect(function()
            if not airWalkEnabled then return end
            local char2 = LocalPlayer.Character
            local root2 = char2 and char2:FindFirstChild("HumanoidRootPart")
            if not root2 then destroyAirWalkPlatform(); airWalkLastPos = nil; return end
            local pos = root2.Position
            if math.abs(pos.Y - airWalkLockedY) > 3 then destroyAirWalkPlatform(); airWalkLastPos = nil; return end
            if airWalkLastPos and (Vector2.new(pos.X, pos.Z) - Vector2.new(airWalkLastPos.X, airWalkLastPos.Z)).Magnitude < 0.5 then return end
            destroyAirWalkPlatform()
            local platform = Instance.new("Part")
            platform.Name = "AirWalkPlatform"
            platform.Size = Vector3.new(6, 1, 6)
            platform.Anchored = true
            platform.CanCollide = true
            platform.Transparency = 0.3
            platform.CFrame = CFrame.new(Vector3.new(pos.X, airWalkLockedY - 3, pos.Z))
            platform.Parent = workspace
            airWalkPlatform = platform
            airWalkLastPos = pos
        end)
    end

    Tab_General:Toggle({
        ["Title"] = "踏空行走",
        ["Desc"] = "在空中生成落脚平台",
        ["Value"] = false,
        ["Callback"] = function(state)
            if state then startAirWalk() else stopAirWalk() end
        end
    })
end

-- 彩色流动边框（低速低频更新，避免卡顿）
task.spawn(function()
    local main = nil
    for i = 1, 30 do
        task.wait(0.1)
        main = FindMainContainer()
        if main then break end
    end
    if not main then return end

    local old = main:FindFirstChild("JX_BlueBorder")
    if old then old:Destroy() end

    local stroke = main:FindFirstChild("JX_RainbowBorder")
    if not stroke then
        stroke = Instance.new("UIStroke")
        stroke.Name = "JX_RainbowBorder"
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Thickness = 1.5
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Transparency = 0
        stroke.Parent = main
    end

    local grad = stroke:FindFirstChild("RainbowGradient")
    if not grad then
        grad = Instance.new("UIGradient")
        grad.Name = "RainbowGradient"
        grad.Parent = stroke
    end

    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 85)),
        ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 170, 0)),
        ColorSequenceKeypoint.new(0.40, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 255, 140)),
        ColorSequenceKeypoint.new(0.80, Color3.fromRGB(0, 170, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 85)),
    })

    while main.Parent and stroke.Parent do
        local t = tick()
        grad.Rotation = (t * 35) % 360
        grad.Offset = Vector2.new((t * 0.08) % 1, 0)
        task.wait(0.08)
    end
end)

-- 玩家下拉框刷新
task.spawn(function()
    while true do
        task.wait(2)
        refreshPlayerDropdown(flingDropdown)
        refreshPlayerDropdown(ImpersonateDropdown)
    end
end)
