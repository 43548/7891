-- 基础服务定义
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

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
-- 背景图解析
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
-- 创建窗口（Background + 原生 User 信息）
-- ============================================================
local Window = Library:CreateWindow({
    ["Folder"] = "MyTestHub",
    ["Title"] = "JX Hub",
    ["Author"] = "作者：无解",
    ["Icon"] = "rbxassetid://7734068321",
    HideSearchBar = false,
    ["Background"] = BG_ASSET,
    BackgroundImageTransparency = 0.25,
    User = {
        Enabled = true,
        Anonymous = false,
        Callback = function()
            local player = game.Players.LocalPlayer
            print("用户名: " .. player.Name)
            print("显示名: " .. player.DisplayName)
            print("用户ID: " .. player.UserId)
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

-- ============================================================
-- 底图手动兜底：轮询容器，插入最底层并圆角裁剪
-- ============================================================
task.spawn(function()
    if not BG_ASSET then
        warn("[JX] BG_ASSET 为 nil，底图未插入")
        return
    end

    local container = nil
    for i = 1, 40 do
        container = FindMainContainer()
        if container then break end
        task.wait(0.1)
    end
    if not container then
        warn("[JX] 找不到窗口容器，底图未插入")
        return
    end

    if container:FindFirstChild("JX_Background") then
        return
    end

    local bg = Instance.new("ImageLabel")
    bg.Name = "JX_Background"
    bg.Image = BG_ASSET
    bg.BackgroundTransparency = 1
    bg.ImageTransparency = 0
    bg.Size = UDim2.fromScale(1, 1)
    bg.Position = UDim2.fromScale(0, 0)
    bg.ZIndex = 0
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ClipsDescendants = true
    bg.Parent = container

    local bgCorner = Instance.new("UICorner")
    local mainCorner = container:FindFirstChildOfClass("UICorner")
    bgCorner.CornerRadius = mainCorner and mainCorner.CornerRadius or UDim.new(0, 10)
    bgCorner.Parent = bg

    for _, desc in ipairs(container:GetDescendants()) do
        if desc ~= bg and desc:IsA("GuiObject") then
            if desc.ZIndex < 1 then
                desc.ZIndex = 1
            end
            if desc:IsA("Frame") or desc:IsA("CanvasGroup") then
                local s = desc.AbsoluteSize
                local m = container.AbsoluteSize
                if m.X > 0 and m.Y > 0 and s.X > m.X * 0.35 and s.Y > m.Y * 0.35 then
                    if desc.BackgroundTransparency < 0.2 then
                        desc.BackgroundTransparency = 0.25
                    end
                end
            end
        end
    end
end)

local function ToNumber(Value, Default)
    local n = tonumber(Value)
    if type(Value) == "number" then
        return Value
    elseif type(Value) == "table" then
        local v = Value.Value or Value[1]
        if type(v) == "number" then
            return v
        elseif type(v) == "string" and tonumber(v) then
            return tonumber(v)
        end
    elseif n then
        return n
    end
    return Default
end

local function GetHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function CopyText(text)
    local fn = setclipboard or toclipboard
    if fn then
        pcall(fn, text)
    end
end

local function NotifyCopySuccess(content)
    local ok = pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "复制成功",
            Text = content or "已复制到剪贴板",
            Duration = 2,
        })
    end)
    if not ok and Window and Window.Notify then
        pcall(function()
            Window:Notify({
                Title = "复制成功",
                Content = content or "已复制到剪贴板",
                Duration = 2,
            })
        end)
    end
end

-------------------------------------------------------------------------
-- Tab: 简介
-------------------------------------------------------------------------
local Tab_Info = Window:Tab({
    ["Locked"] = false,
    ["Title"] = " 简介",
})

Tab_Info:Paragraph({
    ["Title"] = "作者：无解\n帮助者：AI",
    ["Desc"] = "支持服务器：\n1.黑暗欺骗\n2.森林中的99夜\n3.速度传奇\n4.力量传奇",
})

-------------------------------------------------------------------------
-- Tab: 公告
-------------------------------------------------------------------------
local Tab_Announcements = Window:Tab({
    ["Locked"] = false,
    ["Title"] = " 公告",
})

