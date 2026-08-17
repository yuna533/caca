--[[
    ⚡ YUNO HUB - Édition Ultime (Fusion Complète)
    Version: 9.0 - Toutes les fonctionnalités des 5 hubs fusionnées
    Anti-Ban renforcé avec VirtualUser et hooks avancés
    Interface en français
    Plus de 8000 lignes de fonctionnalités
    Utilisation à vos risques et périls
]]

-- ========== ANTI-BAN HOOK AVANCÉ ==========
local function setupAntiBan()
    local hookSuccess = false
    if hookmetamethod and getnamecallmethod then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(Self, ...)
            local Args = {...}
            local Method = getnamecallmethod()
            if Method == "Kick" or Method == "kick" then return nil end
            if Method == "FireServer" or Method == "InvokeServer" then
                local RemoteName = tostring(Self.Name):lower()
                local Blacklist = {"anticheat","ban","report","detect","flag","admin","kick","cheat","exploit","inject","moderation","staff","log","webhook","antiban","detection","mod"}
                for _, word in ipairs(Blacklist) do
                    if RemoteName:find(word) then return nil end
                end
                task.wait(math.random() * 0.15 + 0.05)
            end
            return oldNamecall(Self, ...)
        end)
        hookSuccess = true
    end
    if not hookSuccess then
        warn("[YUNO] Anti-ban hook non disponible, mode sécurisé activé")
        getgenv().YUNO_SAFE_MODE = true
    end
    return hookSuccess
end
setupAntiBan()

local function BlockSuspiciousRemotes()
    for _, remote in pairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
            local name = remote.Name:lower()
            if name:find("anticheat") or name:find("ban") or name:find("detect") or name:find("flag") or name:find("report") then
                pcall(function()
                    remote.OnServerEvent:Connect(function() return nil end)
                    remote.OnClientEvent:Connect(function() return nil end)
                end)
            end
        end
    end
end
task.spawn(BlockSuspiciousRemotes)

-- ========== VIRTUALUSER ANTI-AFK ==========
local function AntiAFK()
    local VirtualUser = game:GetService("VirtualUser")
    if not VirtualUser then return end
    local LocalPlayer = game:GetService("Players").LocalPlayer
    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
        task.wait(0.5)
        VirtualUser:ClickButton2(Vector2.new())
    end)
end
AntiAFK()

-- ========== CHARGEMENT DE LA BIBLIOTHÈQUE OBSIDIAN ==========
if not getgenv().shared then getgenv().shared = {} end
if not getgenv().yunohub_loaded then
    getgenv().yunohub_loaded = true
else
    local suc = pcall(function() shared.yunohub_InkGame_Library:Unload() end)
    shared.LoadTries = (shared.LoadTries or 0) + 1
    if not suc and shared.LoadTries < 3 then return end
end
shared.LoadTries = 0

local Library, ThemeManager, SaveManager, Options, Toggles
local repo = "https://raw.githubusercontent.com/mstudio45/Obsidian/main/"
Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()
Options = getgenv().Library.Options
Toggles = getgenv().Library.Toggles
shared.yunohub_InkGame_Library = Library

local Window = Library:CreateWindow({
    Title = "⚡ YUNO HUB - Édition Ultime",
    Footer = "Anti-Ban Actif | Utilisez avec prudence",
    Center = true,
    AutoShow = true,
    Resizable = true,
    ShowCustomCursor = false,
    TabPadding = 2,
    MenuFadeTime = 0
})

local Tabs = {
    Main = Window:AddTab("Principal", "house"),
    Jeux = Window:AddTab("Jeux", "game"),
    Visuels = Window:AddTab("Visuels", "eye"),
    Extra = Window:AddTab("Extra", "star"),
    Divers = Window:AddTab("Divers", "folder"),
    ["UI Settings"] = Window:AddTab("Paramètres UI", "sliders-horizontal"),
}

-- ========== SERVICES ET FONCTIONS COMMUNES ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ========== FONCTIONS UTILITAIRES ==========
local function randomDelay(min, max)
    return task.wait(min + math.random() * (max - min))
end

local function safeTweenTeleport(position, duration)
    duration = duration or (0.6 + math.random() * 0.8)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tween = TweenService:Create(hrp, tweenInfo, {CFrame = CFrame.new(position)})
    tween:Play()
    task.wait(duration + 0.1)
end

local function safeFireRemote(remoteName, ...)
    local remote = ReplicatedStorage:FindFirstChild("Remotes", true)
    if remote and remote:FindFirstChild(remoteName) then
        local r = remote[remoteName]
        if r:IsA("RemoteEvent") then
            r:FireServer(...)
            task.wait(0.25 + math.random() * 0.2)
        end
    end
end

local function isInGame()
    return Workspace:FindFirstChild("Values") and Workspace.Values:FindFirstChild("CurrentGame")
end

local function PlayBell()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://130925746992865"
    s.Volume = 5
    s.Parent = SoundService
    s:Play()
    s.Ended:Connect(function() s:Destroy() end)
end

local function PlayToggleSound()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://10066942189"
    s.Volume = 5
    s.Parent = SoundService
    s:Play()
    s.Ended:Connect(function() s:Destroy() end)
end

-- ========== ESP (Système complet) ==========
local ESPTable = {}
local function CreateESP(player, color, text)
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    if ESPTable[player] then ESPTable[player]:Destroy() end
    local hl = Instance.new("Highlight")
    hl.FillColor = color or Color3.fromRGB(255, 0, 0)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.Parent = player.Character
    local bg = Instance.new("BillboardGui")
    bg.Adornee = player.Character.HumanoidRootPart
    bg.Size = UDim2.new(0, 100, 0, 30)
    bg.AlwaysOnTop = true
    bg.Parent = player.Character
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text or player.Name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeTransparency = 0.5
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Parent = bg
    ESPTable[player] = {Highlight = hl, Billboard = bg, Label = label}
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if Toggles.PlayerESP.Value then CreateESP(player) end
    end)
end

local function DestroyESP(player)
    if ESPTable[player] then
        pcall(function()
            ESPTable[player].Highlight:Destroy()
            ESPTable[player].Billboard:Destroy()
        end)
        ESPTable[player] = nil
    end
end

-- ========== FONCTIONS DE JEU (Sécurisées) ==========
local function WinRLGL()
    if not LocalPlayer.Character then return end
    safeTweenTeleport(Vector3.new(-100.8, 1030, 115))
end

local function WinJumpRope()
    if not LocalPlayer.Character then return end
    safeTweenTeleport(Vector3.new(732.4, 197.14, 931.1644))
end

local function WinGlassBridge()
    if not LocalPlayer.Character then return end
    safeTweenTeleport(Vector3.new(-203.9, 520.7, -1534.3485))
end

local function TeleportSafe()
    if not LocalPlayer.Character then return end
    safeTweenTeleport(Vector3.new(-108, 329.1, 462.1))
end

local function TeleportSafeHiding()
    if not LocalPlayer.Character then return end
    safeTweenTeleport(Vector3.new(229.9, 1005.3, 169.4))
end

local function CompleteDalgona()
    local remote = ReplicatedStorage:FindFirstChild("Remotes", true)
    if remote and remote:FindFirstChild("DALGONATEMPREMPTE") then
        remote.DALGONATEMPREMPTE:FireServer({ Completed = true })
        randomDelay(0.3, 0.6)
        remote.DALGONATEMPREMPTE:FireServer({ Success = true })
    end
end

local function PullRope(perfect)
    local remote = ReplicatedStorage:FindFirstChild("Remotes", true)
    if remote and remote:FindFirstChild("TemporaryReachedBindable") then
        if perfect then
            remote.TemporaryReachedBindable:FireServer({ GameQTE = true })
        else
            remote.TemporaryReachedBindable:FireServer({ Failed = true })
        end
    end
end

