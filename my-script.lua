-- [[ DELTA v4.8 | PART 1: CORE, COLOR CFG, RADAR & CAM ]] --
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Camera, LocalPlayer = Workspace.CurrentCamera, Players.LocalPlayer

if getgenv().DV46_Cleanup then pcall(getgenv().DV46_Cleanup) end

getgenv().DV46 = {
    Version = "4.8",
    CFG = {
        Radar = {
            Enabled = true, Profile = "Средне", Warn = 22, Danger = 11,
            Vel = 60, Rate = 0.08, SafeOnly = false, ShowDir = true
        },
        AntiSpin = { Enabled = true, VelTrigger = 140, Snap = 6, RestoreType = true },
        Colors = {
            Safe = Color3.fromRGB(140, 255, 220),
            Near = Color3.fromRGB(255, 210, 105),
            Alert = Color3.fromRGB(255, 95, 165),
            AccentA = Color3.fromRGB(0, 225, 255),
            AccentB = Color3.fromRGB(175, 90, 255)
        }
    },
    Settings = {
        PresetMode = "PvP", ShaderMode = "Закат", BloomPreset = "Яркий", WeatherMode = "Искры",
        NeonAura = true, FloatingSparks = true, TornadoRing = true,
        CrystalChar = false, RainbowRGB = false, HighlightPlayers = true,
        HighlightProps = false, MotionBlur = true, DynamicFOV = true, ShowHUD = true,
        ThirdPerson = true, CameraDistance = 12, ChineseHat = true, HatRGB = true,
        Wings = true, JumpVortex = true, PvPDot = false, PvPClarity = false, PvPFOV = 95,
        PvPSafeMode = false, RadarAlert = true, AntiSpinCam = true, ClipMode = false,
        ColorHue = 0.53, ColorSat = 0.90, ColorVal = 1.0,
        LinkMenuColor = true, LinkVisColor = true, ColorRGBMode = false,
        TargetESP = true, TargetStyle = "Ромб", TargetMode = "Ближайший"
    },
    DefaultFOV = Camera.FieldOfView,
    DefaultMinZoom = LocalPlayer.CameraMinZoomDistance,
    DefaultMaxZoom = LocalPlayer.CameraMaxZoomDistance,
    DefaultCamMode = LocalPlayer.CameraMode,
    BaseFOV = 95, IsClosing = false, Minimized = false, WingPhase = 0, LastJump = 0,
    SavedMaterials = {}, SafeSaved = nil, Connections = {}
}

local D, S, CFG = getgenv().DV46, getgenv().DV46.Settings, getgenv().DV46.CFG
function D.Track(c) table.insert(D.Connections, c) return c end

function D.GetActiveColor(offset)
    if S.ColorRGBMode then
        return Color3.fromHSV((os.clock() * 0.22 + (offset or 0)) % 1, S.ColorSat, S.ColorVal)
    end
    return Color3.fromHSV(S.ColorHue, S.ColorSat, S.ColorVal)
end

function D.ApplyCustomColors()
    local col = D.GetActiveColor(0)
    if S.LinkMenuColor then
        CFG.Colors.AccentA = col
        CFG.Colors.AccentB = Color3.fromHSV((S.ColorHue + 0.14) % 1, S.ColorSat, S.ColorVal)
    end
    if S.LinkVisColor then
        local char = LocalPlayer.Character
        if char then
            local rim = char:FindFirstChild("Delta_HatRim", true)
            if rim then rim.Color = col end
            local pl = char:FindFirstChild("DeltaVis_Light", true)
            if pl then pl.Color = col end
            local tr = char:FindFirstChild("DeltaVis_Trail", true)
            if tr then tr.Color = ColorSequence.new(col) end
            local wings = char:FindFirstChild("Delta_Wings")
            if wings then
                for _, p in ipairs(wings:GetDescendants()) do
                    if p:IsA("BasePart") then p.Color = col end
                end
            end
        end
    end
end

function D.SetRadarProfile(name)
    CFG.Radar.Profile = name
    if name == "Близко" then
        CFG.Radar.Warn, CFG.Radar.Danger = 14, 8
    elseif name == "Дальше" then
        CFG.Radar.Warn, CFG.Radar.Danger = 35, 16
    else
        CFG.Radar.Profile = "Средне"
        CFG.Radar.Warn, CFG.Radar.Danger = 22, 11
    end
end

local WP = Workspace:FindFirstChild("Delta_WeatherPart") or Instance.new("Part")
WP.Name, WP.Anchored, WP.CanCollide, WP.Transparency, WP.Size, WP.Parent =
    "Delta_WeatherPart", true, false, 1, Vector3.new(1, 1, 1), Workspace
local WE = WP:FindFirstChild("Delta_WeatherEmitter") or Instance.new("ParticleEmitter", WP)
WE.Name, WE.LockedToPart, D.WP = "Delta_WeatherEmitter", false, WP

function D.ApplyWeather(mode)
    WE.Enabled = (mode ~= "Выкл")
    if mode == "Снег" then
        WE.Texture, WE.LightEmission, WE.Size = "rbxassetid://241685484", 0.35, NumberSequence.new(0.45)
        WE.Color, WE.Rate, WE.Acceleration = ColorSequence.new(Color3.fromRGB(235, 245, 255)), 70, Vector3.new(0, -6, 0)
    elseif mode == "Дождь" then
        WE.Texture, WE.LightEmission = "rbxassetid://243660364", 0.9
        WE.Color, WE.Size, WE.Rate, WE.Acceleration =
            ColorSequence.new(Color3.fromRGB(110, 220, 255), Color3.fromRGB(210, 110, 255)),
            NumberSequence.new(0.25), 110, Vector3.new(0, -45, 0)
    elseif mode == "Искры" then
        WE.Texture, WE.LightEmission = "rbxassetid://243660364", 1
        WE.Color, WE.Size, WE.Rate, WE.Acceleration =
            ColorSequence.new(Color3.fromRGB(0, 235, 255), Color3.fromRGB(255, 95, 210)),
            NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)}), 38, Vector3.new(0, 2.5, 0)
    end
end

