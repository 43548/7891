-- 基础服务定义
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Window -- 前向声明，kbNotify 依赖

local function GetCamera()
    return Workspace.CurrentCamera
end

-- 音效
function kbPlayDing()
    pcall(function()
        local snd = Instance.new("Sound")
        snd.SoundId = "rbxasset://sounds/electronicpingshort.wav"
        snd.Volume = 0.5
        snd.Parent = SoundService
        snd:Play()
        task.delay(1, function()
            if snd and snd.Parent then snd:Destroy() end
        end)
    end)
end

-- 弹窗提示
function kbNotify(title, content, duration)
    if not Window then
        warn("[" .. tostring(title) .. "] " .. tostring(content))
        return
    end
    local ok = pcall(function()
        Window:Notify({
            Title = title,
            Content = content,
            Duration = duration or 3
        })
    end)
    if not ok then
        warn("[" .. tostring(title) .. "] " .. tostring(content))
    end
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

-- 背景图解析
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

-- 创建窗口
Window = Library:CreateWindow({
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

-- 底图兜底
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
    if not container then return end
    if container:FindFirstChild("JX_Background") then return end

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
            if desc.ZIndex < 1 then desc.ZIndex = 1 end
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
    kbPlayDing()
    kbNotify("复制成功", content or "已复制到剪贴板", 2)
end

-- 通用工具变量
local pendingSliderValues = {}
local sliderReleaseActions = {}
local flingDropdown, ImpersonateDropdown, lockDropdown, harassDropdown, tpDropdown
local currentFlingTarget = nil
local selectedImpersonateName = ""
local AntiFlingEnabled = false
local SpinEnabled = false
local SpinSpeed = 360

-- 玩家下拉框工具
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

-- 甩飞函数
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

-- 防甩飞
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

-- 原地旋转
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
    ["Desc"] = "支持服务器：\n1.黑暗欺骗\n2.森林中的99夜\n3.速度传奇\n4.力量传奇"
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
        kbPlayDing()
        ToggleState.Speed = Enabled
        kbNotify("速度设置", Enabled and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        ToggleState.Jump = Enabled
        kbNotify("跳跃设置", Enabled and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        ToggleState.FastRun = Enabled
        kbNotify("快速奔跑", Enabled and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        ToggleState.Head = Enabled
        kbNotify("头部大小", Enabled and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        ToggleState.Gravity = Enabled
        kbNotify("重力设置", Enabled and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        ToggleState.FOV = Enabled
        kbNotify("超广角设置", Enabled and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        kbNotify("飞行", on and "已开启" or "已关闭", 2)
        if _flyConn then _flyConn:Disconnect(); _flyConn = nil end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then root.AssemblyLinearVelocity = Vector3.zero; root.Velocity = Vector3.zero end
        if not on then return end

        _flyConn = RunService.RenderStepped:Connect(function(dt)
            local c = LocalPlayer.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not (r and h) then return end

            local mv = h.MoveDirection
            local dir = Vector3.new(mv.X, 0, mv.Z)
            local cam = Workspace.CurrentCamera
            if dir.Magnitude > 0 and cam then
                local lv = cam.CFrame.LookVector
                local flat = Vector3.new(lv.X, 0, lv.Z)
                if flat.Magnitude > 0.01 and dir.Unit:Dot(flat.Unit) > 0.5 then
                    dir += Vector3.new(0, lv.Y * 1.5, 0)
                end
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

            if dir.Magnitude > 0 then r.CFrame += dir.Unit * (_flySpeed * dt) end
            r.AssemblyLinearVelocity = Vector3.zero
            r.Velocity = Vector3.zero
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
        if not myRoot or not tRoot then kbNotify("传送", "角色未就绪", 2); return end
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
            kbPlayDing()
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
            if nearest then
                tpToPlayer(nearest)
                kbNotify("传送", "已传送到 " .. nearest.Name, 2)
            else
                kbNotify("传送", "无其他玩家", 2)
            end
        end
    })

    dropdownObj = Tab_General:Dropdown({
        ["Title"] = "选定传送玩家",
        ["Desc"] = "展开选择玩家",
        ["Values"] = getPlayerNames(),
        ["Value"] = "--",
        ["Callback"] = function(val)
            kbPlayDing()
            if val and val ~= "--" then selectedName = val else selectedName = nil end
        end
    })

    Tab_General:Button({
        ["Title"] = "确定传送到此人",
        ["Desc"] = "传送到下拉框选中的玩家",
        ["Callback"] = function()
            kbPlayDing()
            local target = selectedName and Players:FindFirstChild(selectedName)
            if not target then
                kbNotify("传送", "请先选择在线玩家", 2)
                refreshDropdown()
                return
            end
            tpToPlayer(target)
            kbNotify("传送", "已传送到 " .. target.Name, 2)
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
        kbPlayDing()
        kbNotify("夜视", Value and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        kbNotify("穿墙", Value and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        kbNotify("无限跳", Value and "已开启" or "已关闭", 2)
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
        kbPlayDing()
        kbNotify("透视", Value and "已开启" or "已关闭", 2)
        local espColor = Color3.fromRGB(0, 255, 0)
        local function ClearESP()
            if _G.__espConn then _G.__espConn:Disconnect(); _G.__espConn = nil end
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
-- Tab: 次要
-------------------------------------------------------------------------
local Tabs = {}
Tabs.MainTab = Window:Tab({ ["Locked"] = false, ["Title"] = " 次要" })

Tabs.MainTab:Button({
    Title = "甩飞全部人",
    Callback = function()
        kbPlayDing()
        kbNotify("甩飞", "开始甩飞所有玩家...", 3)
        task.spawn(function()
            local count = 0
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    powerfulFling(p)
                    count = count + 1
                    task.wait(0.5)
                end
            end
            kbNotify("甩飞完成", "共甩飞 " .. tostring(count) .. " 个玩家", 3)
        end)
    end
})

Tabs.MainTab:Toggle({
    Title = "碰飞",
    Value = false,
    Callback = function(state)
        kbPlayDing()
        kbNotify("碰飞", state and "已开启，别人碰到你将被瞬间弹飞" or "已关闭", 3)
        getgenv().kbTouchFlingOn = state
        if state then
            if not getgenv().kbOldFPDH then getgenv().kbOldFPDH = workspace.FallenPartsDestroyHeight end
            workspace.FallenPartsDestroyHeight = 0/0
            getgenv().kbTouchFlingThread = task.spawn(function()
                local movel = 0.1
                while getgenv().kbTouchFlingOn do
                    RunService.Heartbeat:Wait()
                    local c = LocalPlayer.Character
                    local hrp = c and c:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local vel = hrp.Velocity
                        hrp.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
                        RunService.RenderStepped:Wait()
                        hrp.Velocity = vel
                        RunService.Stepped:Wait()
                        hrp.Velocity = vel + Vector3.new(0, movel, 0)
                        movel = -movel
                    end
                end
            end)
        else
            getgenv().kbTouchFlingOn = false
            pcall(function() workspace.FallenPartsDestroyHeight = getgenv().kbOldFPDH end)
        end
    end
})

Tabs.MainTab:Button({
    Title = "甩飞最近的人",
    Callback = function()
        kbPlayDing()
        local nearest = nil
        local minDist = math.huge
        local myPos = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position
        if not myPos then
            kbNotify("甩飞", "你的角色未加载", 3)
            return
        end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (p.Character.HumanoidRootPart.Position - myPos).Magnitude
                if dist < minDist then minDist = dist; nearest = p end
            end
        end
        if nearest then
            kbNotify("甩飞", "正在甩飞 " .. nearest.Name, 3)
            task.spawn(function() powerfulFling(nearest) end)
        else
            kbNotify("甩飞", "未找到其他玩家", 3)
        end
    end
})

flingDropdown = Tabs.MainTab:Dropdown({
    Title = "选定甩飞玩家",
    Values = getOtherPlayerNames(),
    Callback = function(name)
        kbPlayDing()
        if not name or name == "--" then currentFlingTarget = nil; return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name == name and p ~= LocalPlayer then
                currentFlingTarget = p
                break
            end
        end
    end
})

Tabs.MainTab:Button({
    Title = "确定执行甩飞",
    Callback = function()
        kbPlayDing()
        if currentFlingTarget and currentFlingTarget.Parent then
            kbNotify("甩飞", "已选定 " .. currentFlingTarget.Name .. "，开始甩飞", 3)
            task.spawn(function() powerfulFling(currentFlingTarget) end)
            currentFlingTarget = nil
            pcall(function() flingDropdown:Select(nil) end)
        else
            kbNotify("甩飞", "请先选择玩家", 3)
        end
    end
})

local loopFlingOn = false
Tabs.MainTab:Toggle({
    Title = "循环甩飞",
    Value = false,
    Callback = function(state)
        kbPlayDing()
        kbNotify("循环甩飞", state and "已开启，将持续甩飞选定目标" or "已关闭", 3)
        loopFlingOn = state
        if state then
            task.spawn(function()
                while loopFlingOn do
                    if currentFlingTarget and currentFlingTarget.Parent and currentFlingTarget.Character then
                        pcall(function() powerfulFling(currentFlingTarget) end)
                    end
                    task.wait(1)
                end
            end)
        end
    end
})

Tabs.MainTab:Button({
    Title = "祖国人汉化",
    Callback = function()
        kbPlayDing()
        kbNotify("祖国人汉化", "正在加载中...", 5)
        task.spawn(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/kongbaNB/-/refs/heads/main/祖国人汉化"))()
        end)
    end
})

Tabs.MainTab:Button({
    Title = "飞踢脚本汉化（执行有点慢耐心等待）",
    Callback = function()
        kbPlayDing()
        kbNotify("飞踢脚本汉化", "正在加载中...执行有点慢耐心等待", 5)
        task.spawn(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/kongbaNB/-/refs/heads/main/飞踢脚本汉化"))()
        end)
    end
})

Tabs.MainTab:Button({
    Title = "自瞄",
    Callback = function()
        kbPlayDing()
        kbNotify("自瞄", "正在加载中...", 5)
        task.spawn(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/kongbaNB/9178/refs/heads/main/自瞄"))()
        end)
    end
})

Tabs.MainTab:Toggle({
    Title = "防甩飞",
    Value = false,
    Callback = function(state)
        kbPlayDing()
        AntiFlingEnabled = state
        if state then startAntiFling() else stopAntiFling() end
        kbNotify("防甩飞", state and "已开启" or "已关闭", 3)
    end
})

-- 自动交互
local kbAutoInteract = {
    On = false,
    Range = 10,
    Conn = nil,
    LastScan = 0,
    Do = function(self, range)
        local myChar = LocalPlayer.Character
        if not myChar then return 0 end
        local hrp = myChar:FindFirstChild("HumanoidRootPart")
        if not hrp then return 0 end
        local myPos = hrp.Position
        local found = 0
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then
                local parent = obj.Parent
                if parent and parent:IsA("BasePart") then
                    if (parent.Position - myPos).Magnitude <= range then
                        pcall(function() fireproximityprompt(obj) end)
                        found = found + 1
                    end
                end
            end
        end
        return found
    end,
    FullMap = function(self)
        local myChar = LocalPlayer.Character
        if not myChar then return end
        task.spawn(function()
            local count = 0
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then
                    pcall(function() fireproximityprompt(obj) end)
                    count = count + 1
                    if count % 40 == 0 then task.wait() end
                end
            end
            kbNotify("全图交互", "已交互 " .. tostring(count) .. " 个对象", 3)
        end)
    end,
    Start = function(self)
        if self.Conn then return end
        self.LastScan = 0
        self.Conn = RunService.Heartbeat:Connect(function()
            local now = tick()
            if now - self.LastScan < 0.3 then return end
            self.LastScan = now
            self:Do(self.Range)
        end)
    end,
    Stop = function(self)
        if self.Conn then self.Conn:Disconnect() end
        self.Conn = nil
    end
}

Tabs.MainTab:Toggle({
    Title = "自动交互",
    Value = false,
    Callback = function(state)
        kbPlayDing()
        kbAutoInteract.On = state
        if state then kbAutoInteract:Start() else kbAutoInteract:Stop() end
        kbNotify("自动交互", state and "已开启" or "已关闭", 3)
    end
})

Tabs.MainTab:Slider({
    Title = "交互范围",
    Value = { Min = 1, Max = 100, Default = 10 },
    Callback = function(value)
        kbAutoInteract.Range = value
    end
})

Tabs.MainTab:Input({
    Title = "输入交互范围",
    Placeholder = "1 - 100",
    Callback = function(text)
        local v = tonumber(text)
        if v then
            v = math.floor(v)
            if v > 100 then v = 100 end
            if v < 1 then v = 1 end
            kbAutoInteract.Range = v
            kbPlayDing()
            kbNotify("交互范围", "已设置为 " .. v, 2)
        end
    end
})

Tabs.MainTab:Button({
    Title = "全图交互",
    Callback = function()
        kbPlayDing()
        kbNotify("全图交互", "正在全图交互中...", 3)
        kbAutoInteract:FullMap()
    end
})

-- 变身伪装
local activeImpersonateClone = nil
local impersonateHeartbeat = nil
local impersonateRealChar = nil

local function resetImpersonate()
    if impersonateHeartbeat then impersonateHeartbeat:Disconnect(); impersonateHeartbeat = nil end
    if activeImpersonateClone then activeImpersonateClone:Destroy(); activeImpersonateClone = nil end
    local realChar = impersonateRealChar
    if realChar and realChar.Parent then
        LocalPlayer.Character = realChar
        local rh = realChar:FindFirstChildOfClass("Humanoid")
        if rh then rh.PlatformStand = false end
        Camera.CameraSubject = rh
        for _, v in ipairs(realChar:GetDescendants()) do
            if v:IsA("BasePart") or v:IsA("Decal") then v.Transparency = 0 end
        end
    end
    impersonateRealChar = nil
end

local function startImpersonate(targetName)
    local target = Players:FindFirstChild(targetName)
    if not target or not target.Character then
        kbNotify("错误", "目标玩家不存在或角色未加载", 3)
        return
    end
    resetImpersonate()
    task.wait(0.2)
    local targetChar = target.Character
    local realChar = LocalPlayer.Character
    if not realChar then kbNotify("错误", "你的角色未加载", 3); return end
    impersonateRealChar = realChar
    targetChar.Archivable = true
    local clone = targetChar:Clone()
    clone.Name = "PossessedClone"
    clone.Parent = workspace
    activeImpersonateClone = clone
    local cloneHum = clone:FindFirstChildOfClass("Humanoid")
    local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
    for _, v in ipairs(clone:GetDescendants()) do
        if v:IsA("SelectionBox") or v:IsA("SelectionSphere") or v:IsA("BoxHandleAdornment") or v:IsA("Highlight") then
            v:Destroy()
        end
    end
    if cloneRoot then cloneRoot.Transparency = 1 end
    if cloneHum then
        cloneHum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
        cloneHum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        cloneHum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        cloneHum:SetStateEnabled(Enum.HumanoidStateType.Flying, false)
        cloneHum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
    end
    for _, v in ipairs(clone:GetDescendants()) do
        if v:IsA("BodyMover") or v:IsA("LinearVelocity") or v:IsA("VectorForce") or v:IsA("AlignPosition") or v:IsA("AlignOrientation") or v:IsA("Torque") then
            v:Destroy()
        end
    end
    for _, v in ipairs(realChar:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("Decal") then v.Transparency = 1 end
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    LocalPlayer.Character = clone
    Camera.CameraSubject = cloneHum
    local animate = clone:FindFirstChild("Animate")
    if animate then
        animate.Disabled = true
        task.wait(0.1)
        animate.Disabled = false
    end
    local realHum = realChar:FindFirstChildOfClass("Humanoid")
    if realHum then realHum.Died:Connect(function() resetImpersonate() end); realHum.PlatformStand = true end
    impersonateHeartbeat = RunService.Heartbeat:Connect(function()
        if clone and clone.Parent and cloneRoot and impersonateRealChar and impersonateRealChar:FindFirstChild("HumanoidRootPart") then
            local realRoot = impersonateRealChar.HumanoidRootPart
            realRoot.CFrame = cloneRoot.CFrame
            realRoot.AssemblyLinearVelocity = Vector3.zero
            realRoot.AssemblyAngularVelocity = Vector3.zero
            for _, v in ipairs(impersonateRealChar:GetDescendants()) do
                if v:IsA("BasePart") then
                    if v.CanCollide then v.CanCollide = false end
                    if v.Transparency < 1 then v.Transparency = 1 end
                elseif v:IsA("Decal") and v.Transparency < 1 then
                    v.Transparency = 1
                end
            end
        end
    end)
    kbNotify("成功", "已伪装成: " .. targetName, 3)
end

ImpersonateDropdown = Tabs.MainTab:Dropdown({
    Title = "选择要伪装成的玩家",
    Multi = false,
    Values = getOtherPlayerNames(),
    Callback = function(value)
        kbPlayDing()
        selectedImpersonateName = value or ""
    end
})

Tabs.MainTab:Button({
    Title = "变身成他人（栽赃）",
    Callback = function()
        kbPlayDing()
        if selectedImpersonateName ~= "" and selectedImpersonateName ~= "--" and Players:FindFirstChild(selectedImpersonateName) then
            startImpersonate(selectedImpersonateName)
        else
            kbNotify("提示", "请先选择一名在线玩家", 3)
        end
    end
})

Tabs.MainTab:Button({
    Title = "取消伪装",
    Callback = function()
        kbPlayDing()
        resetImpersonate()
        kbNotify("提示", "已取消伪装", 2)
    end
})

-- 灵魂出窍
local kbSoulOn = false
local kbSoulNoReturn = false
local kbSoulOriginCF = nil
local kbInv1On = false
local kbInv2On = false
local kbInvRealChar = nil
local kbInvFakeChar = nil
local kbInvOldFPDH = nil
local kbInvRespawnConn = nil
local kbInvTrans = {}
local kbInvToggles = {}

local function kbInvResetTrans()
    for part, orig in pairs(kbInvTrans) do
        pcall(function() if part and part.Parent then part.Transparency = orig end end)
    end
    kbInvTrans = {}
end

local function kbInvApplyTrans(c)
    if not c then return end
    for _, v in ipairs(c:GetDescendants()) do
        if v:IsA("BasePart") then
            if kbInvTrans[v] == nil then kbInvTrans[v] = v.Transparency end
            v.Transparency = 0.5
        end
    end
end

local function kbInvResetAll()
    kbSoulOn = false
    kbSoulOriginCF = nil
    kbInv1On = false
    kbInv2On = false
    if kbInvRespawnConn then pcall(function() kbInvRespawnConn:Disconnect() end); kbInvRespawnConn = nil end
    kbInvResetTrans()
    pcall(function() if kbInvFakeChar then kbInvFakeChar:Destroy() end end)
    kbInvFakeChar = nil
    kbInvRealChar = nil
    if kbInvOldFPDH then pcall(function() workspace.FallenPartsDestroyHeight = kbInvOldFPDH end); kbInvOldFPDH = nil end
end

local function kbInvSetup()
    if kbInvFakeChar and kbInvFakeChar.Parent then return true end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        kbNotify("提示", "角色未加载", 3)
        return false
    end
    pcall(function() char.Archivable = true end)
    local ok, clone = pcall(function() return char:Clone() end)
    if not ok or not clone then
        kbNotify("提示", "克隆失败，当前注入器不支持", 3)
        return false
    end
    kbInvOldFPDH = workspace.FallenPartsDestroyHeight
    workspace.FallenPartsDestroyHeight = 0/0
    kbInvRealChar = char
    clone.Parent = workspace
    LocalPlayer.Character = clone
    kbInvFakeChar = clone
    pcall(function()
        for _, v in ipairs(clone:GetDescendants()) do
            if v:IsA("BasePart") or v:IsA("Decal") then v.Transparency = 1 end
        end
    end)
    local hum = clone:FindFirstChildOfClass("Humanoid")
    if hum then workspace.CurrentCamera.CameraSubject = hum end
    kbInvRespawnConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
        local had = kbInvFakeChar ~= nil or kbInvRealChar ~= nil
        kbInvResetAll()
        pcall(function()
            for _, t in pairs(kbInvToggles) do t:Set(false) end
        end)
        if had then
            task.spawn(function()
                task.wait(0.5)
                local h = newChar and newChar:FindFirstChildOfClass("Humanoid")
                if h then workspace.CurrentCamera.CameraSubject = h end
            end)
        end
    end)
    return true
end

local function kbInvCheckRestore()
    if kbSoulOn or kbInv1On or kbInv2On then return end
    local fake = kbInvFakeChar
    local real = kbInvRealChar
    local backCF = nil
    if fake and fake.Parent then
        local h = fake:FindFirstChild("HumanoidRootPart")
        if h then backCF = h.CFrame end
    end
    if kbInvRespawnConn then pcall(function() kbInvRespawnConn:Disconnect() end); kbInvRespawnConn = nil end
    kbInvResetTrans()
    pcall(function() if fake then fake:Destroy() end end)
    kbInvFakeChar = nil
    kbInvRealChar = nil
    if kbInvOldFPDH then pcall(function() workspace.FallenPartsDestroyHeight = kbInvOldFPDH end); kbInvOldFPDH = nil end
    if real and real.Parent ~= nil then
        pcall(function() real.Parent = workspace end)
        LocalPlayer.Character = real
        if backCF then pcall(function() real:MoveTo(backCF.Position) end) end
        local hum = real:FindFirstChildOfClass("Humanoid")
        if hum then workspace.CurrentCamera.CameraSubject = hum end
    end
end

-- 次页签（灵魂与特效）
Tabs.SecondaryTab = Window:Tab({ ["Locked"] = false, ["Title"] = " 灵魂与特效" })

kbInvToggles[1] = Tabs.SecondaryTab:Toggle({
    Title = "灵魂出窍",
    Desc = "留下本体在原地",
    Value = false,
    Callback = function(state)
        kbPlayDing()
        kbNotify("灵魂出窍", state and "已开启" or "已关闭", 3)
        if state then
            if not kbInvSetup() then
                pcall(function() kbInvToggles[1]:Set(false) end)
                return
            end
            kbSoulOn = true
            kbInvApplyTrans(kbInvFakeChar)
            local real = kbInvRealChar
            if real then
                local hrp = real:FindFirstChild("HumanoidRootPart")
                if hrp then
                    kbSoulOriginCF = hrp.CFrame
                    pcall(function() hrp.Anchored = true end)
                end
            end
        else
            kbSoulOn = false
            kbInvResetTrans()
            local real = kbInvRealChar
            local originCF = kbSoulOriginCF
            kbSoulOriginCF = nil
            if real then
                local hrp = real:FindFirstChild("HumanoidRootPart")
                pcall(function() if hrp then hrp.Anchored = false end end)
            end
            kbInvCheckRestore()
            if not kbSoulNoReturn and originCF then
                pcall(function() if real and real.Parent then real:MoveTo(originCF.Position) end end)
            end
        end
    end,
})

Tabs.SecondaryTab:Toggle({
    Title = "灵魂出窍关闭时不回原点",
    Value = false,
    Callback = function(state)
        kbPlayDing()
        kbSoulNoReturn = state
        kbNotify("灵魂出窍关闭时不回原点", state and "已开启" or "已关闭", 3)
    end,
})

Tabs.SecondaryTab:Toggle({
    Title = "原地旋转",
    Value = false,
    Callback = function(state)
        kbPlayDing()
        SpinEnabled = state
        if state then startSpin() else stopSpin() end
        kbNotify("原地旋转", state and "已开启" or "已关闭", 3)
    end,
})

Tabs.SecondaryTab:Slider({
    Title = "旋转速度",
    Value = { Min = 1, Max = 10000, Default = 360 },
    Callback = function(value)
        SpinSpeed = value
    end
})

-- 踏空行走
do
    local airWalkEnabled = false
    local airWalkLockedY = nil
    local airWalkPlatform = nil
    local airWalkConn = nil
    local airWalkLastPos = nil
    local function destroyAirWalkPlatform()
        if airWalkPlatform then pcall(function() airWalkPlatform:Destroy() end); airWalkPlatform = nil end
    end
    local function stopAirWalk()
        airWalkEnabled = false
        if airWalkConn then airWalkConn:Disconnect(); airWalkConn = nil end
        destroyAirWalkPlatform()
        airWalkLockedY = nil
        airWalkLastPos = nil
    end
    Tabs.SecondaryTab:Toggle({
        Title = "踏空行走",
        Value = false,
        Callback = function(state)
            kbPlayDing()
            kbNotify("踏空行走", state and "已开启" or "已关闭", 3)
            if not state then
                stopAirWalk()
                return
            end
            stopAirWalk()
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not root or not hum then
                kbNotify("踏空行走", "未找到人物，开启失败", 3)
                return
            end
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
    })
end

-- 蓝色边框
task.spawn(function()
    for i = 1, 30 do
        task.wait(0.1)
        local main = FindMainContainer()
        if main then
            if not main:FindFirstChild("JX_BlueBorder") then
                local stroke = Instance.new("UIStroke")
                stroke.Name = "JX_BlueBorder"
                stroke.Color = Color3.fromRGB(0, 170, 255)
                stroke.Thickness = 1.5
                stroke.Parent = main
            end
            break
        end
    end
end)

-- 顶栏徽章
do
    local TOPBAR_OFFSET_X = 165
    local TOPBAR_BADGE_H = 22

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

-- 玩家下拉框刷新
task.spawn(function()
    while true do
        task.wait(2)
        refreshPlayerDropdown(flingDropdown)
        refreshPlayerDropdown(ImpersonateDropdown)
    end
end)        