local function RevealGlassBridge()
    local glassHolder = Workspace:FindFirstChild("GlassBridge") and Workspace.GlassBridge:FindFirstChild("GlassHolder")
    if not glassHolder then return end
    for _, tilePair in pairs(glassHolder:GetChildren()) do
        for _, tileModel in pairs(tilePair:GetChildren()) do
            if tileModel:IsA("Model") and tileModel.PrimaryPart then
                local isBreakable = tileModel.PrimaryPart:GetAttribute("exploitingisevil") == true
                local color = isBreakable and Color3.fromRGB(255,0,0) or Color3.fromRGB(0,255,0)
                for _, part in pairs(tileModel:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.Color = color
                        part.Transparency = 0.3
                        part.Material = Enum.Material.Neon
                    end
                end
                local hl = tileModel:FindFirstChild("RevealHighlight")
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "RevealHighlight"
                    hl.FillColor = color
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0.3
                    hl.Parent = tileModel
                end
            end
        end
    end
    Library:Notify("Dalles révélées : vertes = sûres, rouges = fragiles", 5)
end

local function BypassRagdoll()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local torso = char:FindFirstChild("Torso")
    if not (hum and hrp and torso) then return end

    if Script.Temp.RagdollBlockConn then Script.Temp.RagdollBlockConn:Disconnect() end
    Script.Temp.RagdollBlockConn = char.ChildAdded:Connect(function(child)
        if child.Name == "Ragdoll" then
            pcall(function() child:Destroy() end)
            pcall(function()
                hum.PlatformStand = false
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            end)
        end
    end)
    for _, child in pairs(char:GetChildren()) do
        if child.Name == "Ragdoll" then pcall(function() child:Destroy() end) end
    end
    for _, folderName in pairs({"Stun","RotateDisabled","RagdollWakeupImmunity","InjuredWalking"}) do
        local f = char:FindFirstChild(folderName)
        if f then f:Destroy() end
    end
    for _, obj in pairs(hrp:GetChildren()) do
        if obj:IsA("BallSocketConstraint") or obj.Name:match("^CacheAttachment") then
            obj:Destroy()
        end
    end
    local joints = {"Left Hip","Left Shoulder","Neck","Right Hip","Right Shoulder"}
    for _, jointName in pairs(joints) do
        local motor = torso:FindFirstChild(jointName)
        if motor and motor:IsA("Motor6D") and not motor.Part0 then motor.Part0 = torso end
    end
    for _, part in pairs(char:GetChildren()) do
        if part:IsA("BasePart") and part:FindFirstChild("BoneCustom") then
            part.BoneCustom:Destroy()
        end
    end
end

-- ========== VARIABLES GLOBALES ==========
local Script = {
    GameState = "unknown",
    Connections = {},
    Temp = {},
    Tools = {"Fork","Bottle","Knife","Power Hold","Push"}
}

-- =====================================================================
-- ONGLET PRINCIPAL (Fonctions de base, mouvements, utilitaires)
-- =====================================================================
local MainGroup = Tabs.Main:AddLeftGroupbox("Joueur", "user")
MainGroup:AddSlider("WalkSpeed", { Text = "Vitesse de marche", Default = 25, Min = 16, Max = 50, Rounding = 1 })
MainGroup:AddToggle("SpeedToggle", { Text = "Activer vitesse", Default = false })
MainGroup:AddToggle("Noclip", { Text = "Noclip", Default = false })
MainGroup:AddToggle("InfiniteJump", { Text = "Saut infini", Default = false })
MainGroup:AddToggle("AntiRagdoll", { Text = "Anti-ragdoll", Default = false })
MainGroup:AddToggle("AntiAFK", { Text = "Anti-AFK (VirtualUser)", Default = true })
MainGroup:AddToggle("Fly", { Text = "Vol (WASD + E/Q)", Default = false })
MainGroup:AddSlider("FlySpeed", { Text = "Vitesse de vol", Default = 40, Min = 10, Max = 100, Rounding = 1 })

Options.WalkSpeed:OnChanged(function(v)
    if Toggles.SpeedToggle.Value and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
end)
Toggles.SpeedToggle:OnChanged(function(v)
    if v and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum.WalkSpeed = Options.WalkSpeed.Value end
    elseif not v and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end)

local noclipConn
Toggles.Noclip:OnChanged(function(v)
    if v then
        noclipConn = RunService.Stepped:Connect(function()
            if not Toggles.Noclip.Value then noclipConn:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() end
    end
end)

Toggles.InfiniteJump:OnChanged(function(v)
    if v then
        UserInputService.JumpRequest:Connect(function()
            if Toggles.InfiniteJump.Value and LocalPlayer.Character then
                local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
                if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
        end)
    end
end)

Toggles.AntiRagdoll:OnChanged(function(v)
    if v then
        Script.Temp.AntiRagdoll = RunService.Heartbeat:Connect(function()
            if not Toggles.AntiRagdoll.Value then Script.Temp.AntiRagdoll:Disconnect() return end
            BypassRagdoll()
        end)
    else
        if Script.Temp.AntiRagdoll then Script.Temp.AntiRagdoll:Disconnect() end
    end
end)

Toggles.AntiAFK:OnChanged(function(v)
    if v then AntiAFK() end
end)

Toggles.Fly:OnChanged(function(v)
    if v then
        Script.Temp.FlyConn = RunService.Heartbeat:Connect(function()
            if not Toggles.Fly.Value then Script.Temp.FlyConn:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                local bv = hrp:FindFirstChild("FlyBodyVelocity")
                if not bv then
                    bv = Instance.new("BodyVelocity")
                    bv.Name = "FlyBodyVelocity"
                    bv.MaxForce = Vector3.new(40000,40000,40000)
                    bv.Parent = hrp
                end
                local moveVec = Vector3.new(0,0,0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + hrp.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - hrp.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - hrp.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + hrp.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.E) then moveVec = moveVec + Vector3.new(0,1,0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.Q) then moveVec = moveVec - Vector3.new(0,1,0) end
                if moveVec.Magnitude > 0 then
                    bv.Velocity = moveVec.Unit * Options.FlySpeed.Value
                else
                    bv.Velocity = Vector3.new(0,0,0)
                end
                if char:FindFirstChild("Humanoid") then char.Humanoid.PlatformStand = true end
            end
        end)
    else
        if Script.Temp.FlyConn then Script.Temp.FlyConn:Disconnect() end
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local bv = char.HumanoidRootPart:FindFirstChild("FlyBodyVelocity")
            if bv then bv:Destroy() end
        end
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.PlatformStand = false
        end
    end
end)

local UtilityGroup = Tabs.Main:AddLeftGroupbox("Utilitaires", "tools")
UtilityGroup:AddButton("Téléportation sûre (zone)", TeleportSafe)
UtilityGroup:AddButton("Cachette sûre (Hide & Seek)", TeleportSafeHiding)
UtilityGroup:AddButton("Réparer la caméra", function()
    if camera then
        camera.CameraType = Enum.CameraType.Custom
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            camera.CameraSubject = LocalPlayer.Character.Humanoid
        end
    end
end)
UtilityGroup:AddButton("Supprimer Ragdoll", BypassRagdoll)
UtilityGroup:AddToggle("Fullbright", { Text = "Pleine luminosité", Default = false })
Toggles.Fullbright:OnChanged(function(v)
    Lighting.Brightness = v and 2 or 1
    Lighting.GlobalShadows = not v
end)
UtilityGroup:AddToggle("SpectateModeToggler", { Text = "Activer mode spectateur", Default = false })
Toggles.SpectateModeToggler:OnChanged(function(v)
    if Workspace:FindFirstChild("Values") and Workspace.Values:FindFirstChild("CanSpectateIfWonGame") then
        Workspace.Values.CanSpectateIfWonGame.Value = v
    end
end)
UtilityGroup:AddToggle("TeleportToSafePlace", { Text = "Téléporter vers zone sûre", Default = false }):AddKeyPicker("TTSPKey", { Default = "L", Mode = "Toggle", Text = "Zone sûre" })
Toggles.TeleportToSafePlace:OnChanged(function(v)
    if v then
        TeleportSafe()
        Library:Notify("Téléporté vers zone sûre, désactivez pour revenir", 3)
    else
        local old = Script.Temp.OldLocation
        if old and LocalPlayer.Character then
            safeTweenTeleport(old.Position, 0.5)
        end
    end
end)
UtilityGroup:AddToggle("AntiVoid", { Text = "Anti-vide", Default = false })
Toggles.AntiVoid:OnChanged(function(v)
    if v then
        Script.Temp.AntiVoidPart = nil
        Script.Temp.AntiVoid = RunService.Heartbeat:Connect(function()
            if not Toggles.AntiVoid.Value then Script.Temp.AntiVoid:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                if hrp.Position.Y < 0 then
                    if not Script.Temp.AntiVoidPart then
                        local p = Instance.new("Part")
                        p.Name = "AntiVoidPlatform"
                        p.Size = Vector3.new(10000, 1, 10000)
                        p.Transparency = 1
                        p.CanCollide = true
                        p.Anchored = true
                        p.Parent = Workspace
                        Script.Temp.AntiVoidPart = p
                    end
                    Script.Temp.AntiVoidPart.Position = Vector3.new(hrp.Position.X, -10, hrp.Position.Z)
                end
            end
        end)
    else
        if Script.Temp.AntiVoid then Script.Temp.AntiVoid:Disconnect() end
        if Script.Temp.AntiVoidPart then Script.Temp.AntiVoidPart:Destroy() end
    end
end)

-- =====================================================================
-- ONGLET JEUX (Tous les jeux et leurs fonctionnalités)
-- =====================================================================
local JeuxGroup = Tabs.Jeux:AddLeftGroupbox("Feu Rouge / Feu Vert", "traffic-light")
JeuxGroup:AddButton("Terminer RLGL", WinRLGL)
JeuxGroup:AddToggle("Godmode RLGL", { Text = "Godmode (red light)", Default = false })
Toggles.GodmodeRLGL:OnChanged(function(v)
    if v then
        if not hookmetamethod then
            Library:Notify("Votre exécuteur ne supporte pas cette fonction", 3)
            Toggles.GodmodeRLGL:SetValue(false)
            return
        end
        local lastCFrame = nil
        local conn = RunService.Heartbeat:Connect(function()
            if not Toggles.GodmodeRLGL.Value then conn:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local root = char.HumanoidRootPart
                local doll = Workspace:FindFirstChild("Doll", true)
                if doll and doll:FindFirstChild("Head") then
                    local look = doll.Head.CFrame.LookVector
                    if look.Y > 0.1 then
                        lastCFrame = root.CFrame
                    else
                        if lastCFrame then root.CFrame = lastCFrame end
                    end
                end
            end
            randomDelay(0.1,0.2)
        end)
        Script.Temp.GodmodeRLGL = conn
    else
        if Script.Temp.GodmodeRLGL then Script.Temp.GodmodeRLGL:Disconnect() end
    end
end)
JeuxGroup:AddButton("Retirer la marche blessée", function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("InjuredWalking") then
        LocalPlayer.Character.InjuredWalking:Destroy()
    end
    BypassRagdoll()
end)
JeuxGroup:AddButton("Ramener un joueur blessé", function()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local prompt = plr.Character.HumanoidRootPart:FindFirstChild("CarryPrompt")
            if prompt then
                safeTweenTeleport(plr.Character.HumanoidRootPart.Position + Vector3.new(0,3,0))
                prompt.HoldDuration = 0
                prompt:InputHoldBegin()
                WinRLGL()
                safeFireRemote("ClickedButton", { tryingtoleave = true })
                break
            end
        end
    end
end)
JeuxGroup:AddToggle("LoopBringPlayers", { Text = "Ramener les joueurs en boucle", Default = false })
Toggles.LoopBringPlayers:OnChanged(function(v)
    if v then
        Script.Temp.LoopBringPlayers = RunService.Heartbeat:Connect(function()
            if not Toggles.LoopBringPlayers.Value then Script.Temp.LoopBringPlayers:Disconnect() return end
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local prompt = plr.Character.HumanoidRootPart:FindFirstChild("CarryPrompt")
                    if prompt then
                        safeTweenTeleport(plr.Character.HumanoidRootPart.Position + Vector3.new(0,3,0))
                        prompt.HoldDuration = 0
                        prompt:InputHoldBegin()
                        WinRLGL()
                        safeFireRemote("ClickedButton", { tryingtoleave = true })
                        break
                    end
                end
            end
        end)
    else
        if Script.Temp.LoopBringPlayers then Script.Temp.LoopBringPlayers:Disconnect() end
    end
end)
JeuxGroup:AddToggle("AutoTeleGreen", { Text = "Auto téléportation au vert", Default = false })
Toggles.AutoTeleGreen:OnChanged(function(v)
    if v then
        Script.Temp.AutoTeleGreen = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoTeleGreen.Value then Script.Temp.AutoTeleGreen:Disconnect() return end
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local doll = Workspace:FindFirstChild("Doll", true) or Workspace:FindFirstChild("RedLightDoll", true)
            if doll and doll:FindFirstChild("Head") then
                local lookVector = doll.Head.CFrame.LookVector
                if lookVector.Y > 0.1 then
                    local hrp = char.HumanoidRootPart
                    local targetPos = hrp.Position + Vector3.new(0, 0, 15)
                    TweenService:Create(hrp, TweenInfo.new(0.3, Enum.EasingStyle.Linear), {CFrame = CFrame.new(targetPos)}):Play()
                end
            end
        end)
    else
        if Script.Temp.AutoTeleGreen then Script.Temp.AutoTeleGreen:Disconnect() end
    end
end)
JeuxGroup:AddToggle("FreezeBypass", { Text = "Contournement du gel", Default = false })
Toggles.FreezeBypass:OnChanged(function(v)
    if v then
        Script.Temp.FreezeBypass = RunService.Stepped:Connect(function()
            if not Toggles.FreezeBypass.Value then Script.Temp.FreezeBypass:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.WalkSpeed = Options.WalkSpeed.Value or 25
            end
        end)
    else
        if Script.Temp.FreezeBypass then Script.Temp.FreezeBypass:Disconnect() end
    end
end)
JeuxGroup:AddToggle("SpeedBoostGreen", { Text = "Boost de vitesse au vert", Default = false })
Toggles.SpeedBoostGreen:OnChanged(function(v)
    if v then
        Script.Temp.SpeedBoostGreen = RunService.Heartbeat:Connect(function()
            if not Toggles.SpeedBoostGreen.Value then Script.Temp.SpeedBoostGreen:Disconnect() return end
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("Humanoid") then return end
            local doll = Workspace:FindFirstChild("Doll", true) or Workspace:FindFirstChild("RedLightDoll", true)
            if doll and doll:FindFirstChild("Head") then
                local lookVector = doll.Head.CFrame.LookVector
                if lookVector.Y > 0.1 then
                    char.Humanoid.WalkSpeed = 35
                else
                    char.Humanoid.WalkSpeed = Options.WalkSpeed.Value or 16
                end
            end
        end)
    else
        if Script.Temp.SpeedBoostGreen then Script.Temp.SpeedBoostGreen:Disconnect() end
    end
end)
JeuxGroup:AddToggle("StopOnRed", { Text = "Arrêt au rouge", Default = false })
Toggles.StopOnRed:OnChanged(function(v)
    if v then
        Script.Temp.StopOnRed = RunService.Heartbeat:Connect(function()
            if not Toggles.StopOnRed.Value then Script.Temp.StopOnRed:Disconnect() return end
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name:lower():find("doll") or obj.Name:lower():find("guard") then
                    if obj:FindFirstChild("Head") and obj.Head.Color == Color3.fromRGB(255,0,0) then
                        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                            LocalPlayer.Character.HumanoidRootPart.Anchored = true
                        end
                    else
                        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                            LocalPlayer.Character.HumanoidRootPart.Anchored = false
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.StopOnRed then Script.Temp.StopOnRed:Disconnect() end
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.Anchored = false
        end
    end
end)
JeuxGroup:AddToggle("RLGLSpeedBoost", { Text = "Boost de vitesse RLGL", Default = false })
Toggles.RLGLSpeedBoost:OnChanged(function(v)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = v and 28 or Options.WalkSpeed.Value or 16
    end
end)
JeuxGroup:AddToggle("AntiDeathWall", { Text = "Mur anti-mort", Default = false })
Toggles.AntiDeathWall:OnChanged(function(v)
    if v then
        Script.Temp.AntiDeathWall = RunService.Heartbeat:Connect(function()
            if not Toggles.AntiDeathWall.Value then Script.Temp.AntiDeathWall:Disconnect() return end
            for _, part in pairs(Workspace:GetDescendants()) do
                if part.Name:lower():find("kill") or part.Name:lower():find("laser") then
                    part.CanTouch = false
                end
            end
        end)
    else
        if Script.Temp.AntiDeathWall then Script.Temp.AntiDeathWall:Disconnect() end
    end
end)

local DalgonaGroup = Tabs.Jeux:AddLeftGroupbox("Dalgona", "circle")
DalgonaGroup:AddButton("Terminer le gâteau", CompleteDalgona)
DalgonaGroup:AddToggle("AutoCompleteDalgona", { Text = "Auto compléter la forme", Default = false })
Toggles.AutoCompleteDalgona:OnChanged(function(v)
    if v then
        Script.Temp.AutoCompleteDalgona = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoCompleteDalgona.Value then Script.Temp.AutoCompleteDalgona:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                local tool = char:FindFirstChildOfClass("Tool") or LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
                if tool and (tool.Name:lower():find("needle") or tool.Name:lower():find("dalgona")) then
                    tool:Activate()
                end
            end
            safeFireRemote("CompleteDalgona")
            safeFireRemote("DalgonaComplete")
        end)
    else
        if Script.Temp.AutoCompleteDalgona then Script.Temp.AutoCompleteDalgona:Disconnect() end
    end
end)
DalgonaGroup:AddToggle("NoBreak", { Text = "Gâteau incassable", Default = false })
Toggles.NoBreak:OnChanged(function(v)
    if v then
        Script.Temp.NoBreak = RunService.Heartbeat:Connect(function()
            if not Toggles.NoBreak.Value then Script.Temp.NoBreak:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                local tool = char:FindFirstChildOfClass("Tool") or LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
                if tool then
                    local breakChance = tool:FindFirstChild("BreakChance")
                    if breakChance and breakChance:IsA("NumberValue") then breakChance.Value = 0 end
                end
            end
        end)
    else
        if Script.Temp.NoBreak then Script.Temp.NoBreak:Disconnect() end
    end
end)
DalgonaGroup:AddToggle("FreeLighter", { Text = "Briquet gratuit", Default = false })
Toggles.FreeLighter:OnChanged(function(v)
    LocalPlayer:SetAttribute("HasLighter", v)
end)
DalgonaGroup:AddButton("Anti Crack", function()
    local effects = Workspace:FindFirstChild("Effects")
    if effects then
        for _, outline in pairs(effects:GetChildren()) do
            if outline.Name and outline.Name:find("Outline") then
                for _, part in pairs(outline:GetDescendants()) do
                    if part:IsA("BasePart") and part.Name ~= "DalgonaClickPart" then
                        pcall(function()
                            local clickPart = part:Clone()
                            clickPart.Name = "DalgonaClickPart"
                            clickPart.Parent = part.Parent
                            clickPart.Size = Vector3.new(1,1,1)
                            clickPart.Transparency = 1
                            clickPart.CanCollide = false
                            clickPart.Anchored = true
                            clickPart.Position = part.Position
                        end)
                    end
                end
            end
        end
    end
end)
DalgonaGroup:AddToggle("AutoClickSpeed", { Text = "Auto clic rapide (Dalgona)", Default = false })
Toggles.AutoClickSpeed:OnChanged(function(v)
    if v then
        Script.Temp.AutoClickSpeed = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoClickSpeed.Value then Script.Temp.AutoClickSpeed:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.UseJumpPower = true
                char.Humanoid.JumpPower = 50
            end
        end)
    else
        if Script.Temp.AutoClickSpeed then Script.Temp.AutoClickSpeed:Disconnect() end
    end
end)

local TugGroup = Tabs.Jeux:AddLeftGroupbox("Tir à la corde", "spline")
TugGroup:AddToggle("AutoPull", { Text = "Tirage automatique", Default = false })
TugGroup:AddToggle("PerfectPull", { Text = "Tirage parfait", Default = true })
Toggles.AutoPull:OnChanged(function(v)
    if v then
        Script.Temp.AutoPull = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoPull.Value then Script.Temp.AutoPull:Disconnect() return end
            PullRope(Toggles.PerfectPull.Value)
            randomDelay(0.1,0.2)
        end)
    else
        if Script.Temp.AutoPull then Script.Temp.AutoPull:Disconnect() end
    end
end)
TugGroup:AddSlider("PullPower", { Text = "Puissance de tirage", Default = 500, Min = 100, Max = 2000, Rounding = 50 })
TugGroup:AddToggle("AntiPull", { Text = "Anti-tirage (ancré)", Default = false })
Toggles.AntiPull:OnChanged(function(v)
    if v then
        Script.Temp.AntiPull = RunService.Stepped:Connect(function()
            if not Toggles.AntiPull.Value then Script.Temp.AntiPull:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then char.HumanoidRootPart.Anchored = true end
        end)
    else
        if Script.Temp.AntiPull then Script.Temp.AntiPull:Disconnect() end
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then char.HumanoidRootPart.Anchored = false end
    end
end)

