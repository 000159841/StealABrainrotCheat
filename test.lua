-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage:WaitForChild("Packages")
local Net = require(Packages.Net)
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local RagdollModule = require(Packages.Ragdoll)
local CombatController = Net:RemoteEvent("CombatService/ApplyImpulse")

-- Functions
local function FindCharacterAncestor(Parent)
	if Parent and Parent ~= workspace then
		local humanoid = Parent:FindFirstChild("Humanoid")
		if humanoid then
			return Parent, humanoid
		else
			return FindCharacterAncestor(Parent.Parent)
		end
	end
	return nil
end

local function CreateBeam(startPos, endPos)
	local beam = Instance.new("Part")
	beam.Name = "LaserBeam"
	beam.BrickColor = BrickColor.new("Really red")
	beam.Material = Enum.Material.Neon
	beam.Anchored = true
	beam.CanCollide = false
	beam.Transparency = 0.2
	local distance = (endPos - startPos).Magnitude
	beam.Size = Vector3.new(0.2, 0.2, distance)
	beam.CFrame = CFrame.new(startPos, endPos) * CFrame.new(0, 0, -distance / 2)
	beam.Parent = workspace
	Debris:AddItem(beam, 0.5)
	return beam
end

local function TagHumanoid(humanoid, player)
	local Creator_Tag = Instance.new("ObjectValue")
	Creator_Tag.Name = "creator"
	Creator_Tag.Value = player
	Debris:AddItem(Creator_Tag, 2)
	Creator_Tag.Parent = humanoid
end

-- Event Connection
Net:RemoteEvent("SuperCape/LaserEyes").OnServerEvent:Connect(function(player, hitCFrame, targetPart)
	if not player.Character or not hitCFrame then return end
	local tool = player.Character:FindFirstChildWhichIsA("Tool")
	if not tool or tool.Name ~= "Laser Cape" or not tool.Enabled then return end
	tool.Enabled = false

	local head = player.Character:FindFirstChild("Head")
	if not head then
		tool.Enabled = true
		return
	end

	local root = player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		tool.Enabled = true
		return
	end

	local upperTorso = player.Character:FindFirstChild("UpperTorso")
	local neck = upperTorso and upperTorso:FindFirstChild("Neck")

	local targetPos = hitCFrame.Position
	local targetCharacter, targetHumanoid = nil, nil

	if targetPart then
		targetCharacter, targetHumanoid = FindCharacterAncestor(targetPart)
		if targetCharacter then
			local targetHead = targetCharacter:FindFirstChild("Head")
			if targetHead then
				targetPos = targetHead.Position
			end
		end
	end

	local startPos = head.Position
	local direction = (targetPos - startPos).Unit
	local lookVector = root.CFrame.LookVector
	local dot = lookVector:Dot(direction)
	if dot < 0.3 then
		direction = lookVector
	end

	local endPos = startPos + direction * 100

	CreateBeam(startPos, endPos)

	if targetCharacter and targetHumanoid and targetCharacter ~= player.Character then
		local hasForceField = targetCharacter:FindFirstChildWhichIsA("ForceField") ~= nil
		if not hasForceField then
			TagHumanoid(targetHumanoid, player)
			local root = targetCharacter:FindFirstChild("HumanoidRootPart") or targetCharacter:FindFirstChild("Torso")
			if root then
				-- Apply impulse or other effects here
			end
			local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
			if targetPlayer then
				targetPlayer:SetAttribute("Stealing", false)
			end
			CombatController:FireClient(targetPlayer, 900, direction)

			RagdollModule.TimedRagdoll(targetCharacter, 2)
		end
	end

	tool.Enabled = true
end)

-- Tool Equipped Event
local tool = script.Parent
tool.Equipped:Connect(function()
	local player = script:FindFirstAncestorWhichIsA("Player") or Players:GetPlayerFromCharacter(script.Parent.Parent)
	if player and player:GetAttribute("Stealing") then
		tool.Parent = player.Backpack
	end
end)

-- Client Script for Laser Cape
local mouse = game.Players.LocalPlayer:GetMouse()
mouse.Button1Down:Connect(function()
	local tool = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
	if tool and tool.Name == "Laser Cape" then
		Net:RemoteEvent("SuperCape/LaserEyes"):FireServer(mouse.Hit, mouse.Target)
	end
end)

-- Menu UI
local Library = loadstring(game:HttpGet('https://pastefy.app/sOFPrF6a/raw'))()
local api = loadstring(game:HttpGet('https://sdkapi-public.luarmor.net/library.lua'))()

-- Définir l'ID du script
api.script_id = 'cd22bffdfefc799f64ff2a0332d5adeb'

-- Créer la fenêtre de l'interface utilisateur
local Window = Library:Window({
	Title = 'Steal a Brainrot Menu | Key System',
	Desc = 'Menu pour Steal a Brainrot',
	Icon = 94425520075595, -- Remplace par l'ID de l'icône que tu veux
	Theme = 'Trax',
	Config = {
		Keybind = Enum.KeyCode.T,
		Size = UDim2.new(0, 500, 0, 400),
	},
	CloseUIButton = {
		Enabled = true,
		Text = 'close',
	},
})

