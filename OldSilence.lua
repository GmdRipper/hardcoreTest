local G = getgenv()

local function loadJumpImage(assetValue, cachePrefix)
    if typeof(assetValue) ~= "string" then
        return ""
    end

    if assetValue:match("^rbxassetid://") or assetValue:match("^rbxasset://") then
        return assetValue
    end

    if assetValue:match("^https?://") and writefile and (getcustomasset or getsynasset) and isfile then
        local fileName = (cachePrefix or "jump_img") .. ".png"
        if not isfile(fileName) then
            local ok, data = pcall(function()
                return game:HttpGet(assetValue)
            end)
            if ok and data and #data > 0 then
                pcall(function()
                    writefile(fileName, data)
                end)
            end
        end

        if isfile(fileName) then
            local ok, asset = pcall(function()
                return (getcustomasset or getsynasset)(fileName)
            end)
            if ok and asset then
                return asset
            end
        end
    end

    return assetValue
end

local function loadJumpSound(soundConfig)
    if type(soundConfig) ~= "table" or not soundConfig[1] then
        return nil
    end

    local sound = Instance.new("Sound")
    local numberId = tostring(soundConfig[1]):gsub("%D", "")
    sound.SoundId = "rbxassetid://" .. numberId
    sound.Parent = workspace

    if type(soundConfig[2]) == "table" then
        for prop, val in pairs(soundConfig[2]) do
            if prop ~= "SoundId" and prop ~= "Parent" then
                pcall(function()
                    sound[prop] = val
                end)
            end
        end
    end

    return sound
end

G.LoadGithubModel = function(url)
    if not (writefile and getcustomasset and request) then
        return nil
    end

    local function generateFileName(u)
        local hash = 0
        for i = 1, #u do
            hash = (hash * 31 + string.byte(u, i)) % 2^32
        end
        return "silence_" .. tostring(hash) .. ".rbxm"
    end

    local fileName = generateFileName(url)

    local success, exists = pcall(function()
        return isfile and isfile(fileName)
    end)

    if success and exists then
        local assetId = getcustomasset(fileName)
        local loadSuccess, result = pcall(function()
            return game:GetObjects(assetId)[1]
        end)

        if loadSuccess and result then
            return result
        end
    end

    local response = request({
        Url = url,
        Method = "GET"
    })

    if response.StatusCode ~= 200 then
        return nil
    end

    writefile(fileName, response.Body)

    local assetId = getcustomasset(fileName)
    local loadSuccess, result = pcall(function()
        return game:GetObjects(assetId)[1]
    end)

    if loadSuccess and result then
        return result
    end

    return nil
end

local SilenceAchievement = {
    Title = "Eyes Closed Ears open",
    Desc = "Stay silent or I wont be heard",
    Reason = "Encounter Silence",
    Image = "rbxassetid://75011294666686",
}

local function GiveSilenceAchievement()
    local player = game:GetService("Players").LocalPlayer
    local tweenService = game:GetService("TweenService")
    local playerGui = player and player:FindFirstChild("PlayerGui")
    local mainUI = playerGui and playerGui:FindFirstChild("MainUI")
    local holder = mainUI and mainUI:FindFirstChild("AchievementsHolder")
    local template = holder and holder:FindFirstChild("Achievement")

    if not template then
        return
    end

    task.spawn(function()
        local frame = template:Clone()
        frame.Name = "LiveAchievement"
        frame.Frame.Details.Title.Text = SilenceAchievement.Title
        frame.Frame.Details.Desc.Text = SilenceAchievement.Desc
        frame.Frame.Details.Reason.Text = SilenceAchievement.Reason
        frame.Frame.ImageLabel.Image = SilenceAchievement.Image
        frame.Size = UDim2.new(0, 0, 0, 0)
        frame.Frame.Position = UDim2.new(1.1, 0, 0, 0)
        frame.Visible = true
        frame.Parent = holder

        if frame:FindFirstChild("Sound") then
            frame.Sound:Play()
        end

        frame:TweenSize(UDim2.new(1, 0, 0.2, 0), "In", "Quad", 0.8, true)
        task.wait(0.8)
        frame.Frame:TweenPosition(UDim2.new(0, 0, 0, 0), "Out", "Quad", 0.5, true)
        tweenService:Create(frame.Frame.Glow, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            ImageTransparency = 1
        }):Play()
        task.wait(8)
        frame.Frame:TweenPosition(UDim2.new(1.1, 0, 0, 0), "In", "Quad", 0.5, true)
        task.wait(0.5)
        frame:TweenSize(UDim2.new(1, 0, -0.1, 0), "InOut", "Quad", 0.5, true)
        task.wait(0.5)

        frame:Destroy()
    end)