function D.ApplyShaders(mode)
    for _, v in ipairs(Lighting:GetChildren()) do if v.Name:match("^Delta_") then v:Destroy() end end
    if mode == "Выкл" then Lighting.ClockTime, Lighting.Brightness = 14, 2 return end
    local bl, cc, at, sr =
        Instance.new("BloomEffect", Lighting), Instance.new("ColorCorrectionEffect", Lighting),
        Instance.new("Atmosphere", Lighting), Instance.new("SunRaysEffect", Lighting)
    bl.Name, cc.Name, at.Name, sr.Name = "Delta_Bloom", "Delta_Color", "Delta_Atmo", "Delta_SunRays"
    bl.Intensity = S.BloomPreset == "Мягкий" and 0.4 or S.BloomPreset == "Ультра" and 1.15 or 0.72
    bl.Size, bl.Threshold = S.BloomPreset == "Ультра" and 38 or 24, S.BloomPreset == "Мягкий" and 1.3 or 1.0
    Lighting.GlobalShadows = true
    Lighting.ClockTime = mode == "Киберпанк" and 0.5 or mode == "Космос" and 23.2 or 17.6
    Lighting.Brightness = 2.1
    cc.Saturation, cc.Contrast, at.Density, at.Haze, sr.Intensity = 0.35, 0.14, 0.28, 1.5, 0.2
end

function D.UpdateBlur()
    local old = Lighting:FindFirstChild("Delta_DOF") if old then old:Destroy() end
    if S.MotionBlur then
        local dof = Instance.new("DepthOfFieldEffect", Lighting)
        dof.Name, dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius = "Delta_DOF", 0.14, 48, 62
    end
end

function D.ApplyCamera()
    if S.ThirdPerson then
        LocalPlayer.CameraMode, LocalPlayer.CameraMinZoomDistance = Enum.CameraMode.Classic, S.CameraDistance
        LocalPlayer.CameraMaxZoomDistance = math.max(S.CameraDistance + 8, 25)
    else
        LocalPlayer.CameraMode, LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance =
            D.DefaultCamMode, D.DefaultMinZoom, D.DefaultMaxZoom
    end
end

function D.ApplyChineseHat(char)
    if not char then return end
    local old = char:FindFirstChild("Delta_ChineseHat") if old then old:Destroy() end
    if not S.ChineseHat then return end
    local head = char:WaitForChild("Head", 5) if not head then return end
    local hat = Instance.new("Part", char)
    hat.Name, hat.Size, hat.CanCollide, hat.Massless, hat.Material, hat.Color =
        "Delta_ChineseHat", Vector3.new(1, 1, 1), false, true, Enum.Material.Wood, Color3.fromRGB(225, 190, 125)
    local mesh = Instance.new("SpecialMesh", hat)
    mesh.MeshType, mesh.MeshId, mesh.Scale = Enum.MeshType.FileMesh, "rbxassetid://1033714", Vector3.new(2.2, 0.9, 2.2)
    local weld = Instance.new("Weld", hat) weld.Part0, weld.Part1, weld.C0 = head, hat, CFrame.new(0, 0.82, 0)
    local ring = Instance.new("Part", hat)
    ring.Name, ring.Shape, ring.Size, ring.CanCollide, ring.Massless, ring.Material, ring.Color =
        "Delta_HatRim", Enum.PartType.Cylinder, Vector3.new(0.08, 3.8, 3.8), false, true, Enum.Material.Neon, D.GetActiveColor(0)
    local rw = Instance.new("Weld", ring) rw.Part0, rw.Part1, rw.C0 = hat, ring, CFrame.new(0, -0.32, 0) * CFrame.Angles(0, 0, math.rad(90))
end

local function GetDirectionLabel(fromPos, toPos)
    local flatLook = Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z)
    local flatRight = Vector3.new(Camera.CFrame.RightVector.X, 0, Camera.CFrame.RightVector.Z)
    local delta = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
    if flatLook.Magnitude < 1e-3 or delta.Magnitude < 1e-3 then return "" end
    flatLook, flatRight, delta = flatLook.Unit, flatRight.Unit, delta.Unit
    local forwardDot = flatLook:Dot(delta)
    local rightDot = flatRight:Dot(delta)
    if math.abs(forwardDot) >= math.abs(rightDot) then
        return forwardDot >= 0 and "ВПЕРЕДИ" or "СЗАДИ"
    end
    return rightDot >= 0 and "СПРАВА" or "СЛЕВА"
end

function D.GetNearestThreat(root)
    local bestDist, bestPos = math.huge, nil
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d = (hrp.Position - root.Position).Magnitude
                if d < bestDist then bestDist, bestPos = d, hrp.Position end
            end
        end
    end
    if bestDist == math.huge then return nil, "" end
    local dir = CFG.Radar.ShowDir and GetDirectionLabel(root.Position, bestPos) or ""
    return bestDist, dir
end

function D.StepRadarAndCam(dt, badge, lbl, stroke)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then if badge then badge.Visible = false end return end
    local vel = root.AssemblyLinearVelocity.Magnitude
    local hum = char:FindFirstChildOfClass("Humanoid")
    local air = hum and (hum:GetState() == Enum.HumanoidStateType.Freefall or hum:GetState() == Enum.HumanoidStateType.Ragdoll)
    local show = (not S.ClipMode) and (CFG.Radar.SafeOnly and S.PvPSafeMode or (S.RadarAlert or S.PvPSafeMode))
    if badge and lbl and stroke then
        badge.Visible = show
        if show then
            local dist, dir = D.GetNearestThreat(root)
            local distStr = dist and string.format("%.0f", dist) or "-"
            local dirStr = dir ~= "" and (" · " .. dir) or ""
            local col, txt = CFG.Colors.Safe, "ЧИСТО · " .. distStr .. " ст."
            if air or vel >= CFG.Radar.Vel then
                col, txt = CFG.Colors.Alert, string.format("РЫВОК %.0f · %s ст.%s", vel, distStr, dirStr)
            elseif dist and dist <= CFG.Radar.Danger then
                col, txt = CFG.Colors.Alert, string.format("В УПОР %s ст.%s", distStr, dirStr)
            elseif dist and dist <= CFG.Radar.Warn then
                col, txt = CFG.Colors.Near, string.format("РЯДОМ %s ст.%s", distStr, dirStr)
            end
            lbl.Text, lbl.TextColor3, stroke.Color = txt, col, col
        end
    end
    if S.AntiSpinCam and CFG.AntiSpin.Enabled then
        if CFG.AntiSpin.RestoreType and Camera.CameraType ~= Enum.CameraType.Custom then
            Camera.CameraType = Enum.CameraType.Custom
        end
        if vel >= CFG.AntiSpin.VelTrigger then
            Camera.FieldOfView += (D.DefaultFOV - Camera.FieldOfView) * math.clamp(dt * CFG.AntiSpin.Snap, 0, 1)
        end
    end
end
-- [[ DELTA v4.8 | PART 2: WINGS, VORTEX, FX, ESP & TARGET ESP ]] --
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local D, S, CFG = getgenv().DV46, getgenv().DV46.Settings, getgenv().DV46.CFG