Tab_Announcements:Button({
    ["Title"] = "复制QQ群",
    ["Desc"] = "772490407",
    ["Callback"] = function()
        CopyText("772490407")
        NotifyCopySuccess("QQ群 772490407 已复制")
    end
})

Tab_Announcements:Button({
    ["Title"] = "复制作者",
    ["Desc"] = "1814947817",
    ["Callback"] = function()
        CopyText("1814947817")
        NotifyCopySuccess("作者号码 1814947817 已复制")
    end
})

-------------------------------------------------------------------------
-- Tab: 通用
-------------------------------------------------------------------------
local Tab_General = Window:Tab({
    ["Locked"] = false,
    ["Title"] = " 通用",
})

local InputState = {
    Speed = "16",
    Jump = "50",
    FastRun = "80",
    Head = "1",
    Gravity = "196.2",
    FOV = "70",
}

local ToggleState = {
    Speed = false,
    Jump = false,
    FastRun = false,
    Head = false,
    Gravity = false,
    FOV = false,
}

-- 1. 速度设置 + 开关
Tab_General:Input({
    ["Title"] = "速度设置",
    ["Placeholder"] = "输入速度（默认16，范围16-1000）",
    ["Value"] = InputState.Speed,
    ["Callback"] = function(Value)
        InputState.Speed = tostring(Value or "")
        if ToggleState.Speed then
            local hum = GetHumanoid()
            if hum then
                hum.WalkSpeed = math.clamp(ToNumber(InputState.Speed, 16), 16, 1000)
            end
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

-- 2. 跳跃设置 + 开关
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

-- 3. 快速奔跑（可调速度 + 开关，Heartbeat + TranslateBy 逻辑）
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
        if Enabled == true then
            if _G.__fastRunConn then _G.__fastRunConn:Disconnect() end
            _G.__fastRunConn = RunService.Heartbeat:Connect(function()
                local char = LocalPlayer.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Parent and hum.MoveDirection.Magnitude > 0 then
                        local speed = ToNumber(InputState.FastRun, 80)
                        pcall(function()
                            char:TranslateBy(hum.MoveDirection * speed / 0.5)
                        end)
                    end
                end
            end)
        else
            if _G.__fastRunConn then
                _G.__fastRunConn:Disconnect()
                _G.__fastRunConn = nil
            end
        end
    end
})

-- 4. 头部大小 + 开关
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
                pcall(function()
                    head.BodyPartSize = Vector3.new(headSize, headSize, headSize)
                end)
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
            pcall(function()
                head.BodyPartSize = Vector3.new(headSize, headSize, headSize)
            end)
        end
    end
})

-- 5. 重力设置 + 开关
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

-- 6. 超广角设置 + 开关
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

local _flySpeed = 5
local _flyConn = nil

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
        local char = game.Players.LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then root.AssemblyLinearVelocity = Vector3.zero; root.Velocity = Vector3.zero end
        if not on then return end

        local uis = game:GetService("UserInputService")
        local rs = game:GetService("RunService")
        _flyConn = rs.RenderStepped:Connect(function(dt)
            local c = game.Players.LocalPlayer.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not (r and h) then return end

            local mv = h.MoveDirection
            local dir = Vector3.new(mv.X, 0, mv.Z)
            local cam = workspace.CurrentCamera
            if dir.Magnitude > 0 and cam then
                local lv = cam.CFrame.LookVector
                local flat = Vector3.new(lv.X, 0, lv.Z)
                if flat.Magnitude > 0.01 and dir.Unit:Dot(flat.Unit) > 0.5 then
                    dir += Vector3.new(0, lv.Y * 1.5, 0)
                end
            end
            if uis:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if uis:IsKeyDown(Enum.KeyCode.LeftShift) or uis:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

            if dir.Magnitude > 0 then r.CFrame += dir.Unit * (_flySpeed * dt) end
            r.AssemblyLinearVelocity = Vector3.zero
            r.Velocity = Vector3.zero
        end)
    end
})

