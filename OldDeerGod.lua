local G = getgenv()

local function GetGitSound(GithubSnd, SoundName)
    if not (writefile and (getcustomasset or getsynasset) and isfile) then
        return nil
    end

    if not isfile(SoundName .. ".mp3") then
        local success, res = pcall(function()
            return game:HttpGet(GithubSnd)
        end)
        if success and res then
            writefile(SoundName .. ".mp3", res)
        else
            return nil
        end
    end

    local sound = Instance.new("Sound")
    sound.SoundId = (getcustomasset or getsynasset)(SoundName .. ".mp3")
    sound.Looped = true
    return sound
end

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

G.LoadGithubModel = function(url, forceRefresh, retryCount)
    retryCount = retryCount or 0

    if retryCount >= 3 then
        return nil
    end

    if not (writefile and getcustomasset and request and isfile and delfile) then
        return nil
    end

    forceRefresh = forceRefresh or false

    local function getFileNameFromUrl(u)
        local modelName = u:match("([^/]+)%.rbxm$")
            or u:match("([^/]+)%.rbxmx$")
            or "model"

        modelName = modelName:gsub("[^%w_%-]", "_")
        return "deer_god_" .. modelName .. ".rbxm"
    end

    local fileName = getFileNameFromUrl(url)

    if retryCount > 0 then
        task.wait(1)

        if isfile(fileName) then
            pcall(function()
                delfile(fileName)
            end)
        end
    end

    if forceRefresh and isfile(fileName) then
        pcall(function()
            delfile(fileName)
        end)
    end

    local fileExists = isfile(fileName)

    if not fileExists then
        local response = request({
            Url = url,
            Method = "GET"
        })

        if response.StatusCode ~= 200 then
            return G.LoadGithubModel(url, forceRefresh, retryCount + 1)
        end

        local writeSuccess = pcall(function()
            writefile(fileName, response.Body)
        end)

        if not writeSuccess then
            return G.LoadGithubModel(url, forceRefresh, retryCount + 1)
        end
    end

    local assetId
    local assetSuccess, assetResult = pcall(function()
        return getcustomasset(fileName)
    end)

    if not assetSuccess then
        pcall(function()
            delfile(fileName)
        end)

        return G.LoadGithubModel(url, forceRefresh, retryCount + 1)
    end

    assetId = assetResult

    local model
    local loadSuccess, loadResult = pcall(function()
        local objects = game:GetObjects(assetId)

        if objects and #objects > 0 then
            return objects[1]:Clone()
        end

        return nil
    end)

    if not loadSuccess or not loadResult then
        pcall(function()
            delfile(fileName)
        end)

        return G.LoadGithubModel(url, forceRefresh, retryCount + 1)
    end

    model = loadResult
    return model
end

-- DEER GOD ACHIEVEMENT
local DearGodAchievement = {
    Title = "Last Chance To Look Away",
    Desc = "Why are you running?",
    Reason = "Survive the rare Entity called Dear God",
    Image = "rbxassetid://134985910235612",
}

local function GiveDearGodAchievement()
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
        frame.Frame.Details.Title.Text = DearGodAchievement.Title
        frame.Frame.Details.Desc.Text = DearGodAchievement.Desc
        frame.Frame.Details.Reason.Text = DearGodAchievement.Reason
        frame.Frame.ImageLabel.Image = DearGodAchievement.Image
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