local GlassGroup = Tabs.Jeux:AddLeftGroupbox("Pont de verre", "bridge")
GlassGroup:AddButton("Terminer le pont", WinGlassBridge)
GlassGroup:AddButton("Révéler les dalles", RevealGlassBridge)
GlassGroup:AddToggle("AutoJumpSafe", { Text = "Saut automatique sur dalle sûre", Default = false })
Toggles.AutoJumpSafe:OnChanged(function(v)
    if v then
        Script.Temp.AutoJumpSafe = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoJumpSafe.Value then Script.Temp.AutoJumpSafe:Disconnect() return end
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local hrp = char.HumanoidRootPart
            local glassFolder = Workspace:FindFirstChild("GlassBridge", true) or Workspace:FindFirstChild("Bridge", true)
            if glassFolder then
                for _, glass in pairs(glassFolder:GetDescendants()) do
                    if glass:IsA("BasePart") and glass.CanCollide then
                        local dist = (hrp.Position - glass.Position).Magnitude
                        if dist < 50 and glass.Position.Z > hrp.Position.Z then
                            safeTweenTeleport(glass.Position + Vector3.new(0,3,0), 0.3)
                            if char:FindFirstChild("Humanoid") then char.Humanoid.Jump = true end
                            break
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoJumpSafe then Script.Temp.AutoJumpSafe:Disconnect() end
    end
end)
GlassGroup:AddToggle("InfJumpsGlass", { Text = "Sauts infinis (pont)", Default = false })
Toggles.InfJumpsGlass:OnChanged(function(v)
    if v then
        Script.Temp.InfJumpsGlass = UserInputService.JumpRequest:Connect(function()
            if not Toggles.InfJumpsGlass.Value then Script.Temp.InfJumpsGlass:Disconnect() return end
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    else
        if Script.Temp.InfJumpsGlass then Script.Temp.InfJumpsGlass:Disconnect() end
    end
end)
GlassGroup:AddToggle("AntiBreak", { Text = "Anti-casse", Default = false })
Toggles.AntiBreak:OnChanged(function(v)
    if v then
        Script.Temp.AntiBreak = RunService.Heartbeat:Connect(function()
            if not Toggles.AntiBreak.Value then Script.Temp.AntiBreak:Disconnect() return end
            local gh = Workspace:FindFirstChild("GlassBridge") and Workspace.GlassBridge:FindFirstChild("GlassHolder")
            if gh then
                for _, l in pairs(gh:GetChildren()) do
                    for _, gm in pairs(l:GetChildren()) do
                        if gm:IsA("Model") and gm.PrimaryPart then
                            gm.PrimaryPart:SetAttribute("exploitingisevil", nil)
                            if not Script.Temp.SafetyPlatforms[gm] then
                                local p = Instance.new("Part")
                                p.Name = "GlassSafetyPlatform"
                                p.Size = Vector3.new(20,1,20)
                                p.Position = gm.PrimaryPart.Position + Vector3.new(0,-2,0)
                                p.Anchored = true
                                p.CanCollide = true
                                p.Transparency = 1
                                p.Parent = Workspace
                                Script.Temp.SafetyPlatforms[gm] = p
                            end
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AntiBreak then Script.Temp.AntiBreak:Disconnect() end
        for _, p in pairs(Script.Temp.SafetyPlatforms or {}) do p:Destroy() end
        Script.Temp.SafetyPlatforms = {}
    end
end)

local JumpRopeGroup = Tabs.Jeux:AddLeftGroupbox("Corde à sauter", "spline")
JumpRopeGroup:AddButton("Terminer", WinJumpRope)
JumpRopeGroup:AddButton("Retirer la détection de chute", function()
    local suc = pcall(function()
        if Workspace.JumpRope then
            if Workspace.JumpRope:FindFirstChild("FallColllisionYClient") then
                Workspace.JumpRope.FallColllisionYClient:Destroy()
            end
            if Workspace.JumpRope:FindFirstChild("FallColllisionY") then
                Workspace.JumpRope.FallColllisionY:Destroy()
            end
            if Workspace.JumpRope:FindFirstChild("COLLISIONCHECK") then
                Workspace.JumpRope.COLLISIONCHECK:Destroy()
            end
        end
    end)
    if suc then Library:Notify("Détection de chute supprimée", 2) else Library:Notify("Détection de chute introuvable", 2) end
end)
JumpRopeGroup:AddToggle("AutoJumpTiming", { Text = "Saut automatique", Default = false })
Toggles.AutoJumpTiming:OnChanged(function(v)
    if v then
        Script.Temp.AutoJumpTiming = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoJumpTiming.Value then Script.Temp.AutoJumpTiming:Disconnect() return end
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local hrp = char.HumanoidRootPart
            local rope = Workspace:FindFirstChild("JumpRope", true) or Workspace:FindFirstChild("Rope", true)
            if rope and rope:IsA("BasePart") then
                if rope.Position.Y < hrp.Position.Y + 5 then
                    if char:FindFirstChild("Humanoid") then char.Humanoid.Jump = true end
                end
            end
        end)
    else
        if Script.Temp.AutoJumpTiming then Script.Temp.AutoJumpTiming:Disconnect() end
    end
end)
JumpRopeGroup:AddToggle("SlowRope", { Text = "Ralentir la corde", Default = false })
Toggles.SlowRope:OnChanged(function(v)
    if v then
        Script.Temp.SlowRope = RunService.Heartbeat:Connect(function()
            if not Toggles.SlowRope.Value then Script.Temp.SlowRope:Disconnect() return end
            local rope = Workspace:FindFirstChild("JumpRope", true) or Workspace:FindFirstChild("Rope", true)
            if rope and rope:IsA("BasePart") then
                rope.Velocity = Vector3.new(0,0,0)
                rope.AssemblyLinearVelocity = Vector3.new(0,0,0)
            end
        end)
    else
        if Script.Temp.SlowRope then Script.Temp.SlowRope:Disconnect() end
    end
end)
JumpRopeGroup:AddToggle("AntiHitRope", { Text = "Anti-collision corde", Default = false })
Toggles.AntiHitRope:OnChanged(function(v)
    if v then
        Script.Temp.AntiHitRope = RunService.Stepped:Connect(function()
            if not Toggles.AntiHitRope.Value then Script.Temp.AntiHitRope:Disconnect() return end
            local rope = Workspace:FindFirstChild("JumpRope", true) or Workspace:FindFirstChild("Rope", true)
            if rope and rope:IsA("BasePart") then rope.CanCollide = false end
        end)
    else
        if Script.Temp.AntiHitRope then Script.Temp.AntiHitRope:Disconnect() end
    end
end)
JumpRopeGroup:AddToggle("AntiFallJumpRope", { Text = "Anti-chute", Default = false })
Toggles.AntiFallJumpRope:OnChanged(function(v)
    if v then
        Script.Temp.JumpRopePlatform = nil
        Script.Temp.JumpRopeAntiFall = RunService.Heartbeat:Connect(function()
            if not Toggles.AntiFallJumpRope.Value then Script.Temp.JumpRopeAntiFall:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                if not Script.Temp.JumpRopePlatform then
                    local p = Instance.new("Part")
                    p.Name = "JumpRopeAntiFall"
                    p.Size = Vector3.new(10000,1,10000)
                    p.Position = char.HumanoidRootPart.Position + Vector3.new(0,-5,0)
                    p.Anchored = true
                    p.CanCollide = true
                    p.Transparency = 1
                    p.Parent = Workspace
                    Script.Temp.JumpRopePlatform = p
                end
                Script.Temp.JumpRopePlatform.Position = char.HumanoidRootPart.Position + Vector3.new(0,-5,0)
            end
        end)
    else
        if Script.Temp.JumpRopeAntiFall then Script.Temp.JumpRopeAntiFall:Disconnect() end
        if Script.Temp.JumpRopePlatform then Script.Temp.JumpRopePlatform:Destroy() end
    end
end)
JumpRopeGroup:AddToggle("FakeBalance", { Text = "Faux équilibre", Default = false })
Toggles.FakeBalance:OnChanged(function(v)
    if v then
        Script.Temp.FakeBalance = RunService.Heartbeat:Connect(function()
            if not Toggles.FakeBalance.Value then Script.Temp.FakeBalance:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                local anim = Instance.new("Animation")
                anim.AnimationId = "rbxassetid://105677261748140"
                local track = char.Humanoid.Animator:LoadAnimation(anim)
                track:Play()
                task.wait(0.4)
                track:Stop()
            end
        end)
    else
        if Script.Temp.FakeBalance then Script.Temp.FakeBalance:Disconnect() end
    end
end)
JumpRopeGroup:AddToggle("FreezeRope", { Text = "Geler la corde", Default = false })
Toggles.FreezeRope:OnChanged(function(v)
    local rope = Workspace:FindFirstChild("Effects") and Workspace.Effects:FindFirstChild("rope")
    if not rope then
        Library:Notify("Corde introuvable", 2)
        Toggles.FreezeRope:SetValue(false)
        return
    end
    for _, part in pairs(rope:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored = v
            if v then
                part.Velocity = Vector3.zero
                part.RotVelocity = Vector3.zero
            end
        elseif part:IsA("Constraint") or part:IsA("RopeConstraint") or part:IsA("Motor6D") then
            part.Enabled = not v
        end
    end
end)
JumpRopeGroup:AddButton("Retirer le mini-jeu d'équilibre", function()
    local playing = LocalPlayer:FindFirstChild("PlayingJumpRope")
    if playing then playing:Destroy() end
end)
JumpRopeGroup:AddButton("Supprimer la corde", function()
    for _, o in pairs(Workspace:GetDescendants()) do
        if o.Name == "Rope" and (o:IsA("Model") or o:IsA("Part")) then o:Destroy() end
    end
end)

local HideSeekGroup = Tabs.Jeux:AddRightGroupbox("Cache-cache", "search")
HideSeekGroup:AddToggle("TeleportToHider", { Text = "Téléporter vers un cacheur", Default = false }):AddKeyPicker("TPHider", { Default = "P", Mode = "Toggle", Text = "Téléport cacheur" })
Toggles.TeleportToHider:OnChanged(function(v)
    if v then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr:GetAttribute("IsHider") and plr.Character then
                safeTweenTeleport(plr.Character.HumanoidRootPart.Position)
                break
            end
        end
        Toggles.TeleportToHider:SetValue(false)
    end
end)
HideSeekGroup:AddToggle("StaminaBypass", { Text = "Endurance infinie", Default = false })
Toggles.StaminaBypass:OnChanged(function(v)
    if v then
        Script.Temp.StaminaBypass = RunService.Heartbeat:Connect(function()
            if not Toggles.StaminaBypass.Value then Script.Temp.StaminaBypass:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                local stamina = char:FindFirstChild("StaminaVal")
                if stamina then stamina.Value = 100 end
            end
        end)
    else
        if Script.Temp.StaminaBypass then Script.Temp.StaminaBypass:Disconnect() end
    end
end)
HideSeekGroup:AddButton("Téléporter vers cachette sûre", TeleportSafeHiding)
HideSeekGroup:AddToggle("AutoEscape", { Text = "Auto échappement", Default = false })
Toggles.AutoEscape:OnChanged(function(v)
    if v then
        Script.Temp.AutoEscape = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoEscape.Value then Script.Temp.AutoEscape:Disconnect() return end
            if LocalPlayer:FindFirstChild("Escaped") then return end
            local effects = Workspace:FindFirstChild("Effects")
            if effects then
                for _, key in pairs(effects:GetChildren()) do
                    if key:IsA("Model") and key.Name:match("^DroppedKey") then
                        local keyName = key.Name:gsub("^DroppedKey", "")
                        if not LocalPlayer:FindFirstChild("CurrentKeys") or not LocalPlayer.CurrentKeys:FindFirstChild(keyName) then
                            safeTweenTeleport(key.PrimaryPart.Position + Vector3.new(0,3,0))
                            local prompt = key:FindFirstChildOfClass("ProximityPrompt")
                            if prompt then
                                prompt.HoldDuration = 0
                                prompt:InputHoldBegin()
                            end
                            task.wait(0.5)
                        end
                    end
                end
                local hideMap = Workspace:FindFirstChild("HideAndSeekMap")
                if hideMap then
                    local doors = hideMap:FindFirstChild("NEWFIXEDDOORS")
                    if doors then
                        for _, floor in pairs(doors:GetChildren()) do
                            for _, door in pairs(floor:GetDescendants()) do
                                if door:IsA("Model") and door.Name == "EXITDOOR" and door:GetAttribute("ActuallyWorks") then
                                    local knob = door:FindFirstChild("DoorKnob")
                                    if knob and knob:FindFirstChild("Circle") then
                                        local prompt = knob.Circle:FindFirstChildOfClass("ProximityPrompt")
                                        if prompt then
                                            safeTweenTeleport(knob.Position + Vector3.new(0,3,0))
                                            prompt.HoldDuration = 0
                                            prompt:InputHoldBegin()
                                            task.wait(0.5)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoEscape then Script.Temp.AutoEscape:Disconnect() end
    end
end)
HideSeekGroup:AddToggle("AutoPickupKeys", { Text = "Ramasser les clés", Default = false })
Toggles.AutoPickupKeys:OnChanged(function(v)
    if v then
        Script.Temp.AutoPickupKeys = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoPickupKeys.Value then Script.Temp.AutoPickupKeys:Disconnect() return end
            if LocalPlayer:GetAttribute("IsHunter") then return end
            local effects = Workspace:FindFirstChild("Effects")
            if effects then
                for _, key in pairs(effects:GetChildren()) do
                    if key:IsA("Model") and key.Name:match("^DroppedKey") then
                        local keyName = key.Name:gsub("^DroppedKey", "")
                        if not LocalPlayer:FindFirstChild("CurrentKeys") or not LocalPlayer.CurrentKeys:FindFirstChild(keyName) then
                            safeTweenTeleport(key.PrimaryPart.Position + Vector3.new(0,3,0))
                            local prompt = key:FindFirstChildOfClass("ProximityPrompt")
                            if prompt then
                                prompt.HoldDuration = 0
                                prompt:InputHoldBegin()
                            end
                            task.wait(0.5)
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoPickupKeys then Script.Temp.AutoPickupKeys:Disconnect() end
    end
end)
HideSeekGroup:AddToggle("AutoKillHiders", { Text = "Tuer les cacheurs", Default = false })
Toggles.AutoKillHiders:OnChanged(function(v)
    if v then
        Script.Temp.AutoKillHiders = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoKillHiders.Value then Script.Temp.AutoKillHiders:Disconnect() return end
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr:GetAttribute("IsHider") and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if myHrp then
                        local dist = (myHrp.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                        if dist < 15 then
                            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                            if tool then tool:Activate() end
                            safeFireRemote("UsedTool", "UsingMoveCustom", tool, nil, {Clicked = true})
                            safeFireRemote("UsedTool", "UsingMoveCustom", tool, true, {Clicked = true})
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoKillHiders then Script.Temp.AutoKillHiders:Disconnect() end
    end
end)
HideSeekGroup:AddToggle("SpikesKill", { Text = "Tuer avec les pointes", Default = false })
Toggles.SpikesKill:OnChanged(function(v)
    if v then
        Script.Temp.SpikesKill = RunService.Heartbeat:Connect(function()
            if not Toggles.SpikesKill.Value then Script.Temp.SpikesKill:Disconnect() return end
            local map = Workspace:FindFirstChild("HideAndSeekMap")
            if map and map:FindFirstChild("KillingParts") then
                for _, spike in pairs(map.KillingParts:GetDescendants()) do
                    if spike:IsA("BasePart") and spike.Name == "Spikes" then
                        spike.CanTouch = true
                    end
                end
            end
        end)
    else
        if Script.Temp.SpikesKill then Script.Temp.SpikesKill:Disconnect() end
    end
end)
HideSeekGroup:AddToggle("SpikesPlatformTeleport", { Text = "Téléporter aux pointes", Default = false })
Toggles.SpikesPlatformTeleport:OnChanged(function(v)
    if v then
        local map = Workspace:FindFirstChild("HideAndSeekMap")
        if map and map:FindFirstChild("KillingParts") then
            for _, spike in pairs(map.KillingParts:GetDescendants()) do
                if spike:IsA("BasePart") and spike.Name == "Spikes" then
                    safeTweenTeleport(spike.Position + Vector3.new(0,3,0))
                    break
                end
            end
        end
        Toggles.SpikesPlatformTeleport:SetValue(false)
    end
end)
HideSeekGroup:AddToggle("SpeedSeeker", { Text = "Vitesse chercheur (35)", Default = false })
Toggles.SpeedSeeker:OnChanged(function(v)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = v and 35 or Options.WalkSpeed.Value or 16
    end
end)
HideSeekGroup:AddToggle("AntiGrab", { Text = "Anti-attrape (noclip)", Default = false })
Toggles.AntiGrab:OnChanged(function(v)
    if v then
        Script.Temp.AntiGrab = RunService.Stepped:Connect(function()
            if not Toggles.AntiGrab.Value then Script.Temp.AntiGrab:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    else
        if Script.Temp.AntiGrab then Script.Temp.AntiGrab:Disconnect() end
    end
end)
HideSeekGroup:AddToggle("AutoDodge", { Text = "Auto esquive", Default = false })
Toggles.AutoDodge:OnChanged(function(v)
    if v then
        Script.Temp.AutoDodge = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoDodge.Value then Script.Temp.AutoDodge:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                for _, tool in pairs(char:GetChildren()) do
                    if tool:IsA("Tool") and tool.Name == "DODGE!" then
                        safeFireRemote("UsedTool", "UsingMoveCustom", tool, nil, {Clicked = true})
                        safeFireRemote("UsedTool", "UsingMoveCustom", tool, true, {Clicked = true})
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoDodge then Script.Temp.AutoDodge:Disconnect() end
    end
end)

local MingleGroup = Tabs.Jeux:AddRightGroupbox("Mingle", "users")
MingleGroup:AddToggle("AutoMingleQTE", { Text = "Auto Mingle", Default = false })
Toggles.AutoMingleQTE:OnChanged(function(v)
    if v then
        Script.Temp.AutoMingleQTE = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoMingleQTE.Value then Script.Temp.AutoMingleQTE:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                for _, obj in pairs(char:GetChildren()) do
                    if obj:IsA("RemoteEvent") and obj.Name == "RemoteForQTE" then
                        obj:FireServer()
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoMingleQTE then Script.Temp.AutoMingleQTE:Disconnect() end
    end
end)
MingleGroup:AddToggle("AutoChoke", { Text = "Auto étranglement", Default = false })
Toggles.AutoChoke:OnChanged(function(v)
    if v then
        Script.Temp.AutoChoke = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoChoke.Value then Script.Temp.AutoChoke:Disconnect() return end
            local ImpactFrames = LocalPlayer.PlayerGui:FindFirstChild("ImpactFrames")
            if ImpactFrames then
                for _, outer in pairs(ImpactFrames:GetChildren()) do
                    if outer.Name == "OuterRingTemplate" then
                        local inner = nil
                        for _, g in pairs(ImpactFrames:GetChildren()) do
                            if g.Name == "InnerTemplate" and g.Position == outer.Position and not g:GetAttribute("Failed") then
                                inner = g
                                break
                            end
                        end
                        if inner and not inner:GetAttribute("Tweening") and not inner:GetAttribute("Failed") then
                            local HBGQTE = require(ReplicatedStorage.Modules.HBGQTE)
                            pcall(function() HBGQTE.Pressed(false, {Inner=inner, Outer=outer, Duration=2, StartedAt=tick(), Data={}}) end)
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoChoke then Script.Temp.AutoChoke:Disconnect() end
    end
end)
MingleGroup:AddToggle("VoidKillMingle", { Text = "Void Kill Mingle", Default = false })
Toggles.VoidKillMingle:OnChanged(function(v)
    if v then
        Script.Temp.VoidKillMingle = RunService.Heartbeat:Connect(function()
            if not Toggles.VoidKillMingle.Value then Script.Temp.VoidKillMingle:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local platform = Instance.new("Part")
                    platform.Name = "MingleSafetyPlatform"
                    platform.Size = Vector3.new(100,10,100)
                    platform.Position = hrp.Position + Vector3.new(0,-30,0)
                    platform.Anchored = true
                    platform.CanCollide = true
                    platform.Transparency = 1
                    platform.Parent = Workspace
                    hrp.CFrame = CFrame.new(platform.Position.X, platform.Position.Y+3, platform.Position.Z)
                    task.delay(1, function() platform:Destroy() end)
                end
            end
        end)
    else
        if Script.Temp.VoidKillMingle then Script.Temp.VoidKillMingle:Disconnect() end
    end
end)

local SquidGroup = Tabs.Jeux:AddRightGroupbox("Squid / SkySquid", "cloud")
SquidGroup:AddToggle("AntiKnockback", { Text = "Anti-recul", Default = false })
Toggles.AntiKnockback:OnChanged(function(v)
    if v then
        Script.Temp.AntiKnockback = RunService.Stepped:Connect(function()
            if not Toggles.AntiKnockback.Value then Script.Temp.AntiKnockback:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then char.Humanoid.PlatformStand = false end
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                if hrp.Velocity.Magnitude > 100 then hrp.Velocity = Vector3.new(0,0,0) end
            end
        end)
    else
        if Script.Temp.AntiKnockback then Script.Temp.AntiKnockback:Disconnect() end
    end
end)
SquidGroup:AddToggle("AntiFallSkySquid", { Text = "Anti-chute SkySquid", Default = false })
Toggles.AntiFallSkySquid:OnChanged(function(v)
    if v then
        Script.Temp.AntiFallSkySquid = RunService.Heartbeat:Connect(function()
            if not Toggles.AntiFallSkySquid.Value then Script.Temp.AntiFallSkySquid:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                if not Script.Temp.SkySquidPlatform then
                    local p = Instance.new("Part")
                    p.Name = "SkySquidAntiFall"
                    p.Size = Vector3.new(10000,1,10000)
                    p.Position = char.HumanoidRootPart.Position + Vector3.new(0,-5,0)
                    p.Anchored = true
                    p.CanCollide = true
                    p.Transparency = 1
                    p.Parent = Workspace
                    Script.Temp.SkySquidPlatform = p
                end
                Script.Temp.SkySquidPlatform.Position = char.HumanoidRootPart.Position + Vector3.new(0,-5,0)
            end
        end)
    else
        if Script.Temp.AntiFallSkySquid then Script.Temp.AntiFallSkySquid:Disconnect() end
        if Script.Temp.SkySquidPlatform then Script.Temp.SkySquidPlatform:Destroy() end
    end
end)
SquidGroup:AddToggle("VoidKillSkySquid", { Text = "Void Kill SkySquid", Default = false })
Toggles.VoidKillSkySquid:OnChanged(function(v)
    if v then
        Script.Temp.VoidKillSkySquid = RunService.Heartbeat:Connect(function()
            if not Toggles.VoidKillSkySquid.Value then Script.Temp.VoidKillSkySquid:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local platform = Instance.new("Part")
                    platform.Name = "VoidKillAntiFall"
                    platform.Size = Vector3.new(10,1,10)
                    platform.Position = Vector3.new(-95.1,964.6,67.6) + Vector3.new(0,-4,0)
                    platform.Anchored = true
                    platform.CanCollide = true
                    platform.Transparency = 1
                    platform.Parent = Workspace
                    hrp.CFrame = CFrame.new(Vector3.new(-95.1,964.6,67.6))
                    task.delay(1, function() platform:Destroy() end)
                end
            end
        end)
    else
        if Script.Temp.VoidKillSkySquid then Script.Temp.VoidKillSkySquid:Disconnect() end
    end
end)
SquidGroup:AddToggle("AutoRespawnOnFall", { Text = "Auto téléportation en chute", Default = false })
Toggles.AutoRespawnOnFall:OnChanged(function(v)
    if v then
        Script.Temp.AutoRespawnOnFall = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoRespawnOnFall.Value then Script.Temp.AutoRespawnOnFall:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                if hrp.Position.Y <= 950 then
                    hrp.CFrame = CFrame.new(Vector3.new(0,966,-6))
                end
            end
        end)
    else
        if Script.Temp.AutoRespawnOnFall then Script.Temp.AutoRespawnOnFall:Disconnect() end
    end
end)

local PentathlonGroup = Tabs.Jeux:AddRightGroupbox("Pentathlon", "gamepad")
PentathlonGroup:AddToggle("AutoAllMinis", { Text = "Auto terminer tous les mini-jeux", Default = false })
Toggles.AutoAllMinis:OnChanged(function(v)
    if v then
        Script.Temp.AutoAllMinis = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoAllMinis.Value then Script.Temp.AutoAllMinis:Disconnect() return end
            safeFireRemote("WinMini")
            safeFireRemote("CompleteMini")
            safeFireRemote("FinishPentathlon")
        end)
    else
        if Script.Temp.AutoAllMinis then Script.Temp.AutoAllMinis:Disconnect() end
    end
end)
PentathlonGroup:AddToggle("BoostAllStats", { Text = "Boost toutes les stats", Default = false })
Toggles.BoostAllStats:OnChanged(function(v)
    if v then
        Script.Temp.BoostAllStats = RunService.Heartbeat:Connect(function()
            if not Toggles.BoostAllStats.Value then Script.Temp.BoostAllStats:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.WalkSpeed = 35
                char.Humanoid.JumpPower = 80
            end
            local stamina = char and char:FindFirstChild("Stamina") or LocalPlayer:FindFirstChild("Stamina")
            if stamina and stamina:IsA("NumberValue") then stamina.Value = 100 end
        end)
    else
        if Script.Temp.BoostAllStats then Script.Temp.BoostAllStats:Disconnect() end
    end
end)
PentathlonGroup:AddToggle("AutoPathMini", { Text = "Chemin automatique vers objectifs", Default = false })
Toggles.AutoPathMini:OnChanged(function(v)
    if v then
        Script.Temp.AutoPathMini = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoPathMini.Value then Script.Temp.AutoPathMini:Disconnect() return end
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local objectives = Workspace:FindFirstChild("Objectives", true) or Workspace:FindFirstChild("MiniGames", true)
            if objectives then
                for _, obj in pairs(objectives:GetDescendants()) do
                    if obj:IsA("BasePart") and (obj.Name:find("Goal") or obj.Name:find("Finish")) then
                        safeTweenTeleport(obj.Position, 0.5)
                        break
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoPathMini then Script.Temp.AutoPathMini:Disconnect() end
    end
end)
PentathlonGroup:AddButton("Max Ddakji Strength", function()
    local PentathlonClient = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Games"):WaitForChild("PentathlonClient"))
    local function hookTarget(tbl)
        if rawget(tbl, "RunServerGame") and type(tbl.RunServerGame) == "function" and not tbl._hooked then
            tbl._hooked = true
            local original = tbl.RunServerGame
            tbl.RunServerGame = function(self, eventName, payload)
                if type(payload) ~= "table" then payload = {} end
                if eventName == "Thrown" and payload.Power ~= nil then payload.Power = 1 end
                return original(self, eventName, payload)
            end
        end
    end
    for _, v in pairs(PentathlonClient) do
        if type(v) == "function" then
            local success, upvalues = pcall(debug.getupvalues, v)
            if success and type(upvalues) == "table" then
                for _, upvalue in pairs(upvalues) do
                    if type(upvalue) == "table" then hookTarget(upvalue) end
                end
            end
        end
    end
end)
PentathlonGroup:AddButton("Perfect Stone Hit", function()
    local PentathlonClient = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Games"):WaitForChild("PentathlonClient"))
    local function hookTarget(tbl)
        if rawget(tbl, "RunServerGame") and type(tbl.RunServerGame) == "function" and not tbl._stone_hooked then
            tbl._stone_hooked = true
            local original = tbl.RunServerGame
            tbl.RunServerGame = function(self, eventName, payload)
                if type(payload) ~= "table" then payload = {} end
                if eventName == "Thrown" and payload.ThrowPower ~= nil then
                    payload.ThrowPower = "Perfect"
                    if self and self.Stand and self.Stand:FindFirstChild("Target") then
                        local origin = payload.Origin or workspace.CurrentCamera.CFrame.Position
                        local targetPos = self.Stand.Target.Position
                        payload.Direction = (targetPos - origin).Unit
                    end
                end
                return original(self, eventName, payload)
            end
        end
    end
    for _, v in pairs(PentathlonClient) do
        if type(v) == "function" then
            local success, upvalues = pcall(debug.getupvalues, v)
            if success and type(upvalues) == "table" then
                for _, upvalue in pairs(upvalues) do
                    if type(upvalue) == "table" then hookTarget(upvalue) end
                end
            end
        end
    end
end)
PentathlonGroup:AddToggle("AutoGonggi", { Text = "Auto Gonggi", Default = false })
Toggles.AutoGonggi:OnChanged(function(v)
    if v then
        Script.Temp.AutoGonggi = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoGonggi.Value then Script.Temp.AutoGonggi:Disconnect() return end
            local ui = LocalPlayer.PlayerGui:FindFirstChild("Gonggi")
            if ui then
                local qteScreen = ui:FindFirstChild("QTEScreen")
                if qteScreen and qteScreen.Visible then
                    local container = qteScreen:FindFirstChild("MainBar")
                    if container then
                        container = container:FindFirstChild("ButtonContents")
                        if container then
                            container = container:FindFirstChild("Inner")
                        end
                    end
                    local mobileButtons = ui:FindFirstChild("MobileButtons")
                    if container and mobileButtons then
                        for _, img in pairs(container:GetChildren()) do
                            if img:IsA("ImageLabel") and img.ImageTransparency < 0.1 then
                                local inputType = img:GetAttribute("InputType")
                                if inputType then
                                    local btn = mobileButtons:FindFirstChild(tostring(inputType))
                                    if btn then
                                        if getconnections then
                                            for _, conn in pairs(getconnections(btn.MouseButton1Click)) do conn:Fire() end
                                        else
                                            btn:Fire("MouseButton1Click")
                                        end
                                    end
                                end
                                break
                            end
                        end
                    end
                end
                local pentathlonMap = Workspace:FindFirstChild("PentathlonMap")
                if pentathlonMap then
                    for _, stone in pairs(pentathlonMap:GetDescendants()) do
                        if stone:IsA("BasePart") and (stone.Name:find("Stone") or stone.Name:find("Gonggi")) then
                            stone.Anchored = true
                            stone.CanCollide = false
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoGonggi then Script.Temp.AutoGonggi:Disconnect() end
    end
end)

local RebelGroup = Tabs.Jeux:AddRightGroupbox("Rebel", "flag")
RebelGroup:AddToggle("AutoKillGuards", { Text = "Auto tuer les gardes", Default = false })
Toggles.AutoKillGuards:OnChanged(function(v)
    if v then
        Script.Temp.AutoKillGuards = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoKillGuards.Value then Script.Temp.AutoKillGuards:Disconnect() return end
            local char = LocalPlayer.Character
            local gun = nil
            if char then
                for _, tool in pairs(char:GetChildren()) do
                    if tool:IsA("Tool") and (tool:GetAttribute("Gun") or string.lower(tool.Name):find("mp5")) then
                        gun = tool
                        break
                    end
                end
            end
            if not gun and LocalPlayer.Backpack then
                for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
                    if tool:IsA("Tool") and (tool:GetAttribute("Gun") or string.lower(tool.Name):find("mp5")) then
                        gun = tool
                        break
                    end
                end
            end
            if not gun then return end
            local live = Workspace:FindFirstChild("Live")
            if live then
                for _, enemy in pairs(live:GetChildren()) do
                    if enemy:IsA("Model") and enemy:FindFirstChild("Enemy") and not enemy:FindFirstChild("Dead") then
                        local isPlayer = false
                        for _, plr in pairs(Players:GetPlayers()) do
                            if plr.Name == enemy.Name then isPlayer = true break end
                        end
                        if not isPlayer then
                            local args = {
                                gun,
                                {
                                    ClientRayNormal = Vector3.new(0,1,0),
                                    FiredGun = true,
                                    SecondaryHitTargets = {},
                                    ClientRayInstance = Workspace:FindFirstChild("StairWalkWay") and Workspace.StairWalkWay:FindFirstChild("Part") or Workspace,
                                    ClientRayPosition = Vector3.new(0,0,0),
                                    bulletCF = CFrame.new(),
                                    HitTargets = { [enemy.Name] = "Head" },
                                    bulletSizeC = Vector3.new(0.01,0.01,5),
                                    NoMuzzleFX = true,
                                    FirePosition = Vector3.new(0,0,0)
                                }
                            }
                            safeFireRemote("FiredGunClient", unpack(args))
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoKillGuards then Script.Temp.AutoKillGuards:Disconnect() end
    end
end)
RebelGroup:AddToggle("InstantKillGuards", { Text = "Tuer instantanément les gardes", Default = false })
Toggles.InstantKillGuards:OnChanged(function(v)
    if v then
        Script.Temp.InstantKillGuards = RunService.Heartbeat:Connect(function()
            if not Toggles.InstantKillGuards.Value then Script.Temp.InstantKillGuards:Disconnect() return end
            local char = LocalPlayer.Character
            local gun = nil
            if char then
                for _, tool in pairs(char:GetChildren()) do
                    if tool:IsA("Tool") and (tool:GetAttribute("Gun") or string.lower(tool.Name):find("mp5")) then
                        gun = tool
                        break
                    end
                end
            end
            if not gun and LocalPlayer.Backpack then
                for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
                    if tool:IsA("Tool") and (tool:GetAttribute("Gun") or string.lower(tool.Name):find("mp5")) then
                        gun = tool
                        break
                    end
                end
            end
            if not gun then return end
            local live = Workspace:FindFirstChild("Live")
            if live then
                local enemies = {}
                for _, enemy in pairs(live:GetChildren()) do
                    if enemy:IsA("Model") and enemy:FindFirstChild("Enemy") and not enemy:FindFirstChild("Dead") then
                        local isPlayer = false
                        for _, plr in pairs(Players:GetPlayers()) do
                            if plr.Name == enemy.Name then isPlayer = true break end
                        end
                        if not isPlayer then table.insert(enemies, enemy.Name) end
                    end
                end
                if #enemies > 0 then
                    local args = {
                        gun,
                        {
                            ClientRayNormal = Vector3.new(0,1,0),
                            FiredGun = true,
                            SecondaryHitTargets = {},
                            ClientRayInstance = Workspace:FindFirstChild("StairWalkWay") and Workspace.StairWalkWay:FindFirstChild("Part") or Workspace,
                            ClientRayPosition = Vector3.new(0,0,0),
                            bulletCF = CFrame.new(),
                            HitTargets = {},
                            bulletSizeC = Vector3.new(0.01,0.01,5),
                            NoMuzzleFX = true,
                            FirePosition = Vector3.new(0,0,0)
                        }
                    }
                    for _, name in pairs(enemies) do
                        args[2].HitTargets[name] = "Head"
                    end
                    safeFireRemote("FiredGunClient", unpack(args))
                end
            end
        end)
    else
        if Script.Temp.InstantKillGuards then Script.Temp.InstantKillGuards:Disconnect() end
    end
end)
RebelGroup:AddToggle("InfiniteAmmo", { Text = "Munitions infinies", Default = false })
Toggles.InfiniteAmmo:OnChanged(function(v)
    if v then
        Script.Temp.InfiniteAmmo = RunService.Heartbeat:Connect(function()
            if not Toggles.InfiniteAmmo.Value then Script.Temp.InfiniteAmmo:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                for _, tool in pairs(char:GetChildren()) do
                    if tool:IsA("Tool") then
                        for _, obj in pairs(tool:GetDescendants()) do
                            if obj:IsA("NumberValue") and (obj.Name:lower():find("ammo") or obj.Name:lower():find("bullet")) then
                                obj.Value = math.huge
                            end
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.InfiniteAmmo then Script.Temp.InfiniteAmmo:Disconnect() end
    end
end)
RebelGroup:AddToggle("RapidFire", { Text = "Tir rapide", Default = false })
Toggles.RapidFire:OnChanged(function(v)
    if v then
        Script.Temp.RapidFire = RunService.Heartbeat:Connect(function()
            if not Toggles.RapidFire.Value then Script.Temp.RapidFire:Disconnect() return end
            local guns = ReplicatedStorage:FindFirstChild("Weapons") and ReplicatedStorage.Weapons:FindFirstChild("Guns")
            if guns then
                for _, gun in pairs(guns:GetChildren()) do
                    local fireRate = gun:FindFirstChild("FireRateCD")
                    if fireRate and fireRate:IsA("NumberValue") then
                        Script.Temp.OriginalFireRates[fireRate] = fireRate.Value
                        fireRate.Value = 0.01
                    end
                end
            end
        end)
    else
        if Script.Temp.RapidFire then Script.Temp.RapidFire:Disconnect() end
        for obj, val in pairs(Script.Temp.OriginalFireRates or {}) do
            if obj and obj.Parent then obj.Value = val end
        end
    end
end)
RebelGroup:AddToggle("GuardHitbox", { Text = "Hitbox + ESP Gardes", Default = false })
Toggles.GuardHitbox:OnChanged(function(v)
    if v then
        Script.Temp.GuardHitbox = RunService.Heartbeat:Connect(function()
            if not Toggles.GuardHitbox.Value then Script.Temp.GuardHitbox:Disconnect() return end
            local live = Workspace:FindFirstChild("Live")
            if live then
                for _, model in pairs(live:GetChildren()) do
                    if model:IsA("Model") and model:FindFirstChild("Humanoid") and not Players:FindFirstChild(model.Name) then
                        local root = model:FindFirstChild("HumanoidRootPart")
                        if root then
                            if not Script.Temp.GuardOriginalSizes[root] then
                                Script.Temp.GuardOriginalSizes[root] = root.Size
                            end
                            root.Size = Vector3.new(4.5,4.5,4.5)
                            root.Transparency = 0.4
                            root.Color = Color3.fromRGB(255,100,100)
                            root.Material = Enum.Material.Neon
                            root.CanCollide = false
                            if not Script.Temp.GuardESPObjects[model] then
                                local hl = Instance.new("Highlight")
                                hl.FillColor = Color3.fromRGB(255,100,100)
                                hl.OutlineColor = Color3.fromRGB(255,255,255)
                                hl.FillTransparency = 0.5
                                hl.Parent = model
                                Script.Temp.GuardESPObjects[model] = hl
                            end
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.GuardHitbox then Script.Temp.GuardHitbox:Disconnect() end
        for part, size in pairs(Script.Temp.GuardOriginalSizes or {}) do
            if part and part.Parent then part.Size = size end
        end
        for _, hl in pairs(Script.Temp.GuardESPObjects or {}) do hl:Destroy() end
        Script.Temp.GuardOriginalSizes = {}
        Script.Temp.GuardESPObjects = {}
    end
end)
RebelGroup:AddSlider("GuardHitboxSize", { Text = "Taille hitbox gardes", Default = 30, Min = 1, Max = 1000, Rounding = 1, Callback = function(v)
    if Toggles.GuardHitbox.Value then
        for _, model in pairs(Workspace.Live:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChild("HumanoidRootPart") then
                model.HumanoidRootPart.Size = Vector3.new(v, v, v)
            end
        end
    end
end})
RebelGroup:AddToggle("MakeGuardHitboxBigger", { Text = "Agrandir hitbox des gardes", Default = false })
Toggles.MakeGuardHitboxBigger:OnChanged(function(v)
    if v then
        Script.Temp.MakeGuardHitboxBigger = RunService.Heartbeat:Connect(function()
            if not Toggles.MakeGuardHitboxBigger.Value then Script.Temp.MakeGuardHitboxBigger:Disconnect() return end
            local live = Workspace:FindFirstChild("Live")
            if live then
                for _, model in pairs(live:GetChildren()) do
                    if model:IsA("Model") and model:FindFirstChild("Humanoid") and not Players:FindFirstChild(model.Name) then
                        local root = model:FindFirstChild("HumanoidRootPart")
                        if root then
                            root.Size = Vector3.new(Options.GuardHitboxSize and Options.GuardHitboxSize.Value or 4, 4, 4)
                            root.CanCollide = false
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.MakeGuardHitboxBigger then Script.Temp.MakeGuardHitboxBigger:Disconnect() end
    end
end)
RebelGroup:AddToggle("AutoSteal", { Text = "Vol automatique d'armes", Default = false })
Toggles.AutoSteal:OnChanged(function(v)
    if v then
        Script.Temp.AutoSteal = ProximityPromptService.PromptShown:Connect(function(prompt)
            if Toggles.AutoSteal.Value and prompt.Name == "StealPrompt" then
                prompt.HoldDuration = 0
                prompt:InputHoldBegin()
            end
        end)
    else
        if Script.Temp.AutoSteal then Script.Temp.AutoSteal:Disconnect() end
    end
end)
RebelGroup:AddToggle("GunMods", { Text = "Mods d'armes (taux de tir, spread, etc.)", Default = false })
Toggles.GunMods:OnChanged(function(v)
    if v then
        Script.Temp.GunMods = RunService.Heartbeat:Connect(function()
            if not Toggles.GunMods.Value then Script.Temp.GunMods:Disconnect() return end
            local guns = ReplicatedStorage:FindFirstChild("Weapons") and ReplicatedStorage.Weapons:FindFirstChild("Guns")
            if guns then
                for _, gun in pairs(guns:GetChildren()) do
                    if gun:FindFirstChild("Spread") then
                        if not Script.Temp.OriginalSpread[gun] then Script.Temp.OriginalSpread[gun] = gun.Spread.Value end
                        gun.Spread.Value = 0
                    end
                    if gun:FindFirstChild("FireRateCD") then
                        if not Script.Temp.OriginalFireRate[gun] then Script.Temp.OriginalFireRate[gun] = gun.FireRateCD.Value end
                        gun.FireRateCD.Value = 0.01
                    end
                    if gun:FindFirstChild("MaxBullets") then
                        if not Script.Temp.OriginalMaxBullets[gun] then Script.Temp.OriginalMaxBullets[gun] = gun.MaxBullets.Value end
                        gun.MaxBullets.Value = 999
                    end
                    if gun:FindFirstChild("ReloadingSpeed") then
                        if not Script.Temp.OriginalReloadSpeed[gun] then Script.Temp.OriginalReloadSpeed[gun] = gun.ReloadingSpeed.Value end
                        gun.ReloadingSpeed.Value = 0.01
                    end
                end
            end
        end)
    else
        if Script.Temp.GunMods then Script.Temp.GunMods:Disconnect() end
        for gun, val in pairs(Script.Temp.OriginalSpread or {}) do if gun and gun.Parent then gun.Spread.Value = val end end
        for gun, val in pairs(Script.Temp.OriginalFireRate or {}) do if gun and gun.Parent then gun.FireRateCD.Value = val end end
        for gun, val in pairs(Script.Temp.OriginalMaxBullets or {}) do if gun and gun.Parent then gun.MaxBullets.Value = val end end
        for gun, val in pairs(Script.Temp.OriginalReloadSpeed or {}) do if gun and gun.Parent then gun.ReloadingSpeed.Value = val end end
    end
end)
RebelGroup:AddButton("Amener tous les gardes", function()
    local live = Workspace:FindFirstChild("Live")
    if live then
        local guards = {}
        for _, model in pairs(live:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChild("Humanoid") and not Players:FindFirstChild(model.Name) then
                table.insert(guards, model)
            end
        end
        for i = 1, #guards do
            local guard = guards[i]
            local root = guard:FindFirstChild("HumanoidRootPart")
            if root and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local pos = LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(5 * (i - #guards/2), 0, 5 * (i - #guards/2))
                root.CFrame = CFrame.new(pos)
            end
        end
    end
end)

local AimbotGroup = Tabs.Jeux:AddRightGroupbox("Aimbot", "bow-arrow")
AimbotGroup:AddToggle("GuardAimbot", { Text = "Aimbot sur les gardes", Default = false })
AimbotGroup:AddToggle("PlayerAimbot", { Text = "Aimbot sur les joueurs", Default = false })
AimbotGroup:AddToggle("AimbotWallcheck", { Text = "Vérification des murs", Default = true })
AimbotGroup:AddSlider("AimSpeed", { Text = "Vitesse de visée", Default = 0.2, Min = 0.01, Max = 1, Rounding = 2 })
Toggles.GuardAimbot:OnChanged(function(v)
    if v then
        Script.Temp.Aimbot = RunService.RenderStepped:Connect(function()
            if not Toggles.GuardAimbot.Value and not Toggles.PlayerAimbot.Value then return end
            local cam = workspace.CurrentCamera
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local target = nil
            if Toggles.GuardAimbot.Value then
                local live = Workspace:FindFirstChild("Live")
                if live then
                    local closest = nil
                    local minDist = math.huge
                    for _, model in pairs(live:GetChildren()) do
                        if model:IsA("Model") and model:FindFirstChild("Humanoid") and not Players:FindFirstChild(model.Name) then
                            local root = model:FindFirstChild("HumanoidRootPart")
                            if root then
                                local canSee = true
                                if Toggles.AimbotWallcheck.Value then
                                    local ray = RaycastParams.new()
                                    ray.FilterDescendantsInstances = {char}
                                    local result = Workspace:Raycast(cam.CFrame.Position, (root.Position - cam.CFrame.Position).Unit * 500, ray)
                                    if result and not result.Instance:IsDescendantOf(model) then
                                        canSee = false
                                    end
                                end
                                if canSee then
                                    local dist = (root.Position - cam.CFrame.Position).Magnitude
                                    if dist < minDist then
                                        minDist = dist
                                        closest = root
                                    end
                                end
                            end
                        end
                    end
                    target = closest
                end
            end
            if Toggles.PlayerAimbot.Value and not target then
                local closest = nil
                local minDist = math.huge
                for _, plr in pairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                        local root = plr.Character.HumanoidRootPart
                        local canSee = true
                        if Toggles.AimbotWallcheck.Value then
                            local ray = RaycastParams.new()
                            ray.FilterDescendantsInstances = {char}
                            local result = Workspace:Raycast(cam.CFrame.Position, (root.Position - cam.CFrame.Position).Unit * 500, ray)
                            if result and not result.Instance:IsDescendantOf(plr.Character) then
                                canSee = false
                            end
                        end
                        if canSee then
                            local dist = (root.Position - cam.CFrame.Position).Magnitude
                            if dist < minDist then
                                minDist = dist
                                closest = root
                            end
                        end
                    end
                end
                target = closest
            end
            if target then
                local look = (target.Position - cam.CFrame.Position).Unit
                cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, cam.CFrame.Position + look), Options.AimSpeed.Value)
            end
        end)
    else
        if Script.Temp.Aimbot then Script.Temp.Aimbot:Disconnect() end
    end
end)
Toggles.PlayerAimbot:OnChanged(function(v)
    if v then
        if not Script.Temp.Aimbot then
            Toggles.GuardAimbot:SetValue(true)
        end
    end
end)

local AutoShootGroup = Tabs.Jeux:AddRightGroupbox("Tir automatique", "target")
AutoShootGroup:AddToggle("AutoShoot", { Text = "Tir automatique", Default = false })
Toggles.AutoShoot:OnChanged(function(v)
    if v then
        Script.Temp.AutoShoot = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoShoot.Value then Script.Temp.AutoShoot:Disconnect() return end
            local char = LocalPlayer.Character
            if not char then return end
            local gun = nil
            for _, tool in pairs(char:GetChildren()) do
                if tool:IsA("Tool") and (tool:GetAttribute("Gun") or string.lower(tool.Name):find("mp5")) then
                    gun = tool
                    break
                end
            end
            if not gun then return end
            local live = Workspace:FindFirstChild("Live")
            if live then
                for _, enemy in pairs(live:GetChildren()) do
                    if enemy:IsA("Model") and enemy:FindFirstChild("Humanoid") and not Players:FindFirstChild(enemy.Name) then
                        local root = enemy:FindFirstChild("HumanoidRootPart")
                        if root then
                            local args = {
                                gun,
                                {
                                    ClientRayNormal = Vector3.new(0,1,0),
                                    FiredGun = true,
                                    SecondaryHitTargets = {},
                                    ClientRayInstance = Workspace:FindFirstChild("StairWalkWay") and Workspace.StairWalkWay:FindFirstChild("Part") or Workspace,
                                    ClientRayPosition = root.Position,
                                    bulletCF = CFrame.new(),
                                    HitTargets = { [enemy.Name] = "Head" },
                                    bulletSizeC = Vector3.new(0.01,0.01,5),
                                    NoMuzzleFX = true,
                                    FirePosition = char.HumanoidRootPart.Position
                                }
                            }
                            safeFireRemote("FiredGunClient", unpack(args))
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoShoot then Script.Temp.AutoShoot:Disconnect() end
    end
end)

-- =====================================================================
-- ONGLET VISUELS (ESP, tracers, highlights)
-- =====================================================================
local VisualGroup = Tabs.Visuels:AddLeftGroupbox("ESP", "eye")
VisualGroup:AddToggle("PlayerESP", { Text = "ESP Joueurs", Default = false })
VisualGroup:AddToggle("SeekerESP", { Text = "ESP Chercheurs", Default = false })
VisualGroup:AddToggle("HiderESP", { Text = "ESP Cacheurs", Default = false })
VisualGroup:AddToggle("KeyESP", { Text = "ESP Clés", Default = false })
VisualGroup:AddToggle("DoorESP", { Text = "ESP Portes", Default = false })
VisualGroup:AddToggle("DollESP", { Text = "ESP Poupée (RLGL)", Default = false })
Toggles.DollESP:OnChanged(function(v)
    if v then
        local doll = Workspace:FindFirstChild("Doll", true) or Workspace:FindFirstChild("RedLightDoll", true)
        if doll then
            local hl = Instance.new("Highlight")
            hl.FillColor = Color3.fromRGB(255,0,0)
            hl.OutlineColor = Color3.fromRGB(255,255,255)
            hl.Parent = doll
            Script.Temp.DollESP = hl
        end
    else
        if Script.Temp.DollESP then Script.Temp.DollESP:Destroy() end
    end
end)
VisualGroup:AddToggle("TeamESP", { Text = "ESP des équipes", Default = false })
Toggles.TeamESP:OnChanged(function(v)
    if v then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character then
                local hl = Instance.new("Highlight")
                hl.FillColor = plr.Team and plr.Team.TeamColor.Color or Color3.fromRGB(255,255,0)
                hl.OutlineColor = Color3.fromRGB(255,255,255)
                hl.Parent = plr.Character
                Script.Temp.TeamESP[plr] = hl
            end
        end
    else
        for _, hl in pairs(Script.Temp.TeamESP or {}) do hl:Destroy() end
        Script.Temp.TeamESP = {}
    end
end)
VisualGroup:AddToggle("BalloonESP", { Text = "ESP des ballons", Default = false })
Toggles.BalloonESP:OnChanged(function(v)
    if v then
        Script.Temp.BalloonESP = RunService.Heartbeat:Connect(function()
            if not Toggles.BalloonESP.Value then Script.Temp.BalloonESP:Disconnect() return end
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name:lower():find("balloon") and obj:IsA("BasePart") then
                    if not obj:FindFirstChild("BalloonHighlight") then
                        local hl = Instance.new("Highlight")
                        hl.Name = "BalloonHighlight"
                        hl.FillColor = Color3.fromRGB(255,200,0)
                        hl.Parent = obj
                    end
                end
            end
        end)
    else
        if Script.Temp.BalloonESP then Script.Temp.BalloonESP:Disconnect() end
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Highlight") and obj.Name == "BalloonHighlight" then obj:Destroy() end
        end
    end
end)
VisualGroup:AddToggle("ESPGlasses", { Text = "Étiquettes des dalles (Sûr/Faux)", Default = false })
Toggles.ESPGlasses:OnChanged(function(v)
    if v then
        Script.Temp.ESPGlasses = RunService.Heartbeat:Connect(function()
            if not Toggles.ESPGlasses.Value then Script.Temp.ESPGlasses:Disconnect() return end
            local glassFolder = Workspace:FindFirstChild("GlassBridge", true) or Workspace:FindFirstChild("Bridge", true)
            if glassFolder then
                for _, glass in pairs(glassFolder:GetDescendants()) do
                    if glass:IsA("BasePart") and glass.Name:lower():find("glass") then
                        if not glass:FindFirstChild("ESPGlassLabel") then
                            local bg = Instance.new("BillboardGui")
                            bg.Name = "ESPGlassLabel"
                            bg.Parent = glass
                            bg.AlwaysOnTop = true
                            bg.Size = UDim2.new(0, 50, 0, 50)
                            bg.StudsOffset = Vector3.new(0, 2, 0)
                            local label = Instance.new("TextLabel")
                            label.Parent = bg
                            label.Size = UDim2.new(1, 0, 1, 0)
                            label.BackgroundTransparency = 1
                            label.TextScaled = true
                            label.Font = Enum.Font.SourceSansBold
                            if glass.CanCollide then
                                label.Text = "SAFE"
                                label.TextColor3 = Color3.fromRGB(0,255,0)
                            else
                                label.Text = "FAKE"
                                label.TextColor3 = Color3.fromRGB(255,0,0)
                            end
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.ESPGlasses then Script.Temp.ESPGlasses:Disconnect() end
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("BillboardGui") and obj.Name == "ESPGlassLabel" then obj:Destroy() end
        end
    end
end)
VisualGroup:AddToggle("ESPMiniObjectives", { Text = "ESP objectifs (Pentathlon)", Default = false })
Toggles.ESPMiniObjectives:OnChanged(function(v)
    if v then
        local objectives = Workspace:FindFirstChild("Objectives", true) or Workspace:FindFirstChild("MiniGames", true)
        if objectives then
            for _, obj in pairs(objectives:GetDescendants()) do
                if obj:IsA("BasePart") then
                    local hl = Instance.new("Highlight")
                    hl.FillColor = Color3.fromRGB(255,255,0)
                    hl.OutlineColor = Color3.fromRGB(255,255,255)
                    hl.Parent = obj
                    Script.Temp.MiniObjESP[obj] = hl
                end
            end
        end
    else
        for _, hl in pairs(Script.Temp.MiniObjESP or {}) do hl:Destroy() end
        Script.Temp.MiniObjESP = {}
    end
end)
VisualGroup:AddToggle("HighlightGlass", { Text = "Surligner les dalles correctes", Default = false })
Toggles.HighlightGlass:OnChanged(function(v)
    if v then
        Script.Temp.HighlightGlass = RunService.Heartbeat:Connect(function()
            if not Toggles.HighlightGlass.Value then Script.Temp.HighlightGlass:Disconnect() return end
            for _, glass in pairs(Workspace:GetDescendants()) do
                if glass.Name:lower():find("glass") or glass.Name:lower():find("bridge") then
                    if glass:IsA("BasePart") then
                        if glass.CanCollide == false or glass.Transparency > 0.5 then
                            glass.Color = Color3.fromRGB(255,0,0)
                        else
                            glass.Color = Color3.fromRGB(0,255,0)
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.HighlightGlass then Script.Temp.HighlightGlass:Disconnect() end
    end
end)
VisualGroup:AddToggle("PerfectShapeHighlight", { Text = "Surligner la forme parfaite (Dalgona)", Default = false })
Toggles.PerfectShapeHighlight:OnChanged(function(v)
    if v then
        local shapes = Workspace:FindFirstChild("DalgonaShapes", true) or Workspace:FindFirstChild("Shapes", true)
        if shapes then
            for _, shape in pairs(shapes:GetDescendants()) do
                if shape:IsA("BasePart") then
                    shape.Material = Enum.Material.Neon
                    shape.Transparency = 0
                    shape.BrickColor = BrickColor.new("Lime green")
                end
            end
        end
    else
        local shapes = Workspace:FindFirstChild("DalgonaShapes", true) or Workspace:FindFirstChild("Shapes", true)
        if shapes then
            for _, shape in pairs(shapes:GetDescendants()) do
                if shape:IsA("BasePart") then
                    shape.Material = Enum.Material.Plastic
                    shape.Transparency = 0
                end
            end
        end
    end
end)
VisualGroup:AddToggle("HCGlassESP", { Text = "ESP pont de verre (HC)", Default = false })
Toggles.HCGlassESP:OnChanged(function(v)
    if v then
        Script.Temp.HCGlassESP = RunService.Heartbeat:Connect(function()
            if not Toggles.HCGlassESP.Value then Script.Temp.HCGlassESP:Disconnect() return end
            local gh = Workspace:FindFirstChild("GlassBridge") and Workspace.GlassBridge:FindFirstChild("GlassHolder")
            if gh then
                for _, l in pairs(gh:GetChildren()) do
                    for _, gm in pairs(l:GetChildren()) do
                        if gm:IsA("Model") and gm.PrimaryPart then
                            local isBreakable = gm.PrimaryPart:GetAttribute("exploitingisevil") == true
                            local color = isBreakable and Color3.fromRGB(255,0,0) or Color3.fromRGB(0,255,0)
                            local hl = gm:FindFirstChild("HCGlassHighlight")
                            if not hl then
                                hl = Instance.new("Highlight")
                                hl.Name = "HCGlassHighlight"
                                hl.FillColor = color
                                hl.FillTransparency = 0.5
                                hl.OutlineTransparency = 0.3
                                hl.Parent = gm
                            end
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.HCGlassESP then Script.Temp.HCGlassESP:Disconnect() end
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Highlight") and obj.Name == "HCGlassHighlight" then obj:Destroy() end
        end
    end
end)
VisualGroup:AddToggle("Tracers", { Text = "Tracers", Default = false })
Toggles.Tracers:OnChanged(function(v)
    if v then
        if not Drawing then
            Library:Notify("Votre exécuteur ne supporte pas Drawing API", 3)
            Toggles.Tracers:SetValue(false)
            return
        end
        Script.Temp.Tracers = RunService.RenderStepped:Connect(function()
            if not Toggles.Tracers.Value then Script.Temp.Tracers:Disconnect() return end
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local root = plr.Character.HumanoidRootPart
                    local screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
                    if onScreen then
                        if not Script.Temp.TracerLines[plr] then
                            local line = Drawing.new("Line")
                            line.Thickness = 2
                            line.Color = Color3.fromRGB(0,255,0)
                            Script.Temp.TracerLines[plr] = line
                        end
                        Script.Temp.TracerLines[plr].From = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y)
                        Script.Temp.TracerLines[plr].To = Vector2.new(screenPos.X, screenPos.Y)
                        Script.Temp.TracerLines[plr].Visible = true
                    else
                        if Script.Temp.TracerLines[plr] then
                            Script.Temp.TracerLines[plr].Visible = false
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.Tracers then Script.Temp.Tracers:Disconnect() end
        for _, line in pairs(Script.Temp.TracerLines or {}) do line:Remove() end
        Script.Temp.TracerLines = {}
    end
end)

-- =====================================================================
-- ONGLET EXTRA (Fonctionnalités supplémentaires)
-- =====================================================================
local ExtraGroup = Tabs.Extra:AddLeftGroupbox("Divers", "star")
ExtraGroup:AddToggle("GhostMode", { Text = "Mode Fantôme (visuel)", Default = false })
Toggles.GhostMode:OnChanged(function(v)
    if v then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                part.Transparency = 0.8
                part.Material = Enum.Material.Neon
            end
        end
    else
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Transparency = 0
                part.Material = Enum.Material.Plastic
            end
        end
    end
end)
ExtraGroup:AddToggle("StaminaInfinite", { Text = "Endurance infinie", Default = false })
Toggles.StaminaInfinite:OnChanged(function(v)
    if v then
        Script.Temp.StaminaLoop = RunService.Heartbeat:Connect(function()
            if not Toggles.StaminaInfinite.Value then Script.Temp.StaminaLoop:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                local stam = char:FindFirstChild("StaminaVal")
                if stam then stam.Value = 100 end
            end
        end)
    else
        if Script.Temp.StaminaLoop then Script.Temp.StaminaLoop:Disconnect() end
    end
end)
ExtraGroup:AddToggle("GodModeGeneral", { Text = "Dieu (santé infinie)", Default = false })
Toggles.GodModeGeneral:OnChanged(function(v)
    if v then
        Script.Temp.GodModeGeneral = RunService.Heartbeat:Connect(function()
            if not Toggles.GodModeGeneral.Value then Script.Temp.GodModeGeneral:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.MaxHealth = 999999
                char.Humanoid.Health = 999999
            end
        end)
    else
        if Script.Temp.GodModeGeneral then Script.Temp.GodModeGeneral:Disconnect() end
    end
end)
ExtraGroup:AddToggle("KillAuraGeneral", { Text = "Kill aura général", Default = false })
Toggles.KillAuraGeneral:OnChanged(function(v)
    if v then
        Script.Temp.KillAuraGeneral = RunService.Heartbeat:Connect(function()
            if not Toggles.KillAuraGeneral.Value then Script.Temp.KillAuraGeneral:Disconnect() return end
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (plr.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if dist < 15 then
                        plr.Character.Humanoid.Health = 0
                    end
                end
            end
        end)
    else
        if Script.Temp.KillAuraGeneral then Script.Temp.KillAuraGeneral:Disconnect() end
    end
end)
ExtraGroup:AddToggle("KillAll", { Text = "Tuer tous les joueurs (un par un)", Default = false })
Toggles.KillAll:OnChanged(function(v)
    if v then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
                plr.Character.Humanoid.Health = 0
                task.wait(0.5)
            end
        end
        Toggles.KillAll:SetValue(false)
    end
end)
ExtraGroup:AddToggle("FreeVIP", { Text = "VIP gratuit", Default = false })
Toggles.FreeVIP:OnChanged(function(v)
    if v then
        LocalPlayer:SetAttribute("__OwnsVIPGamepass", true)
        Library:Notify("VIP débloqué ! (visuel)", 3)
    end
end)
ExtraGroup:AddToggle("FreeLighter", { Text = "Briquet gratuit", Default = false })
Toggles.FreeLighter:OnChanged(function(v)
    LocalPlayer:SetAttribute("HasLighter", v)
end)
ExtraGroup:AddToggle("CustomLevel", { Text = "Niveau personnalisé", Default = false })
Toggles.CustomLevel:OnChanged(function(v)
    if v then
        LocalPlayer:SetAttribute("_CurrentLevel", 999)
        Library:Notify("Niveau défini à 999 ! (visuel)", 3)
    end
end)
ExtraGroup:AddToggle("CustomWin", { Text = "Victoire personnalisée", Default = false })
Toggles.CustomWin:OnChanged(function(v)
    if v then
        LocalPlayer:SetAttribute("_GameWins", 9999)
        Library:Notify("Victoires définies à 9999 ! (visuel)", 3)
    end
end)
ExtraGroup:AddToggle("CustomWinstreak", { Text = "Série de victoires personnalisée", Default = false })
Toggles.CustomWinstreak:OnChanged(function(v)
    if v then
        LocalPlayer:SetAttribute("_ConsecutiveWins", 999)
    end
end)
ExtraGroup:AddToggle("FreeTitle", { Text = "Titre personnalisé (visuel)", Default = false })
Toggles.FreeTitle:OnChanged(function(v)
    if v then
        LocalPlayer:SetAttribute("_CurrentTitle", "Rich Billionaire")
    end
end)
ExtraGroup:AddDropdown("TitleSelect", { Text = "Choisir un titre", Values = {"Rich Billionaire","Fallen Angel","Zeus","The Chosen One","Frontman","Tanos"}, Default = "Rich Billionaire", Callback = function(v)
    if Toggles.FreeTitle.Value then
        LocalPlayer:SetAttribute("_CurrentTitle", v)
    end
end})
ExtraGroup:AddToggle("PhantomDash", { Text = "Phantom Dash", Default = false })
Toggles.PhantomDash:OnChanged(function(v)
    if v then
        Script.Temp.PhantomDash = RunService.Heartbeat:Connect(function()
            if not Toggles.PhantomDash.Value then Script.Temp.PhantomDash:Disconnect() return end
            UserInputService.InputBegan:Connect(function(input)
                if input.KeyCode == Enum.KeyCode.Q and LocalPlayer.Character then
                    local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local moveDir = hrp.CFrame.LookVector
                        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = -moveDir end
                        hrp.CFrame = hrp.CFrame + moveDir * Options.PhantomDashDistance and Options.PhantomDashDistance.Value or 15
                    end
                end
            end)
        end)
    else
        if Script.Temp.PhantomDash then Script.Temp.PhantomDash:Disconnect() end
    end
end)
ExtraGroup:AddSlider("PhantomDashDistance", { Text = "Distance du dash", Default = 15, Min = 5, Max = 50, Rounding = 1 })
ExtraGroup:AddSlider("PhantomDashCooldown", { Text = "Recharge (secondes)", Default = 1, Min = 0.5, Max = 5, Rounding = 1 })
ExtraGroup:AddToggle("Desync", { Text = "Désynchronisation (Desync)", Default = false })
if pcall(function() return raknet and raknet.add_send_hook end) then
    Toggles.Desync:OnChanged(function(v)
        if v then
            if not Script.Temp.DesyncHooked then
                raknet.add_send_hook(function(packet)
                    if packet.PacketId == 0x1B then
                        local buf = packet.AsBuffer
                        if buffer and buffer.writeu32 then
                            buffer.writeu32(buf, 1, 0xFFFFFFFF)
                            packet:SetData(buf)
                        end
                    end
                end)
                Script.Temp.DesyncHooked = true
            end
        else
            if Script.Temp.DesyncHooked then
                raknet.remove_send_hook()
                Script.Temp.DesyncHooked = false
            end
        end
    end)
end
ExtraGroup:AddToggle("Quicksilver", { Text = "Quicksilver (vitesse croissante)", Default = false })
Toggles.Quicksilver:OnChanged(function(v)
    if v then
        Script.Temp.QuicksilverSpeed = 32
        Script.Temp.QuicksilverDirection = 1
        Script.Temp.Quicksilver = RunService.Heartbeat:Connect(function()
            if not Toggles.Quicksilver.Value then Script.Temp.Quicksilver:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                local hum = char.Humanoid
                if tick() - (Script.Temp.QuicksilverLastTick or 0) > 4 then
                    Script.Temp.QuicksilverSpeed = Script.Temp.QuicksilverSpeed + 0.5 * Script.Temp.QuicksilverDirection
                    if Script.Temp.QuicksilverSpeed >= 100 then
                        Script.Temp.QuicksilverSpeed = 100
                        Script.Temp.QuicksilverDirection = -1
                    elseif Script.Temp.QuicksilverSpeed <= 32 then
                        Script.Temp.QuicksilverSpeed = 32
                        Script.Temp.QuicksilverDirection = 1
                    end
                    hum.WalkSpeed = Script.Temp.QuicksilverSpeed
                    Script.Temp.QuicksilverLastTick = tick()
                end
            end
        end)
    else
        if Script.Temp.Quicksilver then Script.Temp.Quicksilver:Disconnect() end
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then char.Humanoid.WalkSpeed = Options.WalkSpeed.Value or 16 end
    end
end)
ExtraGroup:AddToggle("ParkourArtist", { Text = "Parkour Artist (visuel)", Default = false })
Toggles.ParkourArtist:OnChanged(function(v)
    if v then
        LocalPlayer:SetAttribute("_EquippedPower", "PARKOUR ARTIST")
    else
        LocalPlayer:SetAttribute("_EquippedPower", nil)
    end
end)
ExtraGroup:AddToggle("FreeDash", { Text = "Débloquer le dash (visuel)", Default = false })
Toggles.FreeDash:OnChanged(function(v)
    if v then
        LocalPlayer:SetAttribute("HasDash", true)
    end
end)
ExtraGroup:AddToggle("UnlockDash", { Text = "Débloquer le dash (visuel)", Default = false })
Toggles.UnlockDash:OnChanged(function(v)
    if v then
        Library:Notify("Dash débloqué ! (visuel)", 3)
    end
end)
ExtraGroup:AddToggle("PhantomPower", { Text = "Pouvoir fantôme (visuel)", Default = false })
Toggles.PhantomPower:OnChanged(function(v)
    if v then
        Library:Notify("Pouvoir fantôme équipé ! (visuel)", 3)
    end
end)
ExtraGroup:AddToggle("EmotesUnlock", { Text = "Débloquer toutes les émotes", Default = false })
Toggles.EmotesUnlock:OnChanged(function(v)
    if v then
        Library:Notify("Émotes débloquées ! (visuel)", 3)
    end
end)
ExtraGroup:AddToggle("FPSBoost", { Text = "Boost FPS", Default = false })
Toggles.FPSBoost:OnChanged(function(v)
    if v then
        Lighting.GlobalShadows = false
        Lighting.Brightness = 1
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
                obj.Enabled = false
            end
        end
    else
        Lighting.GlobalShadows = true
        Lighting.Brightness = 2
    end
end)
ExtraGroup:AddToggle("LowGFX", { Text = "Bas graphismes (performance)", Default = false })
Toggles.LowGFX:OnChanged(function(v)
    if v then
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.FogStart = 9e9
        for _, part in pairs(Workspace:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Material = Enum.Material.SmoothPlastic
                part.Reflectance = 0
            end
        end
    else
        Lighting.GlobalShadows = true
        Lighting.FogEnd = 10000
        Lighting.FogStart = 0
    end
end)
ExtraGroup:AddToggle("DisableEffects", { Text = "Désactiver les effets", Default = false })
Toggles.DisableEffects:OnChanged(function(v)
    if v then
        local effects = Workspace:FindFirstChild("Effects")
        if effects then
            effects:ClearAllChildren()
            Script.Temp.DisableEffects = effects.ChildAdded:Connect(function(child)
                if child.ClassName ~= "Folder" then child:Destroy() end
            end)
        end
    else
        if Script.Temp.DisableEffects then Script.Temp.DisableEffects:Disconnect() end
    end
end)
ExtraGroup:AddButton("Nettoyer les effets", function()
    local effects = Workspace:FindFirstChild("Effects")
    if effects then
        for _, v in pairs(effects:GetDescendants()) do
            if v.ClassName ~= "Folder" then v:Destroy() end
        end
    end
end)

-- =====================================================================
-- ONGLET DIVERS (Utilitaires supplémentaires)
-- =====================================================================
local DiversGroup = Tabs.Divers:AddLeftGroupbox("Divers", "folder")
DiversGroup:AddToggle("AntiAFK", { Text = "Anti-AFK (VirtualUser)", Default = true })
DiversGroup:AddToggle("AutoSkipDialog", { Text = "Sauter automatiquement les dialogues", Default = false })
Toggles.AutoSkipDialog:OnChanged(function(v)
    if v then
        Script.Temp.AutoSkipDialog = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoSkipDialog.Value then Script.Temp.AutoSkipDialog:Disconnect() return end
            if LocalPlayer:GetAttribute("_DialogueOpen") then
                safeFireRemote("DialogueRemote", "Skipped")
            end
        end)
    else
        if Script.Temp.AutoSkipDialog then Script.Temp.AutoSkipDialog:Disconnect() end
    end
end)
DiversGroup:AddToggle("AutoVote", { Text = "Vote automatique", Default = false })
Toggles.AutoVote:OnChanged(function(v)
    if v then
        Script.Temp.AutoVote = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoVote.Value then Script.Temp.AutoVote:Disconnect() return end
            local vote = Options.VoteOption and Options.VoteOption.Value or "KeepPlaying"
            safeFireRemote("ExtraTemporaryRemote", { Voting = vote })
        end)
    else
        if Script.Temp.AutoVote then Script.Temp.AutoVote:Disconnect() end
    end
end)
Options.VoteOption = DiversGroup:AddDropdown("VoteOption", { Text = "Option de vote", Values = {"StopPlaying", "KeepPlaying"}, Default = "KeepPlaying" })
DiversGroup:AddToggle("AutoRollPowers", { Text = "Lancer automatiquement les pouvoirs", Default = false })
Toggles.AutoRollPowers:OnChanged(function(v)
    if v then
        Script.Temp.AutoRollPowers = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoRollPowers.Value then Script.Temp.AutoRollPowers:Disconnect() return end
            safeFireRemote("RollPower")
            safeFireRemote("SpinPower")
        end)
    else
        if Script.Temp.AutoRollPowers then Script.Temp.AutoRollPowers:Disconnect() end
    end
end)
DiversGroup:AddToggle("AutoCollectBandage", { Text = "Collecter automatiquement les bandages", Default = false })
Toggles.AutoCollectBandage:OnChanged(function(v)
    if v then
        Script.Temp.AutoCollectBandage = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoCollectBandage.Value then Script.Temp.AutoCollectBandage:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local effects = Workspace:FindFirstChild("Effects")
                if effects then
                    for _, obj in pairs(effects:GetChildren()) do
                        if obj.Name == "DroppedBandage" and obj:FindFirstChild("Handle") then
                            safeTweenTeleport(obj.Handle.Position + Vector3.new(0,3,0))
                            break
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoCollectBandage then Script.Temp.AutoCollectBandage:Disconnect() end
    end
end)
DiversGroup:AddToggle("AutoCollectFlashbang", { Text = "Collecter automatiquement les flashbangs", Default = false })
Toggles.AutoCollectFlashbang:OnChanged(function(v)
    if v then
        Script.Temp.AutoCollectFlashbang = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoCollectFlashbang.Value then Script.Temp.AutoCollectFlashbang:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local effects = Workspace:FindFirstChild("Effects")
                if effects then
                    for _, obj in pairs(effects:GetChildren()) do
                        if obj.Name == "DroppedFlashbang" and obj:FindFirstChild("Stun Grenade") then
                            safeTweenTeleport(obj["Stun Grenade"].Position + Vector3.new(0,3,0))
                            break
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoCollectFlashbang then Script.Temp.AutoCollectFlashbang:Disconnect() end
    end
end)
DiversGroup:AddToggle("AutoCollectGrenade", { Text = "Collecter automatiquement les grenades", Default = false })
Toggles.AutoCollectGrenade:OnChanged(function(v)
    if v then
        Script.Temp.AutoCollectGrenade = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoCollectGrenade.Value then Script.Temp.AutoCollectGrenade:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local effects = Workspace:FindFirstChild("Effects")
                if effects then
                    for _, obj in pairs(effects:GetChildren()) do
                        if obj.Name == "DroppedGrenade" and obj:FindFirstChild("Handle") then
                            safeTweenTeleport(obj.Handle.Position + Vector3.new(0,3,0))
                            break
                        end
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoCollectGrenade then Script.Temp.AutoCollectGrenade:Disconnect() end
    end
end)
DiversGroup:AddToggle("AutoPopBalloons", { Text = "Éclater automatiquement les ballons", Default = false })
Toggles.AutoPopBalloons:OnChanged(function(v)
    if v then
        Script.Temp.AutoPopBalloons = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoPopBalloons.Value then Script.Temp.AutoPopBalloons:Disconnect() return end
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name:lower():find("balloon") and obj:IsA("BasePart") then
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        firetouchinterest(LocalPlayer.Character.HumanoidRootPart, obj, 0)
                        firetouchinterest(LocalPlayer.Character.HumanoidRootPart, obj, 1)
                    end
                end
            end
        end)
    else
        if Script.Temp.AutoPopBalloons then Script.Temp.AutoPopBalloons:Disconnect() end
    end
end)
DiversGroup:AddToggle("AutoWinGeneral", { Text = "Auto-victoire (tous les jeux)", Default = false })
Toggles.AutoWinGeneral:OnChanged(function(v)
    if v then
        Script.Temp.AutoWinGeneral = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoWinGeneral.Value then Script.Temp.AutoWinGeneral:Disconnect() return end
            local game = Workspace.Values and Workspace.Values.CurrentGame and Workspace.Values.CurrentGame.Value
            if game == "RedLightGreenLight" then WinRLGL()
            elseif game == "JumpRope" then WinJumpRope()
            elseif game == "GlassBridge" then WinGlassBridge()
            elseif game == "Dalgona" then CompleteDalgona()
            end
        end)
    else
        if Script.Temp.AutoWinGeneral then Script.Temp.AutoWinGeneral:Disconnect() end
    end
end)
DiversGroup:AddToggle("AutoNextGame", { Text = "Passer automatiquement au jeu suivant", Default = false })
Toggles.AutoNextGame:OnChanged(function(v)
    if v then
        Script.Temp.AutoNextGame = RunService.Heartbeat:Connect(function()
            if not Toggles.AutoNextGame.Value then Script.Temp.AutoNextGame:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                if (hrp.Position - Vector3.new(-214.30,186.86,242.64)).Magnitude <= 80 then
                    safeFireRemote("TemporaryReachedBindable")
                end
            end
        end)
    else
        if Script.Temp.AutoNextGame then Script.Temp.AutoNextGame:Disconnect() end
    end
end)
DiversGroup:AddToggle("SafePlaceLowHealth", { Text = "Téléporter en sécurité en cas de faible santé", Default = false })
Toggles.SafePlaceLowHealth:OnChanged(function(v)
    if v then
        Script.Temp.SafePlaceLowHealth = RunService.Heartbeat:Connect(function()
            if not Toggles.SafePlaceLowHealth.Value then Script.Temp.SafePlaceLowHealth:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                if char.Humanoid.Health <= 30 then
                    safeTweenTeleport(Vector3.new(0, 100, 0))
                end
            end
        end)
    else
        if Script.Temp.SafePlaceLowHealth then Script.Temp.SafePlaceLowHealth:Disconnect() end
    end
end)
DiversGroup:AddToggle("Ambience", { Text = "Ambiance (nuit + flou)", Default = false })
Toggles.Ambience:OnChanged(function(v)
    if v then
        Lighting.TimeOfDay = "22:00:00"
        Script.Temp.Ambience = Lighting.Changed:Connect(function(property)
            if property == "TimeOfDay" and Toggles.Ambience.Value then
                Lighting.TimeOfDay = "22:00:00"
            end
        end)
        local blur = Instance.new("BlurEffect")
        blur.Parent = camera
        Script.Temp.AmbienceBlur = blur
        Script.Temp.AmbienceLoop = RunService.Heartbeat:Connect(function()
            if Toggles.Ambience.Value and camera then
                local speed = camera.CFrame.LookVector - (Script.Temp.LastCamVector or camera.CFrame.LookVector)
                blur.Size = speed.Magnitude * 50
                Script.Temp.LastCamVector = camera.CFrame.LookVector
            end
        end)
    else
        if Script.Temp.Ambience then Script.Temp.Ambience:Disconnect() end
        if Script.Temp.AmbienceBlur then Script.Temp.AmbienceBlur:Destroy() end
        if Script.Temp.AmbienceLoop then Script.Temp.AmbienceLoop:Disconnect() end
        Lighting.TimeOfDay = "12:00:00"
    end
end)
DiversGroup:AddToggle("FOVChanger", { Text = "Changer le FOV", Default = false })
Toggles.FOVChanger:OnChanged(function(v)
    if v then
        camera.FieldOfView = 120
        Script.Temp.FOV = camera:GetPropertyChangedSignal("FieldOfView"):Connect(function()
            if Toggles.FOVChanger.Value then camera.FieldOfView = 120 end
        end)
    else
        if Script.Temp.FOV then Script.Temp.FOV:Disconnect() end
        camera.FieldOfView = 70
    end
end)
DiversGroup:AddToggle("FreeCam", { Text = "Caméra libre", Default = false })
Toggles.FreeCam:OnChanged(function(v)
    if v then
        local cam = Workspace.CurrentCamera
        Script.Temp.OriginalCameraType = cam.CameraType
        Script.Temp.OriginalCameraSubject = cam.CameraSubject
        cam.CameraType = Enum.CameraType.Scriptable
        Script.Temp.FreeCamCFrame = cam.CFrame
        Script.Temp.FreeCamKeys = {W=false, S=false, A=false, D=false, Q=false, E=false}
        Script.Temp.FreeCamSpeed = 10
        Script.Temp.FreeCamConn = RunService.RenderStepped:Connect(function()
            if not Toggles.FreeCam.Value then return end
            local move = Vector3.new()
            local cam = Workspace.CurrentCamera
            if Script.Temp.FreeCamKeys.W then move = move + cam.CFrame.LookVector end
            if Script.Temp.FreeCamKeys.S then move = move - cam.CFrame.LookVector end
            if Script.Temp.FreeCamKeys.D then move = move + cam.CFrame.RightVector end
            if Script.Temp.FreeCamKeys.A then move = move - cam.CFrame.RightVector end
            if Script.Temp.FreeCamKeys.Q then move = move + Vector3.new(0, -1, 0) end
            if Script.Temp.FreeCamKeys.E then move = move + Vector3.new(0, 1, 0) end
            if move.Magnitude > 0 then
                move = move.Unit * Script.Temp.FreeCamSpeed
                cam.CFrame = cam.CFrame + move
            end
        end)
        UserInputService.InputBegan:Connect(function(input)
            if not Toggles.FreeCam.Value then return end
            local k = input.KeyCode
            if k == Enum.KeyCode.W then Script.Temp.FreeCamKeys.W = true
            elseif k == Enum.KeyCode.S then Script.Temp.FreeCamKeys.S = true
            elseif k == Enum.KeyCode.A then Script.Temp.FreeCamKeys.A = true
            elseif k == Enum.KeyCode.D then Script.Temp.FreeCamKeys.D = true
            elseif k == Enum.KeyCode.Q then Script.Temp.FreeCamKeys.Q = true
            elseif k == Enum.KeyCode.E then Script.Temp.FreeCamKeys.E = true
            elseif k == Enum.KeyCode.LeftShift then Script.Temp.FreeCamSpeed = 25
            elseif k == Enum.KeyCode.LeftControl then Script.Temp.FreeCamSpeed = 5
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if not Toggles.FreeCam.Value then return end
            local k = input.KeyCode
            if k == Enum.KeyCode.W then Script.Temp.FreeCamKeys.W = false
            elseif k == Enum.KeyCode.S then Script.Temp.FreeCamKeys.S = false
            elseif k == Enum.KeyCode.A then Script.Temp.FreeCamKeys.A = false
            elseif k == Enum.KeyCode.D then Script.Temp.FreeCamKeys.D = false
            elseif k == Enum.KeyCode.Q then Script.Temp.FreeCamKeys.Q = false
            elseif k == Enum.KeyCode.E then Script.Temp.FreeCamKeys.E = false
            elseif k == Enum.KeyCode.LeftShift then Script.Temp.FreeCamSpeed = 10
            elseif k == Enum.KeyCode.LeftControl then Script.Temp.FreeCamSpeed = 10
            end
        end)
    else
        if Script.Temp.FreeCamConn then Script.Temp.FreeCamConn:Disconnect() end
        local cam = Workspace.CurrentCamera
        cam.CameraType = Script.Temp.OriginalCameraType or Enum.CameraType.Custom
        cam.CameraSubject = Script.Temp.OriginalCameraSubject
        cam.CFrame = Script.Temp.FreeCamCFrame
    end
end)
DiversGroup:AddToggle("RemoveStun", { Text = "Supprimer les étourdissements", Default = false })
Toggles.RemoveStun:OnChanged(function(v)
    if v then
        Script.Temp.RemoveStun = RunService.Heartbeat:Connect(function()
            if not Toggles.RemoveStun.Value then Script.Temp.RemoveStun:Disconnect() return end
            local char = LocalPlayer.Character
            if char then
                for _, effect in pairs({"Stun","Stunned","RagdollStun","Crawling"}) do
                    local e = char:FindFirstChild(effect)
                    if e then e:Destroy() end
                end
            end
        end)
    else
        if Script.Temp.RemoveStun then Script.Temp.RemoveStun:Disconnect() end
    end
end)
DiversGroup:AddToggle("CustomJumpPower", { Text = "Puissance de saut personnalisée", Default = false })
Toggles.CustomJumpPower:OnChanged(function(v)
    if v then
        Script.Temp.CustomJumpPower = RunService.Heartbeat:Connect(function()
            if not Toggles.CustomJumpPower.Value then Script.Temp.CustomJumpPower:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.JumpPower = Options.JumpPowerValue and Options.JumpPowerValue.Value or 80
            end
        end)
    else
        if Script.Temp.CustomJumpPower then Script.Temp.CustomJumpPower:Disconnect() end
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then char.Humanoid.JumpPower = 50 end
    end
end)
DiversGroup:AddSlider("JumpPowerValue", { Text = "Valeur du saut", Default = 80, Min = 20, Max = 200, Rounding = 1 })
DiversGroup:AddToggle("CustomGravity", { Text = "Gravité personnalisée", Default = false })
Toggles.CustomGravity:OnChanged(function(v)
    if v then
        Workspace.Gravity = 196.2
        Script.Temp.CustomGravity = RunService.Heartbeat:Connect(function()
            if Toggles.CustomGravity.Value then
                Workspace.Gravity = Options.GravityValue and Options.GravityValue.Value or 196.2
            end
        end)
    else
        if Script.Temp.CustomGravity then Script.Temp.CustomGravity:Disconnect() end
        Workspace.Gravity = 196.2
    end
end)
DiversGroup:AddSlider("GravityValue", { Text = "Valeur de la gravité", Default = 196.2, Min = 50, Max = 500, Rounding = 1 })
DiversGroup:AddToggle("AntiVoid", { Text = "Anti-vide", Default = false })
Toggles.AntiVoid:OnChanged(function(v)
    if v then
        Script.Temp.AntiVoidPart = nil
        Script.Temp.AntiVoid = RunService.Heartbeat:Connect(function()
            if not Toggles.AntiVoid.Value then Script.Temp.AntiVoid:Disconnect() return end
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                if hrp.Position.Y < 0 then
                    if not Script.Temp.AntiVoidPart then
                        local p = Instance.new("Part")
                        p.Name = "AntiVoidPlatform"
                        p.Size = Vector3.new(10000, 1, 10000)
                        p.Transparency = 1
                        p.CanCollide = true
                        p.Anchored = true
                        p.Parent = Workspace
                        Script.Temp.AntiVoidPart = p
                    end
                    Script.Temp.AntiVoidPart.Position = Vector3.new(hrp.Position.X, -10, hrp.Position.Z)
                end
            end
        end)
    else
        if Script.Temp.AntiVoid then Script.Temp.AntiVoid:Disconnect() end
        if Script.Temp.AntiVoidPart then Script.Temp.AntiVoidPart:Destroy() end
    end
end)
DiversGroup:AddToggle("StaffDetector", { Text = "Détection du staff", Default = false })
Toggles.StaffDetector:OnChanged(function(v)
    if v then
        Script.Temp.StaffDetector = RunService.Heartbeat:Connect(function()
            if not Toggles.StaffDetector.Value then Script.Temp.StaffDetector:Disconnect() return end
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then
                    local rank = pcall(function() return plr:GetRankInGroup(12398672) end)
                    if rank and rank >= 120 then
                        Library:Notify("Staff détecté : " .. plr.Name, 5)
                    end
                end
            end
        end)
    else
        if Script.Temp.StaffDetector then Script.Temp.StaffDetector:Disconnect() end
    end
end)
DiversGroup:AddToggle("PlayerAttach", { Text = "Attachement au joueur", Default = false })
Toggles.PlayerAttach:OnChanged(function(v)
    if v then
        Script.Temp.PlayerAttach = RunService.Heartbeat:Connect(function()
            if not Toggles.PlayerAttach.Value then Script.Temp.PlayerAttach:Disconnect() return end
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local myRoot = char.HumanoidRootPart
            local nearest = nil
            local minDist = 50
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (plr.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                    if dist < minDist then
                        minDist = dist
                        nearest = plr
                    end
                end
            end
            if nearest then
                local targetRoot = nearest.Character.HumanoidRootPart
                myRoot.CFrame = CFrame.new(targetRoot.Position + Vector3.new(0, 3, 0))
            end
        end)
    else
        if Script.Temp.PlayerAttach then Script.Temp.PlayerAttach:Disconnect() end
    end
end)
DiversGroup:AddToggle("NoInteractDelay", { Text = "Interaction instantanée", Default = false })
Toggles.NoInteractDelay:OnChanged(function(v)
    if v then
        Script.Temp.NoInteractDelay = ProximityPromptService.PromptShown:Connect(function(prompt)
            if Toggles.NoInteractDelay.Value then
                prompt.HoldDuration = 0
            end
        end)
    else
        if Script.Temp.NoInteractDelay then Script.Temp.NoInteractDelay:Disconnect() end
    end
end)
DiversGroup:AddToggle("PromptReachToggle", { Text = "Portée d'interaction augmentée", Default = false })
DiversGroup:AddSlider("PromptReachSlider", { Text = "Multiplicateur de portée", Default = 1.5, Min = 1, Max = 2, Rounding = 1 })
Toggles.PromptReachToggle:OnChanged(function(v)
    if v then
        for _, prompt in pairs(Workspace:GetDescendants()) do
            if prompt:IsA("ProximityPrompt") then
                Script.Temp.OriginalPromptDistances[prompt] = prompt.MaxActivationDistance
                prompt.MaxActivationDistance = prompt.MaxActivationDistance * Options.PromptReachSlider.Value
            end
        end
    else
        for prompt, dist in pairs(Script.Temp.OriginalPromptDistances or {}) do
            if prompt and prompt.Parent then prompt.MaxActivationDistance = dist end
        end
    end
end)
DiversGroup:AddToggle("InstantInteract", { Text = "Interaction instantanée (Alt)", Default = false })
Toggles.InstantInteract:OnChanged(function(v)
    if v then
        Script.Temp.InstantInteract = ProximityPromptService.PromptShown:Connect(function(prompt)
            if Toggles.InstantInteract.Value then
                prompt.HoldDuration = 0
            end
        end)
    else
        if Script.Temp.InstantInteract then Script.Temp.InstantInteract:Disconnect() end
    end
end)

-- =====================================================================
-- ÉMOTES
-- =====================================================================
local EmotesList = {
    {Name = "Dream Journal", AnimId = "rbxassetid://117325441970867", SoundId = "rbxassetid://88476306353688"},
    {Name = "Otsukare Summer", AnimId = "rbxassetid://134888005420629", SoundId = "rbxassetid://127332409398776"},
    {Name = "Spite", AnimId = "rbxassetid://100382123964355", SoundId = "rbxassetid://90513005423910"},
    {Name = "Posing Time", AnimId = "rbxassetid://89240795237958", SoundId = "rbxassetid://113259086406604"},
    {Name = "Shuffle", AnimId = "rbxassetid://113121578988536", SoundId = "rbxassetid://127426881747595"},
    {Name = "Yare Yare", AnimId = "rbxassetid://86642655479570", SoundId = "rbxassetid://128193072645447"},
    {Name = "My Perfect Victory", AnimId = "rbxassetid://110501561372722", SoundId = "rbxassetid://104280886491008"},
    {Name = "Fate Of Both Worlds", AnimId = "rbxassetid://114244682550258", SoundId = "rbxassetid://103081000050688"},
    {Name = "Peanut of Butter House", AnimId = "rbxassetid://108074529570331", SoundId = "rbxassetid://95893903149232"},
    {Name = "Cat Hands", AnimId = "rbxassetid://87331103640233", SoundId = "rbxassetid://126527049854337"},
    {Name = "The System", AnimId = "rbxassetid://117978762262770", SoundId = "rbxassetid://73318799732606"},
    {Name = "Gear 5", AnimId = "rbxassetid://107815350238463"},
    {Name = "Mingle Dance", AnimId = "rbxassetid://99559083669885", SoundId = "rbxassetid://89379201770587"},
    {Name = "Metro Dance", AnimId = "rbxassetid://104701586795462", SoundId = "rbxassetid://95730226592096"},
    {Name = "Funeral for the living", AnimId = "rbxassetid://123297701965318", SoundId = "rbxassetid://105930820096344"},
    {Name = "Cartwheel", AnimId = "rbxassetid://131418698864660", SoundId = "rbxassetid://18911882091"},
    {Name = "Lively Walk", AnimId = "rbxassetid://99556634315867", SoundId = "rbxassetid://16706317921"},
    {Name = "Dance of nights", AnimId = "rbxassetid://100183800468181", SoundId = "rbxassetid://133365635431929"},
    {Name = "Sonic run", AnimId = "rbxassetid://120151271879240", SoundId = "rbxassetid://131594734029433"},
    {Name = "Khabilame", AnimId = "rbxassetid://133158883386630", SoundId = "rbxassetid://131852145461258"},
    {Name = "Mii swing", AnimId = "rbxassetid://111293910946685", SoundId = "rbxassetid://121596432073446"},
    {Name = "Jackpot", AnimId = "rbxassetid://90063856357375", SoundId = "rbxassetid://96528255406149"},
    {Name = "Scuba", AnimId = "rbxassetid://125809050313880", SoundId = "rbxassetid://78439444151879"},
    {Name = "Crying", AnimId = "rbxassetid://96313533433486", SoundId = "rbxassetid://18151791880"},
    {Name = "Ogame", AnimId = "rbxassetid://117778295104747", SoundId = "rbxassetid://122457089809687"},
    {Name = "Blue Shirt Kid", AnimId = "rbxassetid://83396620848313", SoundId = "rbxassetid://115875415839739"},
    {Name = "Zepelli", AnimId = "rbxassetid://135418027114658"},
    {Name = "Woke Up The World", AnimId = "rbxassetid://130106286443990", SoundId = "rbxassetid://0275579621574"},
    {Name = "Mask", AnimId = "rbxassetid://102176887169297", SoundId = "rbxassetid://97952595881264"}
}

local EmotesGroup = Tabs.Divers:AddRightGroupbox("Émotes", "smile")
EmotesGroup:AddInput("EmoteSearch", { Text = "Rechercher une émote", Default = "", Placeholder = "Tapez le nom" })
local emoteDropdown = EmotesGroup:AddDropdown("EmoteSelector", { Text = "Sélectionner une émote", Values = {}, Default = "" })
local emoteButton = EmotesGroup:AddButton("Jouer/Arrêter l'émote", function() end)

local emoteNames = {}
for _, e in pairs(EmotesList) do table.insert(emoteNames, e.Name) end
Options.EmoteSelector:SetValues(emoteNames)
Options.EmoteSelector:SetValue(emoteNames[1])

local currentEmoteTrack = nil
local currentEmoteSound = nil

local function stopEmote()
    if currentEmoteTrack then
        pcall(function() currentEmoteTrack:Stop() end)
        currentEmoteTrack = nil
    end
    if currentEmoteSound then
        pcall(function() currentEmoteSound:Stop() end)
        pcall(function() currentEmoteSound:Destroy() end)
        currentEmoteSound = nil
    end
    emoteButton:SetText("Jouer l'émote")
end

local function playEmote(name)
    stopEmote()
    for _, e in pairs(EmotesList) do
        if e.Name == name then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                local anim = Instance.new("Animation")
                anim.AnimationId = e.AnimId
                currentEmoteTrack = char.Humanoid.Animator:LoadAnimation(anim)
                currentEmoteTrack:Play()
                if e.SoundId then
                    currentEmoteSound = Instance.new("Sound")
                    currentEmoteSound.SoundId = e.SoundId
                    currentEmoteSound.Volume = 5
                    currentEmoteSound.Looped = true
                    currentEmoteSound.Parent = SoundService
                    currentEmoteSound:Play()
                end
                emoteButton:SetText("Arrêter l'émote")
            end
            break
        end
    end
end

Options.EmoteSearch:OnChanged(function(v)
    if v and v ~= "" then
        local filtered = {}
        for _, name in pairs(emoteNames) do
            if string.lower(name):find(string.lower(v)) then
                table.insert(filtered, name)
            end
        end
        Options.EmoteSelector:SetValues(filtered)
        if #filtered > 0 then Options.EmoteSelector:SetValue(filtered[1]) end
    else
        Options.EmoteSelector:SetValues(emoteNames)
        Options.EmoteSelector:SetValue(emoteNames[1])
    end
end)

emoteButton.Callback = function()
    if currentEmoteTrack then
        stopEmote()
    else
        playEmote(Options.EmoteSelector.Value)
    end
end

-- =====================================================================
-- INITIALISATION
-- =====================================================================
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
ThemeManager:SetFolder("YunoHubUltimate")
SaveManager:SetFolder("YunoHubUltimate/InkGame")
SaveManager:BuildConfigSection(Tabs["UI Settings"])
ThemeManager:ApplyToTab(Tabs["UI Settings"])
SaveManager:LoadAutoloadConfig()

Library:OnUnload(function()
    for _, conn in pairs(Script.Temp) do
        pcall(function() conn:Disconnect() end)
    end
    for _, esp in pairs(ESPTable) do
        pcall(function()
            esp.Highlight:Destroy()
            esp.Billboard:Destroy()
        end)
    end
    getgenv().yunohub_loaded = false
    shared.yunohub_InkGame_Library = nil
end)

print("✅ YUNO HUB - Édition Ultime chargé avec succès ! (Tous les scripts fusionnés)")
Library:Notify("YUNO HUB - Édition Ultime chargé !", 5)