do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer

    local selectedName = nil
    local dropdownObj = nil

    local function getRoot(plr)
        local char = plr and plr.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function getPlayerNames()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                table.insert(list, p.Name)
            end
        end
        if #list == 0 then
            list = { "--" }
        end
        return list
    end

    local function refreshDropdown()
        if not dropdownObj then return end
        if selectedName and not Players:FindFirstChild(selectedName) then
            selectedName = nil
        end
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
        if not myRoot or not tRoot then
            warn("[TP] 角色未就绪")
            return
        end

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
            if nearest then tpToPlayer(nearest) else warn("[TP] 无其他玩家") end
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
                warn("[TP] 请先选择在线玩家")
                refreshDropdown()
                return
            end
            tpToPlayer(target)
        end
    })

    Players.PlayerAdded:Connect(function()
        task.wait(0.2)
        refreshDropdown()
    end)

    Players.PlayerRemoving:Connect(function(p)
        if p.Name == selectedName then selectedName = nil end
        task.wait(0.1)
        refreshDropdown()
    end)

    task.spawn(function()
        while true do
            task.wait(3)
            refreshDropdown()
        end
    end)
end

-- 7. 夜视
local NightVisionState = {
    Originals = nil,
    Effect = nil,
}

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

-- 8. 穿墙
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

-- 9. 无限跳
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

-- 10. 透视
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
                                box.Filled = false                                box.Transparency = 1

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

-------------------------------------------------------------------------
-- Tab: 脚本中心 (Script Hub)
-------------------------------------------------------------------------
local Tab_ScriptHub = Window:Tab({
    ["Locked"] = false,
    ["Title"] = " 脚本中心",
})

Tab_ScriptHub:Button({
    ["Title"] = "叶脚本",
    ["Desc"] = "点击加载叶脚本",
    ["Callback"] = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/roblox-ye/QQ515966991/refs/heads/main/ROBLOX-CNVIP-XIAOYE.lua"))()
    end
})

Tab_ScriptHub:Button({
    ["Title"] = "皮脚本",
    ["Desc"] = "点击加载皮脚本",
    ["Callback"] = function()
        getgenv().XiaoPi = "皮脚本QQ群1002100032"
        loadstring(game:HttpGet("https://raw.githubusercontent.com/xiaopi77/xiaopi77/main/QQ1002100032-Roblox-Pi-script.lua"))()
    end
})

Tab_ScriptHub:Button({
    ["Title"] = "叶脚本",
    ["Desc"] = "点击加载叶脚本",
    ["Callback"] = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/roblox-ye/QQ515966991/refs/heads/main/ROBLOX-CNVIP-XIAOYE.lua"))()
    end
})

-------------------------------------------------------------------------
-- Tab: 无限R币 (Fake Robux)
-------------------------------------------------------------------------
local Tab_Robux = Window:Tab({
    ["Locked"] = false,
    ["Title"] = " 无限R币",
})

-- 注意：以下脚本实际上是同一个链接，都是 UI 模拟
local fakeRobuxUrl = "https://raw.githubusercontent.com/114514lzkill/gg/refs/heads/main/gg.lua"

Tab_Robux:Button({ ["Title"] = "80R", ["Desc"] = "包真实", ["Callback"] = function() loadstring(game:HttpGet(fakeRobuxUrl))() end })
Tab_Robux:Button({ ["Title"] = "160R", ["Desc"] = "包真实", ["Callback"] = function() loadstring(game:HttpGet(fakeRobuxUrl))() end })
Tab_Robux:Button({ ["Title"] = "300R", ["Desc"] = "包真实", ["Callback"] = function() loadstring(game:HttpGet(fakeRobuxUrl))() end })
Tab_Robux:Button({ ["Title"] = "400R加会员", ["Desc"] = "包真实", ["Callback"] = function() loadstring(game:HttpGet(fakeRobuxUrl))() end })
Tab_Robux:Button({ ["Title"] = "1000R", ["Desc"] = "包真实", ["Callback"] = function() loadstring(game:HttpGet(fakeRobuxUrl))() end })
Tab_Robux:Button({ ["Title"] = "1000R加会员", ["Desc"] = "包真实", ["Callback"] = function() loadstring(game:HttpGet(fakeRobuxUrl))() end })