-- Vérifier si une clé est déjà enregistrée
if isfile('Trax_Keys/Steal_Brainrot_Menu') then
	script_key = readfile('Trax_Keys/Steal_Brainrot_Menu')
	if script_key and api.check_key(script_key).code == 'KEY_VALID' then
		game:GetService('CoreGui')['Dummy Kawaii']:Destroy()
		api.load_script()
		if not _G.AutoLoad then
			game:GetService('StarterGui'):SetCore('SendNotification', {
				Title = 'Success',
				Text = 'Loaded with saved key',
				Duration = 5,
			})
		return
	end
	end
end

-- Créer les onglets de l'interface utilisateur
local tab1 = Window:Tab({ Title = 'Get Key', Icon = 119591742504251 })
local tab2 = Window:Tab({ Title = 'Redeem', Icon = 139729696247144 })
local tab3 = Window:Tab({ Title = 'Features', Icon = 139729696247144 })

tab1:Section({ Title = 'Get Key' })
tab2:Section({ Title = 'Enter Key' })
tab3:Section({ Title = 'Features' })

tab1:Code({
	Title = 'Get Key',
	Code = 'discord.gg/fmqb7UGkyd', -- Remplace par ton lien Discord
})

tab1:Button({
	Title = 'Copy Key Link',
	Desc = 'Copies the Discord invite',
	Callback = function()
		setclipboard('https://discord.gg/fmqb7UGkyd') -- Remplace par ton lien Discord
		Window:Notify({
			Title = 'Copied',
			Desc = 'Invite link copied to clipboard',
			Time = 4,
		})
	end,
})

local key = ''
tab2:Textbox({
	Title = 'Key',
	Desc = 'Enter your key',
	Placeholder = '',
	Value = '',
	ClearTextOnFocus = false,
	Callback = function(Text)
		key = tostring(Text or ''):gsub('%s+', '')
	end,
})

tab2:Button({
	Title = 'Activate',
	Desc = 'Check key',
	Callback = function()
		if #key ~= 32 then
			Window:Notify({ Title = 'Error', Desc = 'Invalid key', Time = 3 })
			return
		end

		script_key = key
		local status = api.check_key(script_key)

		if status.code == 'KEY_VALID' then
			game:GetService('StarterGui'):SetCore('SendNotification', {
				Title = 'Success',
				Text = 'Key valid',
				Duration = 5,
			})
			makefolder('Trax_Keys')
			writefile('Trax_Keys/Steal_Brainrot_Menu', script_key)
			game:GetService('CoreGui')['Dummy Kawaii']:Destroy()

			api.load_script()
		elseif status.code == 'KEY_INCORRECT' then
			Window:Notify({
				Title = 'Error',
				Desc = 'Incorrect key/expired key',
				Time = 5,
			})
		elseif status.code == 'KEY_HWID_LOCKED' then
			Window:Notify({
				Title = 'HWID Locked',
				Desc = 'Reset HWID in the luarmor panel, or the key is already used',
				Time = 5,
			})
		else
			Window:Notify({
				Title = 'error',
				Desc = tostring(status.code or 'Try again later'),
				Time = 5,
			})
		end
	end,
})

-- Fonctionnalités avancées
local function autoFarm()
    while true do
        for _, brainrot in ipairs(workspace:GetChildren()) do
            if brainrot:FindFirstChild("Brainrot") then
                brainrot.PrimaryPart.CFrame = player.Character.HumanoidRootPart.CFrame
            end
        end
        wait(1)
    end
end

local function esp()
    for _, player in ipairs(game.Players:GetPlayers()) do
        local billboardGui = Instance.new("BillboardGui")
        billboardGui.Size = UDim2.new(1, 0, 1, 0)
        billboardGui.StudsOffset = Vector3.new(0, 3, 0)
        billboardGui.AlwaysOnTop = true
        billboardGui.Parent = player.Character

        local textLabel = Instance.new("TextLabel")
        textLabel.Size = UDim2.new(1, 0, 1, 0)
        textLabel.BackgroundTransparency = 1
        textLabel.Text = player.Name
        textLabel.TextColor3 = Color3.new(1, 1, 1)
        textLabel.TextScaled = true
        textLabel.Parent = billboardGui
    end
end

local function teleportToBrainrot(brainrot)
    player.Character.HumanoidRootPart.CFrame = brainrot.PrimaryPart.CFrame
end

-- Activer les fonctionnalités
autoFarm()
esp()

-- Exemple d'utilisation de la téléportation
for _, brainrot in ipairs(workspace:GetChildren()) do
    if brainrot:FindFirstChild("Brainrot") then
        teleportToBrainrot(brainrot)
        break
    end
end

-- Aimbot
local aimbotEnabled = false
local aimbotTarget = nil