local WingLayers = {
    { name = "Main",  dx = 1.9,  dy = 0.9,  dz = 0.78, sz = Vector3.new(3.8, 1.35, 0.14), yaw = -24, roll = 28,  tr = 0.22, off = 0.00 },
    { name = "Mid",   dx = 1.55, dy = 0.35, dz = 0.86, sz = Vector3.new(3.0, 1.0,  0.12), yaw = -16, roll = 10,  tr = 0.32, off = 0.06 },
    { name = "Inner", dx = 1.15, dy = -0.2, dz = 0.94, sz = Vector3.new(2.1, 0.72, 0.10), yaw = -8,  roll = -10, tr = 0.42, off = 0.12 },
    { name = "Tip",   dx = 3.55, dy = 1.85, dz = 0.72, sz = Vector3.new(1.35, 0.42, 0.10), yaw = -32, roll = 46,  tr = 0.08, off = 0.18 },
}

function D.ApplyWings(char)
    if not char then return end
    local old = char:FindFirstChild("Delta_Wings") if old then old:Destroy() end
    if not S.Wings then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    if not torso then return end
    local folder = Instance.new("Folder", char) folder.Name = "Delta_Wings"
    for _, side in ipairs({-1, 1}) do
        local pivot = Instance.new("Part", folder)
        pivot.Name = side == -1 and "Delta_WingPivotL" or "Delta_WingPivotR"
        pivot.Size, pivot.Transparency, pivot.CanCollide, pivot.Massless = Vector3.new(0.2, 0.2, 0.2), 1, false, true
        local rw = Instance.new("Weld", pivot) rw.Part0, rw.Part1, rw.C0 = torso, pivot, CFrame.new(side * 0.45, 0.45, 0.58)
        for _, L in ipairs(WingLayers) do
            local f = Instance.new("Part", pivot)
            f.Name = (side == -1 and "Delta_WingL_" or "Delta_WingR_") .. L.name
            f.Size, f.Color, f.Transparency = L.sz, D.GetActiveColor(L.off), L.tr
            f.Material = L.name == "Tip" and Enum.Material.Neon or Enum.Material.ForceField
            f.CanCollide, f.Massless, f.CastShadow = false, true, false
            Instance.new("SpecialMesh", f).MeshType = Enum.MeshType.Wedge
            local w = Instance.new("Weld", f) w.Part0, w.Part1 = pivot, f
            w.C0 = CFrame.new(side * L.dx, L.dy, L.dz - 0.58) * CFrame.Angles(0, math.rad(side * L.yaw), math.rad(side * L.roll))
        end
    end
end

function D.SpawnJumpVortex(char)
    if not S.JumpVortex or not char then return end
    local now = os.clock() if now - D.LastJump < 0.25 then return end D.LastJump = now
    local root = char:FindFirstChild("HumanoidRootPart") if not root then return end
    local base = root.Position - Vector3.new(0, 2.75, 0)
    local anchor = Instance.new("Part", Workspace)
    anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.Transparency, anchor.Size, anchor.CFrame =
        "Delta_VortexAnchor", true, false, 1, Vector3.new(1, 1, 1), CFrame.new(base)
    local swirl = Instance.new("ParticleEmitter", Instance.new("Attachment", anchor))
    swirl.Texture, swirl.LightEmission = "rbxassetid://243098098", 1
    local c0, c1, c2 = D.GetActiveColor(0), D.GetActiveColor(0.16), D.GetActiveColor(0.32)
    swirl.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c0), ColorSequenceKeypoint.new(0.5, c1), ColorSequenceKeypoint.new(1, c2)
    })
    swirl.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.5, 3.8), NumberSequenceKeypoint.new(1, 0)})
    swirl.Lifetime, swirl.Speed, swirl.RotSpeed = NumberRange.new(0.45, 0.7), NumberRange.new(1, 3), NumberRange.new(420, 680)
    swirl.EmissionDirection = Enum.NormalId.Top
    swirl:Emit(24)
    for i = 1, 2 do
        local ring = Instance.new("Part", Workspace)
        ring.Name, ring.Anchored, ring.CanCollide, ring.Shape, ring.Material =
            "Delta_VortexRing", true, false, Enum.PartType.Cylinder, Enum.Material.Neon
        ring.Color, ring.Transparency, ring.Size = i == 1 and c0 or c1, 0.25, Vector3.new(0.14, 2.0, 2.0)
        ring.CFrame = CFrame.new(base + Vector3.new(0, (i - 1) * 0.45, 0)) * CFrame.Angles(0, 0, math.rad(90))
        local dur, tgt = 0.35 + i * 0.12, i == 1 and 12.5 or 8.5
        TweenService:Create(ring, TweenInfo.new(dur, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            Size = Vector3.new(0.03, tgt, tgt), Transparency = 1
        }):Play()
        Debris:AddItem(ring, dur + 0.08)
    end
    Debris:AddItem(anchor, 1.0)
end

function D.ApplyCrystal(char, enabled)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and not p.Name:match("^Delta_") then
            if enabled then
                D.SavedMaterials[p] = D.SavedMaterials[p] or {p.Material, p.Transparency}
                p.Material, p.Transparency = Enum.Material.Glass, math.clamp(D.SavedMaterials[p][2] + 0.22, 0.22, 0.75)
            elseif D.SavedMaterials[p] then
                p.Material, p.Transparency = D.SavedMaterials[p][1], D.SavedMaterials[p][2]
            end
        end
    end
end