end

local SilenceJumpscareConfig = {
    Image1 = "rbxassetid://11395251069",
    Image2 = "rbxassetid://11395251069",
    Shake = true,
    Sound1 = {
        10483790459,
        { Volume = 0.5 },
    },
    Sound2 = {
        10483837590,
        { Volume = 0.5 },
    },
    Flashing = {
        true,
        Color3.fromRGB(48, 25, 52),
    },
    Tease = {
        false,
        Min = 1,
        Max = 1,
    },
}

local function runSilenceJumpscare(config)
    local tweenService = game:GetService("TweenService")
    local coreGui = game:GetService("CoreGui")

    local image1 = loadJumpImage(config.Image1, "silence_jump1")
    local image2 = loadJumpImage(config.Image2, "silence_jump2")
    local sound1 = config.Sound1 and loadJumpSound(config.Sound1) or nil
    local sound2 = config.Sound2 and loadJumpSound(config.Sound2) or nil

    local JumpscareGui = Instance.new("ScreenGui")
    local Background = Instance.new("Frame")
    local Face = Instance.new("ImageLabel")

    JumpscareGui.Name = "JumpscareGui"
    JumpscareGui.IgnoreGuiInset = true
    JumpscareGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    Background.Name = "Background"
    Background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Background.BorderSizePixel = 0
    Background.Size = UDim2.new(1, 0, 1, 0)
    Background.ZIndex = 999

    Face.Name = "Face"
    Face.AnchorPoint = Vector2.new(0.5, 0.5)
    Face.BackgroundTransparency = 1
    Face.Position = UDim2.new(0.5, 0, 0.5, 0)
    Face.ResampleMode = Enum.ResamplerMode.Pixelated
    Face.Size = UDim2.new(0, 150, 0, 150)
    Face.Image = image1

    Face.Parent = Background
    Background.Parent = JumpscareGui

    local parentSuccess = pcall(function()
        JumpscareGui.Parent = coreGui
    end)
    if not parentSuccess or not JumpscareGui.Parent then
        local player = game:GetService("Players").LocalPlayer
        local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            JumpscareGui.Parent = playerGui
        end
    end

    local teaseConfig = config.Tease or { false, Min = 1, Max = 1 }
    local absHeight = JumpscareGui.AbsoluteSize.Y
    if absHeight <= 0 and workspace.CurrentCamera then
        absHeight = workspace.CurrentCamera.ViewportSize.Y
    end
    if absHeight <= 0 then
        absHeight = 720
    end

    local minTeaseSize = absHeight / 5
    local maxTeaseSize = absHeight / 2.5

    if teaseConfig[1] then
        local teaseAmount = math.random(teaseConfig.Min or 1, teaseConfig.Max or 1)

        if sound1 then
            sound1:Play()
        end

        for _ = teaseConfig.Min or 1, teaseAmount do
            task.wait(math.random(100, 200) / 100)

            local growFactor = (maxTeaseSize - minTeaseSize) / math.max(teaseAmount, 1)
            Face.Size = UDim2.new(0, Face.AbsoluteSize.X + growFactor, 0, Face.AbsoluteSize.Y + growFactor)
        end

        task.wait(math.random(100, 200) / 100)
    end

    if config.Flashing and config.Flashing[1] then
        task.spawn(function()
            while JumpscareGui.Parent do
                Background.BackgroundColor3 = config.Flashing[2] or Color3.fromRGB(48, 25, 52)
                task.wait(math.random(25, 100) / 1000)
                Background.BackgroundColor3 = Color3.new(0, 0, 0)
                task.wait(math.random(25, 100) / 1000)
            end
        end)
    end

    if config.Shake then
        task.spawn(function()
            local origin = Face.Position

            while JumpscareGui.Parent do
                Face.Position = origin + UDim2.new(0, math.random(-10, 10), 0, math.random(-10, 10))
                Face.Rotation = math.random(-5, 5)

                task.wait()
            end
        end)
    end

    Face.Image = image2
    Face.Size = UDim2.new(0, maxTeaseSize, 0, maxTeaseSize)

    if sound2 then
        sound2:Play()
    end

    tweenService:Create(
        Face,
        TweenInfo.new(0.75),
        {
            Size = UDim2.new(0, absHeight * 3, 0, absHeight * 3),
            ImageTransparency = 0.5
        }
    ):Play()

    task.wait(0.75)
    JumpscareGui:Destroy()

    if sound1 then
        sound1:Destroy()
    end

    if sound2 then
        sound2:Destroy()
    end