local function aimbot()
    while aimbotEnabled do
        if aimbotTarget then
            local targetPos = aimbotTarget.HumanoidRootPart.Position
            local playerPos = player.Character.HumanoidRootPart.Position
            local direction = (targetPos - playerPos).Unit
            player.Character.HumanoidRootPart.CFrame = CFrame.new(playerPos, targetPos)
        end
        wait(0.1)
    end
end

tab3:Toggle({
	Title = 'Aimbot',
	Desc = 'Enable Aimbot',
	Callback = function(value)
		aimbotEnabled = value
		if value then
			aimbotTarget = game.Players.LocalPlayer.Character
			coroutine.wrap(aimbot)()
		end
	end,
})

-- Laser Bug
local function laserBug()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Packages = ReplicatedStorage:WaitForChild("Packages")
    local Net = require(Packages.Net)
    local Players = game:GetService("Players")
    local Debris = game:GetService("Debris")
    local RagdollModule = require(Packages.Ragdoll)
    local CombatController = Net:RemoteEvent("CombatService/ApplyImpulse")

    local function FindCharacterAncestor(Parent)
        if Parent and Parent ~= workspace then
            local humanoid = Parent:FindFirstChild("Humanoid")
            if humanoid then
                return Parent, humanoid
            else
                return FindCharacterAncestor(Parent.Parent)
            end
        end
        return nil
    end

    local function CreateBeam(startPos, endPos)
        local beam = Instance.new("Part")
        beam.Name = "LaserBeam"
        beam.BrickColor = BrickColor.new("Really red")
        beam.Material = Enum.Material.Neon
        beam.Anchored = true
        beam.CanCollide = false
        beam.Transparency = 0.2
        local distance = (endPos - startPos).Magnitude
        beam.Size = Vector3.new(0.2, 0.2, distance)
        beam.CFrame = CFrame.new(startPos, endPos) * CFrame.new(0, 0, -distance / 2)
        beam.Parent = workspace
        Debris:AddItem(beam, 0.5)
        return beam
    end

    local function TagHumanoid(humanoid, player)
        local Creator_Tag = Instance.new("ObjectValue")
        Creator_Tag.Name = "creator"
        Creator_Tag.Value = player
        Debris:AddItem(Creator_Tag, 2)
        Creator_Tag.Parent = humanoid
    end

    Net:RemoteEvent("SuperCape/LaserEyes").OnServerEvent:Connect(function(player, hitCFrame, targetPart)
        if not player.Character or not hitCFrame then return end
        local tool = player.Character:FindFirstChildWhichIsA("Tool")
        if not tool or tool.Name ~= "Laser Cape" or not tool.Enabled then return end
        tool.Enabled = false

        local head = player.Character:FindFirstChild("Head")
        if not head then
            tool.Enabled = true
            return
        end

        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if not root then
            tool.Enabled = true
            return
        end

        local upperTorso = player.Character:FindFirstChild("UpperTorso")
        local neck = upperTorso and upperTorso:FindFirstChild("Neck")

        local targetPos = hitCFrame.Position
        local targetCharacter, targetHumanoid = nil, nil

        if targetPart then
            targetCharacter, targetHumanoid = FindCharacterAncestor(targetPart)
            if targetCharacter then
                local targetHead = targetCharacter:FindFirstChild("Head")
                if targetHead then
                    targetPos = targetHead.Position
                end
            end
        end

        local startPos = head.Position
        local direction = (targetPos - startPos).Unit
        local lookVector = root.CFrame.LookVector
        local dot = lookVector:Dot(direction)
        if dot < 0.3 then
            direction = lookVector
        end

        local endPos = startPos + direction * 100

        CreateBeam(startPos, endPos)

        if targetCharacter and targetHumanoid and targetCharacter ~= player.Character then
            local hasForceField = targetCharacter:FindFirstChildWhichIsA("ForceField") ~= nil
            if not hasForceField then
                TagHumanoid(targetHumanoid, player)
                local root = targetCharacter:FindFirstChild("HumanoidRootPart") or targetCharacter:FindFirstChild("Torso")
                if root then

                end
                local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
                if targetPlayer then
                    targetPlayer:SetAttribute("Stealing", false)
                end
                CombatController:FireClient(targetPlayer, 900, direction)

                RagdollModule.TimedRagdoll(targetCharacter, 2)
            end
        end

        tool.Enabled = true
    end)

    local tool = script.Parent
    tool.Equipped:Connect(function()
        local player = script:FindFirstAncestorWhichIsA("Player") or Players:GetPlayerFromCharacter(script.Parent.Parent)
        if player and player:GetAttribute("Stealing") then
            tool.Parent = player.Backpack
        end
    end)

    local mouse = game.Players.LocalPlayer:GetMouse()
    mouse.Button1Down:Connect(function()
        local tool = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
        if tool and tool.Name == "Laser Cape" then
            Net:RemoteEvent("SuperCape/LaserEyes"):FireServer(mouse.Hit, mouse.Target)
        end
   