function D.ApplyCharacterVisuals(char)
    local hrp = char and char:WaitForChild("HumanoidRootPart", 5) if not hrp then return end
    for _, o in ipairs(char:GetDescendants()) do if o.Name:match("^DeltaVis_") then o:Destroy() end end
    local col = D.GetActiveColor(0)
    if S.NeonAura then
        local a0, a1 = Instance.new("Attachment", hrp), Instance.new("Attachment", hrp)
        a0.Name, a0.Position, a1.Name, a1.Position = "DeltaVis_A0", Vector3.new(0, 1.6, 0), "DeltaVis_A1", Vector3.new(0, -1.6, 0)
        local tr = Instance.new("Trail", hrp)
        tr.Name, tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.FaceCamera, tr.LightEmission =
            "DeltaVis_Trail", a0, a1, 0.7, true, 1
        tr.Color = ColorSequence.new(col)
        local pl = Instance.new("PointLight", hrp)
        pl.Name, pl.Color, pl.Brightness, pl.Range =
            "DeltaVis_Light", col, S.PvPClarity and 1.1 or 2.8, S.PvPClarity and 9 or 17
    end
    if S.FloatingSparks then
        local pe = Instance.new("ParticleEmitter", hrp)
        pe.Name, pe.Texture, pe.LightEmission, pe.Rate = "DeltaVis_Sparks", "rbxassetid://243660364", 1, 22
        pe.Size, pe.Speed, pe.SpreadAngle =
            NumberSequence.new({NumberSequenceKeypoint.new(0, 0.38), NumberSequenceKeypoint.new(1, 0)}),
            NumberRange.new(2, 5.5), Vector2.new(360, 360)
    end
    if S.TornadoRing then
        local ring = Instance.new("Part", char)
        ring.Name, ring.Size, ring.Transparency, ring.CanCollide, ring.Massless, ring.CFrame =
            "DeltaVis_Tornado", Vector3.new(6, 0.15, 6), 1, false, true, hrp.CFrame * CFrame.new(0, -2.5, 0)
        local w = Instance.new("WeldConstraint", ring) w.Part0, w.Part1 = hrp, ring
        local vx = Instance.new("ParticleEmitter", Instance.new("Attachment", ring))
        vx.Name, vx.Texture, vx.LightEmission, vx.Rate = "DeltaVis_Vortex", "rbxassetid://243098098", 1, 30
        vx.Size, vx.RotSpeed, vx.SpreadAngle =
            NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 2.3)}),
            NumberRange.new(140, 280), Vector2.new(360, 20)
    end
    D.ApplyCrystal(char, S.CrystalChar) D.ApplyChineseHat(char) D.ApplyWings(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local last = hum:GetState()
        D.Track(hum.StateChanged:Connect(function(_, ns)
            if ns == Enum.HumanoidStateType.Jumping or (last == Enum.HumanoidStateType.Running and ns == Enum.HumanoidStateType.Freefall) then
                D.SpawnJumpVortex(char)
            end
            last = ns
        end))
    end
end

function D.UpdateHighlights()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hl = plr.Character:FindFirstChild("DeltaVis_HL")
            if S.HighlightPlayers and not hl then
                hl = Instance.new("Highlight", plr.Character)
                hl.Name, hl.FillTransparency, hl.OutlineTransparency = "DeltaVis_HL", 0.8, 0.15
            elseif not S.HighlightPlayers and hl then hl:Destroy() end
        end
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart") and not Players:GetPlayerFromCharacter(obj) then
            local hl = obj:FindFirstChild("DeltaVis_PropHL")
            local pn = obj.Parent and obj.Parent.Name:lower() or ""
            local isProp = pn:find("toy") or pn:find("prop") or obj.Name:lower():find("box")
            if S.HighlightProps and isProp and not hl then
                hl = Instance.new("Highlight", obj)
                hl.Name, hl.FillTransparency, hl.OutlineTransparency = "DeltaVis_PropHL", 0.88, 0.25
            elseif (not S.HighlightProps or not isProp) and hl then hl:Destroy() end
        end
    end
end

D.TargetState = D.TargetState or { Player = nil, Gui = nil, Adorn = nil, OrbitPart = nil, Beam = nil, Att0 = nil, Att1 = nil, Style = nil }

function D.ClearTargetVisuals()
    local st = D.TargetState
    for _, key in ipairs({"Gui", "Adorn", "OrbitPart", "Beam", "Att0", "Att1"}) do
        if st[key] then pcall(function() st[key]:Destroy() end) st[key] = nil end
    end
    st.Style = nil
end

local function PickTargetPlayer()
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    if S.TargetMode == "Ручной" and D.TargetState.Player then
        local p = D.TargetState.Player
        if p.Parent == Players and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then return p end
    end
    local best, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hrp and (not hum or hum.Health > 0) then
                local d = (hrp.Position - myRoot.Position).Magnitude
                if d < bestDist then bestDist, best = d, plr end
            end
        end
    end
    return best
end

function D.CycleManualTarget()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(list, plr)
        end
    end
    if #list == 0 then D.TargetState.Player = nil return end
    local idx = 1
    for i, p in ipairs(list) do
        if p == D.TargetState.Player then idx = (i % #list) + 1 break end
    end
    D.TargetState.Player, S.TargetMode = list[idx], "Ручной"
end

local function BuildTargetVisuals(myRoot, tRoot, style)
    local st = D.TargetState
    if st.Style ~= style then D.ClearTargetVisuals() st.Style = style end
    if not st.Gui or st.Gui.Parent ~= tRoot then
        if st.Gui then st.Gui:Destroy() end
        local bb = Instance.new("BillboardGui", tRoot)
        bb.Name, bb.Size, bb.StudsOffset, bb.AlwaysOnTop = "Delta_TargetBB", UDim2.fromOffset(146, 58), Vector3.new(0, 3.6, 0), true
        local lbl = Instance.new("TextLabel", bb)
        lbl.Name, lbl.AnchorPoint, lbl.Position, lbl.Size, lbl.BackgroundTransparency =
            "Info", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 0), UDim2.new(1, 0, 0, 16), 1
        lbl.Font, lbl.TextSize, lbl.TextStrokeTransparency = Enum.Font.GothamBold, 11, 0.35
        local mark = Instance.new("Frame", bb)
        mark.Name, mark.AnchorPoint, mark.Position, mark.Size, mark.BackgroundTransparency =
            "Mark", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.66, 0), UDim2.fromOffset(26, 26), 1
        if style == "Кольцо" then
            Instance.new("UICorner", mark).CornerRadius = UDim.new(1, 0)
            local stroke = Instance.new("UIStroke", mark) stroke.Name, stroke.Thickness = "Stroke", 2.2
        elseif style == "Ромб" then
            mark.Rotation = 45
            local stroke = Instance.new("UIStroke", mark) stroke.Name, stroke.Thickness = "Stroke", 2
            local inner = Instance.new("Frame", mark)
            inner.Name, inner.AnchorPoint, inner.Position, inner.Size, inner.BackgroundTransparency =
                "Inner", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(10, 10), 0.25
        end
        st.Gui = bb
    end
    if style == "Ромб" or style == "Кольцо" then
        if not st.Adorn or st.Adorn.Adornee ~= tRoot then
            if st.Adorn then st.Adorn:Destroy() end
            local box = Instance.new("BoxHandleAdornment", tRoot)
            box.Name, box.Size, box.Transparency, box.AlwaysOnTop, box.ZIndex, box.Adornee =
                "Delta_TargetBox", Vector3.new(4.1, 5.3, 4.1), 0.82, true, 2, tRoot
            st.Adorn = box
        end
    elseif style == "Орбита" then
        if not st.OrbitPart or st.OrbitPart.Parent ~= Workspace then
            local orb = Instance.new("Part", Workspace)
            orb.Name, orb.Shape, orb.Size, orb.Anchored, orb.CanCollide, orb.Material =
                "Delta_TargetOrbit", Enum.PartType.Ball, Vector3.new(0.9, 0.9, 0.9), true, false, Enum.Material.Neon
            st.OrbitPart = orb
        end
    elseif style == "Луч" then
        if not st.Att0 or st.Att0.Parent ~= myRoot then if st.Att0 then st.Att0:Destroy() end st.Att0 = Instance.new("Attachment", myRoot) end
        if not st.Att1 or st.Att1.Parent ~= tRoot then if st.Att1 then st.Att1:Destroy() end st.Att1 = Instance.new("Attachment", tRoot) end
        if not st.Beam or st.Beam.Parent ~= Workspace then
            if st.Beam then st.Beam:Destroy() end
            local beam = Instance.new("Beam", Workspace)
            beam.Name, beam.Width0, beam.Width1, beam.FaceCamera, beam.LightEmission = "Delta_TargetBeam", 0.16, 0.08, true, 1
            beam.Attachment0, beam.Attachment1 = st.Att0, st.Att1
            st.Beam = beam
        end
    end