end

local activeMovementConn = nil

local function setEntityCFrame(entity, entityPart, cf)
    if typeof(entity) == "Instance" and entity:IsA("Model") then
        if entity.PrimaryPart then
            entity:PivotTo(cf)
            return
        end
    end
    if entityPart and entityPart.Parent then
        entityPart.CFrame = cf
    end
end

local function dragEntityToPos(entity, entityPart, pos, speed)
    if activeMovementConn then
        activeMovementConn:Disconnect()
        activeMovementConn = nil
    end

    local runService = game:GetService("RunService")
    local targetPos = Vector3.new(pos.X, pos.Y, pos.Z)

    activeMovementConn = runService.Stepped:Connect(function(_, step)
        if not entity or not entity.Parent or not entityPart or not entityPart.Parent then
            if activeMovementConn then
                activeMovementConn:Disconnect()
                activeMovementConn = nil
            end
            return
        end

        if entity:GetAttribute("NoAI") then
            return
        end

        local currentPos = entityPart.Position
        local diff = targetPos - currentPos

        if diff.Magnitude > 0.1 then
            local stepDist = math.min(step * speed, diff.Magnitude)
            setEntityCFrame(entity, entityPart, CFrame.new(currentPos + diff.Unit * stepDist))
        else
            if activeMovementConn then
                activeMovementConn:Disconnect()
                activeMovementConn = nil
            end
        end
    end)

    repeat
        task.wait()
    until not activeMovementConn or not activeMovementConn.Connected
end