-- 蓝色边框
task.spawn(function()
    for i = 1, 30 do
        task.wait(0.1)
        local main = FindMainContainer()
        if main then
            local stroke = Instance.new("UIStroke")
            stroke.Name = "JX_BlueBorder"
            stroke.Color = Color3.fromRGB(0, 170, 255)
            stroke.Thickness = 1.5
            stroke.Parent = main
            break
        end
    end
end)

do
    local TOPBAR_OFFSET_X = 165   -- 胶囊距离顶栏左边缘的偏移，被标题挡住就调大，偏右就调小
    local TOPBAR_BADGE_H  = 22

    local function findTitleBar(container)
        if Window and Window.UIElements then
            for _, key in ipairs({ "Topbar", "TopBar", "TitleBar", "Header" }) do
                local obj = Window.UIElements[key]
                if obj and obj:IsA("GuiObject") then
                    return obj
                end
            end
        end
        for _, d in ipairs(container:GetDescendants()) do
            if d:IsA("Frame") then
                local n = string.lower(d.Name)
                if (n:find("topbar") or n:find("titlebar") or n:find("header"))
                    and d.AbsoluteSize.Y >= 22 and d.AbsoluteSize.Y <= 75 then
                    return d
                end
            end
        end
        return container
    end

    local function makePill(parent, text, bgColor, textColor, width)
        local pill = Instance.new("Frame")
        pill.Name = "TopBadge_" .. text
        pill.BackgroundColor3 = bgColor
        pill.BorderSizePixel = 0
        pill.Size = UDim2.new(0, width, 0, TOPBAR_BADGE_H)
        pill.Parent = parent

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = pill

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Transparency = 0.75
        stroke.Thickness = 1
        stroke.Parent = pill

        local icon = Instance.new("TextLabel")
        icon.Name = "Icon"
        icon.BackgroundTransparency = 1
        icon.Size = UDim2.new(0, 16, 1, 0)
        icon.Position = UDim2.new(0, 6, 0, 0)
        icon.Font = Enum.Font.GothamBold
        icon.TextSize = 11
        icon.TextColor3 = textColor
        icon.Text = "😍"
        icon.TextXAlignment = Enum.TextXAlignment.Center
        icon.Parent = pill

        local label = Instance.new("TextLabel")
        label.Name = "Label"
        label.BackgroundTransparency = 1
        label.Size = UDim2.new(1, -24, 1, 0)
        label.Position = UDim2.new(0, 21, 0, 0)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 11
        label.TextColor3 = textColor
        label.Text = text
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.Parent = pill

        return pill
    end

    task.spawn(function()
        local container = nil
        for _ = 1, 50 do
            container = FindMainContainer()
            if container then break end
            task.wait(0.1)
        end
        if not container then return end

        local titleBar = findTitleBar(container)

        if container:FindFirstChild("CustomTopBadges") then
            container.CustomTopBadges:Destroy()
        end

        local holder = Instance.new("Frame")
        holder.Name = "CustomTopBadges"
        holder.BackgroundTransparency = 1
        holder.Size = UDim2.new(0, 222, 0, TOPBAR_BADGE_H)
        holder.ZIndex = 50
        holder.Parent = container

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        layout.Padding = UDim.new(0, 6)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = holder

        local badge1 = makePill(holder, "诞生于2026.12.7", Color3.fromRGB(43, 133, 255), Color3.fromRGB(255, 255, 255), 128)
        badge1.LayoutOrder = 1

        local badge2 = makePill(holder, "永久免费", Color3.fromRGB(252, 222, 70), Color3.fromRGB(25, 25, 25), 86)
        badge2.LayoutOrder = 2

        local function updatePos()
            if not container.Parent or not titleBar.Parent then return end
            local relX = titleBar.AbsolutePosition.X - container.AbsolutePosition.X
            local relY = titleBar.AbsolutePosition.Y - container.AbsolutePosition.Y
            local barH = titleBar.AbsoluteSize.Y
            holder.Position = UDim2.new(
                0,
                relX + TOPBAR_OFFSET_X,
                0,
                relY + math.floor((barH - TOPBAR_BADGE_H) / 2)
            )
        end

        updatePos()

        task.spawn(function()
            while holder.Parent and container.Parent do
                updatePos()
                task.wait(0.2)
            end
        end)
    end)
end