end

function D.StepTargetESP(dt)
    if D.IsClosing or not S.TargetESP or S.ClipMode then D.ClearTargetVisuals() return end
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local target = PickTargetPlayer()
    local tRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not tRoot then D.ClearTargetVisuals() return end
    BuildTargetVisuals(myRoot, tRoot, S.TargetStyle)
    local col = S.LinkVisColor and D.GetActiveColor(0.08) or CFG.Colors.AccentA
    local dist = (tRoot.Position - myRoot.Position).Magnitude
    local pulse = 1 + math.sin(os.clock() * 6.5) * 0.16
    local st = D.TargetState
    local lbl = st.Gui:FindFirstChild("Info", true)
    local mark = st.Gui:FindFirstChild("Mark", true)
    local stroke = mark and mark:FindFirstChild("Stroke")
    local inner = mark and mark:FindFirstChild("Inner")
    if lbl then lbl.TextColor3, lbl.Text = col, string.format("%s · %.0f ст.", target.DisplayName, dist) end
    if mark then mark.Size = UDim2.fromOffset(math.round(26 * pulse), math.round(26 * pulse)) if S.TargetStyle == "Ромб" then mark.Rotation = (mark.Rotation + dt * 95) % 360 end end
    if stroke then stroke.Color = col end
    if inner then inner.BackgroundColor3 = col end
    if st.Adorn then st.Adorn.Color3 = col end
    if st.OrbitPart then
        local a = os.clock() * 3.8
        st.OrbitPart.Color = col
        st.OrbitPart.Position = tRoot.Position + Vector3.new(math.cos(a) * 3.6, math.sin(a * 1.4) * 1.5, math.sin(a) * 3.6)
    end
    if st.Beam then st.Beam.Color = ColorSequence.new(col, Color3.new(1, 1, 1)) end
end

if not D._TargetHooked then
    D._TargetHooked = true
    D.Track(RunService.RenderStepped:Connect(function(dt)
        D.ApplyCustomColors()
        D.StepTargetESP(dt)
    end))
end
-- [[ DELTA v4.8 | PART 3: UI, COLOR TAB, TARGET ESP & LOOP ]] --
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera, LocalPlayer = Workspace.CurrentCamera, Players.LocalPlayer

local D = getgenv().DV46
local S, CFG = D and D.Settings, D and D.CFG
if not (D and S and CFG and D.ApplyShaders and D.ApplyCharacterVisuals and D.StepRadarAndCam and D.ClearTargetVisuals) then
    warn("[DV48] Загрузи сначала part1_core.lua и part2_fx.lua")
    return
end

local GuiParent = LocalPlayer:WaitForChild("PlayerGui")
if GuiParent:FindFirstChild("DeltaVisualsUI") then GuiParent.DeltaVisualsUI:Destroy() end
local Gui = Instance.new("ScreenGui", GuiParent)
Gui.Name, Gui.ResetOnSpawn, Gui.IgnoreGuiInset = "DeltaVisualsUI", false, true

local Hud = Instance.new("Frame", Gui)
Hud.Size, Hud.Position, Hud.BackgroundColor3, Hud.BackgroundTransparency =
    UDim2.new(0, 224, 0, 32), UDim2.new(0, 16, 0, 16), Color3.fromRGB(16, 14, 28), 0.22
Instance.new("UICorner", Hud).CornerRadius = UDim.new(0, 10)
local HudStroke = Instance.new("UIStroke", Hud) HudStroke.Thickness, HudStroke.Transparency = 1.2, 0.35
local HudLbl = Instance.new("TextLabel", Hud)
HudLbl.Size, HudLbl.Position, HudLbl.BackgroundTransparency = UDim2.new(1, -14, 1, 0), UDim2.new(0, 8, 0, 0), 1
HudLbl.Text, HudLbl.TextColor3, HudLbl.Font, HudLbl.TextSize, HudLbl.TextXAlignment =
    "FPS: 60 · Закат", Color3.fromRGB(220, 245, 255), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left

local SafeBadge = Instance.new("Frame", Gui)
SafeBadge.Name, SafeBadge.AnchorPoint, SafeBadge.Position, SafeBadge.Size =
    "Delta_SafeBanner", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 14), UDim2.new(0, 276, 0, 30)
SafeBadge.BackgroundColor3, SafeBadge.BackgroundTransparency, SafeBadge.Visible = Color3.fromRGB(20, 16, 34), 0.18, false
Instance.new("UICorner", SafeBadge).CornerRadius = UDim.new(0, 10)
local SafeStroke = Instance.new("UIStroke", SafeBadge) SafeStroke.Thickness, SafeStroke.Color = 1.5, CFG.Colors.Safe
local SafeLbl = Instance.new("TextLabel", SafeBadge) SafeLbl.Size, SafeLbl.BackgroundTransparency, SafeLbl.Font, SafeLbl.TextSize =
    UDim2.new(1, 0, 1, 0), 1, Enum.Font.GothamBold, 12

local Dot = Instance.new("Frame", Gui)
Dot.AnchorPoint, Dot.Position, Dot.Size, Dot.BackgroundColor3, Dot.BorderSizePixel, Dot.Visible =
    Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0, 6, 0, 6), Color3.fromRGB(0, 235, 255), 0, false
Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