local function Silence()
    if not game.ReplicatedStorage:FindFirstChild("ClientModules") then
        return
    end

    if not game.ReplicatedStorage.ClientModules:FindFirstChild("Module_Events") then
        return
    end

    if not workspace:FindFirstChild("CurrentRooms") then
        return
    end

    local required = require(game.ReplicatedStorage.ClientModules.Module_Events)
    local currentRooms = workspace:FindFirstChild("CurrentRooms")
    local moveSpeed = 15
    local heightOffset = 0
    local heightVector = Vector3.new(0, 3.4 + heightOffset, 0)
    local entity = nil
    local killed = false

    local rawUrl = "https://raw.githubusercontent.com/Francisco1692qzd/RevivedOldHardcore/main/oldSilence.rbxm"

    if G.LoadGithubModel then
        entity = G.LoadGithubModel(rawUrl)
    end

    if not entity then
        return
    end

    if entity:IsA("Model") then
        entity.PrimaryPart = entity.PrimaryPart or entity:FindFirstChildWhichIsA("BasePart")
        if entity.PrimaryPart then
            entity.PrimaryPart.Anchored = true
        end
    end
    entity:SetAttribute("NoAI", false)

    local entityPart = (entity:IsA("Model") and entity.PrimaryPart) or entity:FindFirstChildWhichIsA("BasePart")

    if not entityPart then
        entity:Destroy()
        return
    end

    entityPart.Anchored = true

    local entityNodes = {}
    for _, room in ipairs(currentRooms:GetChildren()) do
        local nodes = room:FindFirstChild("Nodes")
        if nodes then
            local sortedNodes = nodes:GetChildren()
            table.sort(sortedNodes, function(a, b)
                local numA = tonumber(a.Name)
                local numB = tonumber(b.Name)
                if numA and numB then
                    return numA < numB
                end
                return a.Name < b.Name
            end)

            for _, node in ipairs(sortedNodes) do
                entityNodes[#entityNodes + 1] = node
            end
        end
    end

    if #entityNodes == 0 then
        entity:Destroy()
        return
    end

    local startNodeOffset = 50
    setEntityCFrame(entity, entityPart, entityNodes[1].CFrame * CFrame.new(0, 0, startNodeOffset) + heightVector)
    entity.Parent = workspace

    task.wait(1)

    local function canSeeTarget(target, size)
        if killed == true then
            return false
        end

        if target:GetAttribute("Hiding") then
            return false
        end

        local targetRoot = target:FindFirstChild("HumanoidRootPart")

        if not targetRoot then
            return false
        end

        local offset = targetRoot.Position - entityPart.Position

        if offset.Magnitude == 0 or offset.Magnitude > size then
            return false
        end

        local ray = Ray.new(entityPart.Position, offset)
        local hit = workspace:FindPartOnRay(ray, entity)

        if hit and hit:IsDescendantOf(target) then
            return true
        end

        return false
    end

    local function ForceSilenceDeathHint(char)
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local hints = {
            "You died to who you call Silence",
            "Stay as silent as possible when you suspect its coming, so you know when to hide!",
            "Its slow, but hard to hear",
            "so hide!"
        }

        pcall(function()
            local playerStats = ReplicatedStorage.GameStats:FindFirstChild("Player_" .. char.Name)
            if playerStats and playerStats:FindFirstChild("Total")
                and playerStats.Total:FindFirstChild("DeathCause") then
                playerStats.Total.DeathCause.Value = "Silence"
            end
        end)

        pcall(function()
            if ReplicatedStorage:FindFirstChild("RemotesFolder") then
                local remotesFolder = ReplicatedStorage:FindFirstChild("RemotesFolder")
                if remotesFolder:FindFirstChild("DeathHint") then
                    firesignal(remotesFolder.DeathHint.OnClientEvent, hints, "Blue")
                end
            elseif ReplicatedStorage:FindFirstChild("Bricks") then
                local remotesFolder = ReplicatedStorage:FindFirstChild("Bricks")
                if remotesFolder:FindFirstChild("DeathHint") then
                    firesignal(remotesFolder.DeathHint.OnClientEvent, hints)
                end
            end
        end)
    end

    task.spawn(function()
        while entity ~= nil and entityPart ~= nil and entity.Parent do
            task.wait(0.1)

            local player = game.Players.LocalPlayer

            if player.Character ~= nil
                and player.Character:FindFirstChild("HumanoidRootPart")
                and player.Character:FindFirstChild("Humanoid") then

                local character = player.Character
                local humanoid = character:FindFirstChildOfClass("Humanoid")

                if humanoid
                    and humanoid.Health > 0
                    and canSeeTarget(character, 50)
                    and not character:GetAttribute("Hiding") then

                    killed = true

                    pcall(function()
                        local ReplicatedStorage = game:GetService("ReplicatedStorage")
                        local playerStats = ReplicatedStorage.GameStats:FindFirstChild("Player_" .. character.Name)
                        if playerStats and playerStats:FindFirstChild("Total")
                            and playerStats.Total:FindFirstChild("DeathCause") then
                            playerStats.Total.DeathCause.Value = "Silence"
                        end
                    end)

                    pcall(function()
                        runSilenceJumpscare(SilenceJumpscareConfig)
                    end)

                    ForceSilenceDeathHint(character)

                    if humanoid.Parent and humanoid.Health > 0 then
                        humanoid:TakeDamage(100)
                        if humanoid.Health > 0 then
                            humanoid.Health = 0
                        end
                    end

                    task.delay(0.05, function()
                        ForceSilenceDeathHint(character)
                    end)
                    task.delay(0.25, function()
                        ForceSilenceDeathHint(character)
                    end)

                    break
                end
            end
        end
    end)

    local enteredRooms = {}
    for nodeIdx = 1, #entityNodes do
        if not entityPart or not entityPart.Parent then
            break
        end

        local node = entityNodes[nodeIdx]
        if node and node.Parent then
            local room = node:FindFirstAncestorWhichIsA("Model")
            if room and not table.find(enteredRooms, room) then
                table.insert(enteredRooms, room)
                pcall(function()
                    if required.breakLights then
                        required.breakLights(room)
                    end
                end)
            end

            dragEntityToPos(entity, entityPart, node.Position + heightVector, moveSpeed)
        end
    end

    if activeMovementConn then
        activeMovementConn:Disconnect()
        activeMovementConn = nil
    end

    if entity then
        game:GetService("Debris"):AddItem(entity, 0.01)
    end
    task.wait(0.02)

    GiveSilenceAchievement()
end

pcall(Silence)