local DeerGodJumpscareConfig = {
    Image1 = "rbxassetid://11394027278",
    Image2 = "rbxassetid://11395249153",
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

local function runSpawnerJumpscare(config)
    local tweenService = game:GetService("TweenService")
    local coreGui = game:GetService("CoreGui")

    local image1 = loadJumpImage(config.Image1, "deergod_jump1")
    local image2 = loadJumpImage(config.Image2, "deergod_jump2")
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

local deerGodThread = nil
local currentEntity = nil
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

local function DeerGod()
    if deerGodThread then
        pcall(function()
            if activeMovementConn then
                activeMovementConn:Disconnect()
                activeMovementConn = nil
            end
            if currentEntity then
                currentEntity:Destroy()
                currentEntity = nil
            end
        end)

        deerGodThread = nil
    end

    local repStorage = game:GetService("ReplicatedStorage")
    local workspace = game:GetService("Workspace")

    if not repStorage:FindFirstChild("ClientModules") then
        return
    end

    if not repStorage.ClientModules:FindFirstChild("Module_Events") then
        return
    end

    if not workspace:FindFirstChild("CurrentRooms") then
        return
    end

    local required = require(repStorage.ClientModules.Module_Events)
    local currentRooms = workspace.CurrentRooms
    local gameData = repStorage:FindFirstChild("GameData")

    if not gameData then
        return
    end

    local latestRoomInt = gameData:FindFirstChild("LatestRoom")

    if not latestRoomInt then
        return
    end

    local latestRoomValue = latestRoomInt.Value
    local latestRoomModel = currentRooms:FindFirstChild(tostring(latestRoomValue))

    if required.init then
        pcall(function()
            required.init()
        end)
    end

    if latestRoomModel and required.flickerLights then
        pcall(function()
            required.flickerLights(latestRoomModel, 52)
        end)
    end

    local cameraShakerModule = repStorage:FindFirstChild("CameraShaker")

    if not cameraShakerModule then
        return
    end

    local cameraShaker = require(cameraShakerModule)
    local camera = workspace.CurrentCamera

    if not camera then
        return
    end

    local camShake = cameraShaker.new(
        Enum.RenderPriority.Camera.Value,
        function(cf)
            if camera then
                camera.CFrame = camera.CFrame * cf
            end
        end
    )

    camShake:Start()

    local entity = nil
    local killed = false
    local moveSpeed = 15
    local heightOffset = 0
    local heightVector = Vector3.new(0, 3.5 + heightOffset, 0)

    local rawUrl =
        "https://raw.githubusercontent.com/Francisco1692qzd/RevivedOldHardcore/main/oldDeerGod.rbxm"

    if G.LoadGithubModel then
        local success, result = pcall(function()
            return G.LoadGithubModel(rawUrl, false)
        end)

        if success and result then
            entity = result
            if entity:IsA("Model") then
                entity.PrimaryPart = entity.PrimaryPart or entity:FindFirstChildWhichIsA("BasePart")
                if entity.PrimaryPart then
                    entity.PrimaryPart.Anchored = true
                end
            end
            entity:SetAttribute("NoAI", false)
        else
            return
        end
    end

    if not entity then
        return
    end

    local entityPart = (entity:IsA("Model") and entity.PrimaryPart) or entity:FindFirstChildWhichIsA("BasePart")

    if not entityPart then
        entity:Destroy()
        currentEntity = nil
        return
    end

    entityPart.Anchored = true

    -- Collect nodes like in Spawner.runEntity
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
        currentEntity = nil
        return
    end

    -- Spawn position like in Spawner.runEntity
    local startNodeOffset = 50
    setEntityCFrame(entity, entityPart, entityNodes[1].CFrame * CFrame.new(0, 0, startNodeOffset) + heightVector)
    entity.Parent = workspace
    currentEntity = entity

    local Chase = GetGitSound(
        "https://github.com/DripCapybara/Doors-Modes/blob/main/HardcoreMode/Followed.....mp3?raw=true",
        "followed_new"
    )
    if Chase then
        Chase.Name = "DeerGodChaseSound"
        Chase.Parent = workspace
        Chase.Volume = 0
        Chase:Play()
        game:GetService("TweenService"):Create(
            Chase,
            TweenInfo.new(5),
            {Volume = 0.7}
        ):Play()
    end

    local function canSeeTarget(target, size)
        if killed then
            return false
        end

        local humanoidRootPart = target:FindFirstChild("HumanoidRootPart")

        if not humanoidRootPart or not entityPart or not entityPart.Parent then
            return false
        end

        local offset = humanoidRootPart.Position - entityPart.Position

        if offset.Magnitude == 0 or offset.Magnitude > size then
            return false
        end

        local ray = Ray.new(entityPart.Position, offset)
        local hit = workspace:FindPartOnRay(ray, entity)

        return hit ~= nil and hit:IsDescendantOf(target)
    end

    local function ForceDeerGodDeathHint(char)
        local deathLines = {
            "You died to whom you call The Deer God",
            "Closets Wont work! So try running",
            "Its form is incomprehensible to a human upclose...",
            "..-so avoid Eye Contact"
        }

        pcall(function()
            local gameStats = repStorage:FindFirstChild("GameStats")
            if gameStats then
                local playerStats = gameStats:FindFirstChild("Player_" .. char.Name)
                if playerStats and playerStats:FindFirstChild("Total") then
                    local deathCause = playerStats.Total:FindFirstChild("DeathCause")
                    if deathCause then
                        deathCause.Value = "Deer God"
                    end
                end
            end
        end)

        pcall(function()
            local bricks = repStorage:FindFirstChild("Bricks")
            if bricks then
                local deathHint = bricks:FindFirstChild("DeathHint")
                if deathHint and deathHint.OnClientEvent then
                    firesignal(deathHint.OnClientEvent, deathLines)
                end
            end
        end)
    end

    task.wait(1)

    -- Death detection
    local deathThread = task.spawn(function()
        while entity ~= nil
            and entityPart ~= nil
            and entityPart.Parent ~= nil do

            task.wait(0.1)

            local player = game.Players.LocalPlayer

            if not player then
                continue
            end

            local character = player.Character

            if character
                and character:FindFirstChild("HumanoidRootPart")
                and character:FindFirstChild("Humanoid") then

                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local isHiding = character:GetAttribute("Hiding")

                if humanoid
                    and humanoid.Health > 0
                    and not isHiding
                    and canSeeTarget(character, 50) then

                    killed = true

                    pcall(function()
                        local gameStats = repStorage:FindFirstChild("GameStats")
                        if gameStats then
                            local playerStats = gameStats:FindFirstChild("Player_" .. character.Name)
                            if playerStats and playerStats:FindFirstChild("Total") then
                                local deathCause = playerStats.Total:FindFirstChild("DeathCause")
                                if deathCause then
                                    deathCause.Value = "Deer God"
                                end
                            end
                        end
                    end)

                    pcall(function()
                        runSpawnerJumpscare(DeerGodJumpscareConfig)
                    end)

                    ForceDeerGodDeathHint(character)

                    if humanoid.Parent and humanoid.Health > 0 then
                        humanoid:TakeDamage(100)
                        if humanoid.Health > 0 then
                            humanoid.Health = 0
                        end
                    end

                    task.delay(0.05, function()
                        ForceDeerGodDeathHint(character)
                    end)
                    task.delay(0.25, function()
                        ForceDeerGodDeathHint(character)
                    end)

                    break
                end
            end
        end
    end)

    -- Camera shake
    local shakeThread = task.spawn(function()
        while entity ~= nil
            and entityPart ~= nil
            and entityPart.Parent ~= nil do

            task.wait(1.8)

            if camShake then
                pcall(function()
                    camShake:Shake(cameraShaker.Presets.Earthquake)
                end)
            end
        end
    end)

    -- Movement along collected nodes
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

    -- Cleanup
    if entity then
        game:GetService("Debris"):AddItem(entity, 0.01)
    end
    currentEntity = nil
    task.wait(0.02)

    GiveDearGodAchievement()

    if Chase then
        game:GetService("TweenService"):Create(
            Chase,
            TweenInfo.new(10),
            {Volume = 0, Pitch = 0}
        ):Play()
        game:GetService("Debris"):AddItem(Chase, 10.5)
    end
end

if deerGodThread then
    pcall(function()
        if activeMovementConn then
            activeMovementConn:Disconnect()
            activeMovementConn = nil
        end
        if currentEntity then
            currentEntity:Destroy()
        end
    end)
end

deerGodThread = task.spawn(DeerGod)