local Main = Instance.new("Frame", Gui)
Main.Size, Main.Position, Main.BackgroundColor3, Main.BackgroundTransparency, Main.Active, Main.Draggable, Main.ClipsDescendants =
    UDim2.new(0, 294, 0, 474), UDim2.new(1, -310, 0.5, -237), Color3.fromRGB(16, 14, 28), 0.12, true, true, true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
local Stroke = Instance.new("UIStroke", Main) Stroke.Thickness, Stroke.Color = 2, CFG.Colors.AccentA

local Header = Instance.new("Frame", Main)
Header.Size, Header.BackgroundColor3, Header.BackgroundTransparency = UDim2.new(1, 0, 0, 46), Color3.fromRGB(28, 22, 50), 0.25
local Grad = Instance.new("UIGradient", Header)
Grad.Color = ColorSequence.new(CFG.Colors.AccentA, CFG.Colors.AccentB)
Grad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(1, 0.92)})

local Title = Instance.new("TextLabel", Header)
Title.Size, Title.Position, Title.BackgroundTransparency, Title.Text, Title.TextColor3, Title.Font, Title.TextSize, Title.TextXAlignment =
    UDim2.new(1, -104, 1, 0), UDim2.new(0, 14, 0, 0), 1, "DELTA v4.8 PvP", Color3.fromRGB(255, 255, 255), Enum.Font.GothamBlack, 15, Enum.TextXAlignment.Left

local Min = Instance.new("TextButton", Header)
Min.Size, Min.Position, Min.BackgroundColor3, Min.Text, Min.TextColor3, Min.TextSize =
    UDim2.new(0, 28, 0, 28), UDim2.new(1, -68, 0.5, -14), Color3.fromRGB(36, 30, 62), "-", Color3.fromRGB(220, 235, 255), 20
Instance.new("UICorner", Min).CornerRadius = UDim.new(0, 8)
local Close = Instance.new("TextButton", Header)
Close.Size, Close.Position, Close.BackgroundColor3, Close.Text, Close.TextColor3, Close.TextSize =
    UDim2.new(0, 28, 0, 28), UDim2.new(1, -36, 0.5, -14), Color3.fromRGB(68, 26, 56), "x", Color3.fromRGB(255, 185, 230), 20
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 8)

local Tabs = Instance.new("Frame", Main)
Tabs.Size, Tabs.Position, Tabs.BackgroundTransparency = UDim2.new(1, -24, 0, 28), UDim2.new(0, 12, 0, 52), 1
local TabMain = Instance.new("TextButton", Tabs)
TabMain.Size, TabMain.Position, TabMain.BackgroundColor3, TabMain.Text, TabMain.Font, TabMain.TextSize, TabMain.TextColor3 =
    UDim2.new(0.48, 0, 1, 0), UDim2.new(0, 0, 0, 0), Color3.fromRGB(36, 30, 62), "Функции", Enum.Font.GothamBold, 12, Color3.new(1, 1, 1)
Instance.new("UICorner", TabMain).CornerRadius = UDim.new(0, 8)
local TabColor = Instance.new("TextButton", Tabs)
TabColor.Size, TabColor.Position, TabColor.BackgroundColor3, TabColor.Text, TabColor.Font, TabColor.TextSize, TabColor.TextColor3 =
    UDim2.new(0.48, 0, 1, 0), UDim2.new(0.52, 0, 0, 0), Color3.fromRGB(24, 20, 42), "Color", Enum.Font.GothamBold, 12, Color3.fromRGB(190, 200, 230)
Instance.new("UICorner", TabColor).CornerRadius = UDim.new(0, 8)

local Search = Instance.new("TextBox", Main)
Search.Size, Search.Position, Search.BackgroundColor3, Search.TextColor3, Search.Font, Search.TextSize, Search.PlaceholderText, Search.ClearTextOnFocus =
    UDim2.new(1, -24, 0, 30), UDim2.new(0, 12, 0, 86), Color3.fromRGB(28, 23, 48), Color3.fromRGB(240, 245, 255), Enum.Font.GothamMedium, 12, "Поиск функции...", false
Instance.new("UICorner", Search).CornerRadius = UDim.new(0, 8)

local Scroll = Instance.new("ScrollingFrame", Main)
Scroll.Size, Scroll.Position, Scroll.BackgroundTransparency, Scroll.ScrollBarThickness, Scroll.AutomaticCanvasSize =
    UDim2.new(1, -20, 1, -172), UDim2.new(0, 10, 0, 122), 1, 3, Enum.AutomaticSize.Y
Instance.new("UIListLayout", Scroll).Padding = UDim.new(0, 6)

local ColorPage = Instance.new("Frame", Main)
ColorPage.Size, ColorPage.Position, ColorPage.BackgroundTransparency, ColorPage.Visible =
    UDim2.new(1, -24, 1, -138), UDim2.new(0, 12, 0, 88), 1, false
Instance.new("UIListLayout", ColorPage).Padding = UDim.new(0, 10)

local function MakeRainbowSlider(titleText, initial, isHue, onChange)
    local holder = Instance.new("Frame", ColorPage)
    holder.Size, holder.BackgroundColor3 = UDim2.new(1, 0, 0, 52), Color3.fromRGB(26, 22, 46)
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)
    local lbl = Instance.new("TextLabel", holder)
    lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text, lbl.Font, lbl.TextSize, lbl.TextColor3, lbl.TextXAlignment =
        UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 0, 4), 1, titleText, Enum.Font.GothamBold, 12, Color3.fromRGB(235, 240, 255), Enum.TextXAlignment.Left
    local bar = Instance.new("Frame", holder)
    bar.Size, bar.Position, bar.BackgroundColor3 = UDim2.new(1, -20, 0, 14), UDim2.new(0, 10, 0, 28), Color3.new(1, 1, 1)
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    local grad = Instance.new("UIGradient", bar)
    if isHue then
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 80, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
        })
    else
        grad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 225, 255))
    end
    local knob = Instance.new("Frame", bar)
    knob.AnchorPoint, knob.Size, knob.Position, knob.BackgroundColor3 =
        Vector2.new(0.5, 0.5), UDim2.fromOffset(18, 18), UDim2.new(initial, 0, 0.5, 0), Color3.new(1, 1, 1)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local ks = Instance.new("UIStroke", knob) ks.Thickness, ks.Color = 2, Color3.fromRGB(20, 18, 34)
    local dragging = false
    local function UpdateFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        onChange(rel)
    end
    D.Track(bar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true UpdateFromX(inp.Position.X)
        end
    end))
    D.Track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            UpdateFromX(inp.Position.X)
        end
    end))
    D.Track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

MakeRainbowSlider("Оттенок (мотай полоску)", S.ColorHue, true, function(v)
    S.ColorHue, S.ColorRGBMode = v, false
    D.ApplyCustomColors()
end)
MakeRainbowSlider("Насыщенность цвета", S.ColorSat, false, function(v)
    S.ColorSat = v
    D.ApplyCustomColors()
end)

local function MakeColorToggle(txt, key)
    local b = Instance.new("TextButton", ColorPage)
    b.Size, b.BackgroundColor3, b.Text = UDim2.new(1, 0, 0, 32), Color3.fromRGB(28, 24, 48), ""
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", b)
    l.Size, l.Position, l.BackgroundTransparency, l.Text, l.TextColor3, l.Font, l.TextSize, l.TextXAlignment =
        UDim2.new(0.75, 0, 1, 0), UDim2.new(0, 12, 0, 0), 1, txt, Color3.fromRGB(240, 245, 255), Enum.Font.GothamMedium, 12, Enum.TextXAlignment.Left
    local st = Instance.new("Frame", b)
    st.Size, st.Position, st.BackgroundColor3 = UDim2.new(0, 36, 0, 18), UDim2.new(1, -46, 0.5, -9), S[key] and CFG.Colors.AccentA or Color3.fromRGB(60, 58, 80)
    Instance.new("UICorner", st).CornerRadius = UDim.new(1, 0)
    b.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        st.BackgroundColor3 = S[key] and CFG.Colors.AccentA or Color3.fromRGB(60, 58, 80)
        D.ApplyCustomColors()
    end)
end

MakeColorToggle("Красить меню", "LinkMenuColor")
MakeColorToggle("Красить визуалы и ESP", "LinkVisColor")
MakeColorToggle("Плавный RGB перелив", "ColorRGBMode")

local Items, Controls = {}, {}
local function AddCycle(txt, opts, key, fn, getter)
    local b = Instance.new("TextButton", Scroll) b.Size, b.BackgroundColor3, b.Text = UDim2.new(1, -6, 0, 32), Color3.fromRGB(32, 26, 56), ""
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", b) l.Size, l.Position, l.BackgroundTransparency, l.Text, l.TextColor3, l.Font, l.TextSize, l.TextXAlignment =
        UDim2.new(0.54, 0, 1, 0), UDim2.new(0, 12, 0, 0), 1, txt, Color3.fromRGB(240, 240, 255), Enum.Font.GothamMedium, 12, Enum.TextXAlignment.Left
    local cur = getter and getter() or S[key]
    local v = Instance.new("TextLabel", b) v.Size, v.Position, v.BackgroundTransparency, v.Text, v.TextColor3, v.Font, v.TextSize, v.TextXAlignment =
        UDim2.new(0.42, 0, 1, 0), UDim2.new(0.56, -8, 0, 0), 1, tostring(cur), CFG.Colors.AccentA, Enum.Font.GothamBold, 12, Enum.TextXAlignment.Right
    local i = table.find(opts, cur) or 1
    b.MouseButton1Click:Connect(function()
        i = (i % #opts) + 1
        local val = opts[i]
        if key then S[key] = val end
        v.Text = tostring(val)
        if fn then fn(val) end
    end)
    Controls[key or txt] = function()
        local val = getter and getter() or S[key]
        i = table.find(opts, val) or 1
        v.Text = tostring(val)
    end
    table.insert(Items, {btn = b, key = txt:lower()})
end
local function AddToggle(txt, key, fn)
    local b = Instance.new("TextButton", Scroll) b.Size, b.BackgroundColor3, b.Text = UDim2.new(1, -6, 0, 32), Color3.fromRGB(28, 24, 48), ""
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", b) l.Size, l.Position, l.BackgroundTransparency, l.Text, l.TextColor3, l.Font, l.TextSize, l.TextXAlignment =
        UDim2.new(0.74, 0, 1, 0), UDim2.new(0, 12, 0, 0), 1, txt, Color3.fromRGB(240, 240, 255), Enum.Font.GothamMedium, 12, Enum.TextXAlignment.Left
    local st = Instance.new("Frame", b) st.Size, st.Position, st.BackgroundColor3 =
        UDim2.new(0, 36, 0, 18), UDim2.new(1, -46, 0.5, -9), S[key] and CFG.Colors.AccentA or Color3.fromRGB(60, 58, 80)
    Instance.new("UICorner", st).CornerRadius = UDim.new(1, 0)
    local function Sync()
        TweenService:Create(st, TweenInfo.new(0.2), {
            BackgroundColor3 = S[key] and CFG.Colors.AccentA or Color3.fromRGB(60, 58, 80)
        }):Play()
    end
    b.MouseButton1Click:Connect(function() S[key] = not S[key] Sync() if fn then fn(S[key]) end end)
    Controls[key] = Sync
    table.insert(Items, {btn = b, key = txt:lower()})
end

AddCycle("Пресет", {"PvP", "FPS", "Неон"}, "PresetMode", function(name)
    if name == "FPS" then
        S.ShaderMode, S.BloomPreset, S.WeatherMode, S.MotionBlur = "Выкл", "Мягкий", "Выкл", false
        S.FloatingSparks, S.TornadoRing, S.ChineseHat, S.Wings, S.RainbowRGB = false, false, false, false, false
        S.PvPClarity, S.HighlightProps = true, false
    elseif name == "PvP" then
        S.ShaderMode, S.BloomPreset, S.WeatherMode, S.MotionBlur = "Закат", "Мягкий", "Выкл", false
        S.FloatingSparks, S.TornadoRing, S.HighlightPlayers, S.PvPClarity = false, false, true, true
    elseif name == "Неон" then
        S.ShaderMode, S.BloomPreset, S.WeatherMode, S.MotionBlur = "Киберпанк", "Яркий", "Искры", true
        S.FloatingSparks, S.TornadoRing, S.ChineseHat, S.Wings, S.RainbowRGB, S.PvPClarity = true, true, true, true, true, false
    end
    D.ApplyShaders(S.ShaderMode) D.UpdateBlur() D.ApplyWeather(S.WeatherMode)
    D.ApplyCharacterVisuals(LocalPlayer.Character) D.UpdateHighlights()
    for _, f in pairs(Controls) do f() end
end)

AddToggle("Safe Mode (избегание)", "PvPSafeMode", function(v)
    if v then
        D.SafeSaved = {
            ChineseHat = S.ChineseHat, Wings = S.Wings, RainbowRGB = S.RainbowRGB,
            FloatingSparks = S.FloatingSparks, TornadoRing = S.TornadoRing,
            WeatherMode = S.WeatherMode, PvPClarity = S.PvPClarity, PvPFOV = S.PvPFOV, CameraDistance = S.CameraDistance
        }
        S.ChineseHat, S.Wings, S.RainbowRGB, S.FloatingSparks, S.TornadoRing, S.WeatherMode, S.PvPClarity =
            false, false, false, false, false, "Выкл", true
        S.ThirdPerson, S.CameraDistance, S.PvPFOV = true, math.max(S.CameraDistance, 16), math.max(S.PvPFOV, 102)
        D.BaseFOV = S.PvPFOV
    elseif D.SafeSaved then
        for k, val in pairs(D.SafeSaved) do S[k] = val end
        D.SafeSaved, D.BaseFOV = nil, S.PvPFOV
    end
    D.ApplyWeather(S.WeatherMode) D.ApplyCamera() D.ApplyCharacterVisuals(LocalPlayer.Character)
    for _, f in pairs(Controls) do f() end
end)

AddToggle("Target ESP", "TargetESP", function(v) if not v then D.ClearTargetVisuals() end end)
AddCycle("Стиль ESP", {"Ромб", "Кольцо", "Орбита", "Луч"}, "TargetStyle")
AddCycle("Цель ESP", {"Ближайший", "Ручной"}, "TargetMode")

local NextTarget = Instance.new("TextButton", Scroll)
NextTarget.Size, NextTarget.BackgroundColor3, NextTarget.Text = UDim2.new(1, -6, 0, 32), Color3.fromRGB(32, 26, 56), ""
Instance.new("UICorner", NextTarget).CornerRadius = UDim.new(0, 8)
local NextLbl = Instance.new("TextLabel", NextTarget)
NextLbl.Size, NextLbl.Position, NextLbl.BackgroundTransparency = UDim2.new(1, -24, 1, 0), UDim2.new(0, 12, 0, 0), 1
NextLbl.Text, NextLbl.TextColor3, NextLbl.Font, NextLbl.TextSize, NextLbl.TextXAlignment =
    "Сменить цель ESP", Color3.fromRGB(0, 230, 255), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left
NextTarget.MouseButton1Click:Connect(function()
    D.CycleManualTarget()
    if Controls.TargetMode then Controls.TargetMode() end
end)

AddCycle("Радар профиль", {"Близко", "Средне", "Дальше"}, nil, D.SetRadarProfile, function() return CFG.Radar.Profile end)
AddToggle("Радар угрозы", "RadarAlert")
AddToggle("Анти-тряска камеры", "AntiSpinCam")
AddToggle("Клип / Мини-HUD", "ClipMode", function(v)
    Main.Visible = not v
    Hud.Visible = S.ShowHUD
    if v then SafeBadge.Visible = false D.ClearTargetVisuals() end
end)
AddToggle("Прицел-точка", "PvPDot", function(v) Dot.Visible = v end)
AddCycle("FOV PvP", {88, 95, 102, 108}, "PvPFOV", function(v) D.BaseFOV = v if not S.DynamicFOV then Camera.FieldOfView = v end end)
AddToggle("PvP Clarity", "PvPClarity", function(v)
    S.MotionBlur, S.FloatingSparks = not v, not v
    if v then S.BloomPreset = "Мягкий" D.ApplyShaders(S.ShaderMode) end
    D.UpdateBlur() D.ApplyCharacterVisuals(LocalPlayer.Character)
    for _, k in ipairs({"MotionBlur", "FloatingSparks", "BloomPreset"}) do if Controls[k] then Controls[k]() end end
end)
AddCycle("Небо", {"Закат", "Киберпанк", "Космос", "Выкл"}, "ShaderMode", D.ApplyShaders)
AddCycle("Bloom", {"Мягкий", "Яркий", "Ультра"}, "BloomPreset", function() D.ApplyShaders(S.ShaderMode) end)
AddCycle("Погода", {"Искры", "Снег", "Дождь", "Выкл"}, "WeatherMode", D.ApplyWeather)
AddToggle("3-е лицо", "ThirdPerson", D.ApplyCamera)
AddCycle("Дистанция", {8, 12, 16, 22}, "CameraDistance", D.ApplyCamera)
AddToggle("Китайская шляпа", "ChineseHat", function() D.ApplyChineseHat(LocalPlayer.Character) end)
AddToggle("RGB ободок шляпы", "HatRGB")
AddToggle("Крылья", "Wings", function() D.ApplyWings(LocalPlayer.Character) end)
AddToggle("Вихрь прыжка", "JumpVortex")
AddToggle("Шлейф и свет", "NeonAura", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Искры", "FloatingSparks", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Торнадо", "TornadoRing", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Кристалл", "CrystalChar", function(v) D.ApplyCrystal(LocalPlayer.Character, v) end)
AddToggle("RGB аура", "RainbowRGB")
AddToggle("ESP игроков", "HighlightPlayers", D.UpdateHighlights)
AddToggle("ESP вещей", "HighlightProps", D.UpdateHighlights)
AddToggle("Blur", "MotionBlur", D.UpdateBlur)
AddToggle("Динамик FOV", "DynamicFOV", function(v) if not v then Camera.FieldOfView = D.DefaultFOV end end)
AddToggle("HUD FPS", "ShowHUD", function(v) Hud.Visible = v end)

Search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = Search.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
    for _, it in ipairs(Items) do it.btn.Visible = (q == "" or it.key:find(q, 1, true) ~= nil) end
end)

local function SetTab(isColor)
    ColorPage.Visible = isColor
    Search.Visible, Scroll.Visible = not isColor, not isColor
    TabMain.BackgroundColor3 = not isColor and Color3.fromRGB(36, 30, 62) or Color3.fromRGB(24, 20, 42)
    TabColor.BackgroundColor3 = isColor and Color3.fromRGB(36, 30, 62) or Color3.fromRGB(24, 20, 42)
end
TabMain.MouseButton1Click:Connect(function() SetTab(false) end)
TabColor.MouseButton1Click:Connect(function() SetTab(true) end)

local FixCam = Instance.new("TextButton", Main)
FixCam.Size, FixCam.Position, FixCam.BackgroundColor3, FixCam.Text, FixCam.TextColor3, FixCam.Font, FixCam.TextSize =
    UDim2.new(1, -24, 0, 32), UDim2.new(0, 12, 1, -40), Color3.fromRGB(48, 28, 66), "Сброс камеры / FOV", Color3.fromRGB(255, 215, 255), Enum.Font.GothamBold, 12
Instance.
