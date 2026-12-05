local G = getgenv()

G.LoadGithubModel = function(url, retryCount)
    retryCount = retryCount or 0

    if retryCount >= 3 then
        return nil
    end

    if not (writefile and getcustomasset and request and isfile and delfile) then
        return nil
    end

    local function getHash(str)
        local hash = 0
        for i = 1, #str do
            hash = (hash * 31 + string.byte(str, i)) % 2^32
        end
        return tostring(hash)
    end

    local fileName = "cease_old_" .. getHash(url) .. ".rbxm"

    if retryCount > 0 and isfile(fileName) then
        pcall(function() delfile(fileName) end)
        task.wait(1)
    end

    if not isfile(fileName) then
        local response = request({Url = url, Method = "GET"})
        if response.StatusCode ~= 200 then
            return G.LoadGithubModel(url, retryCount + 1)
        end
        writefile(fileName, response.Body)
    end

    local assetId = getcustomasset(fileName)
    local success, result = pcall(function()
        local objects = game:GetObjects(assetId)
        if objects and #objects > 0 then
            return objects[1]
        end
        return nil
    end)

    if success and result then
        local cloneSuccess, cloned = pcall(function()
            return result:Clone()
        end)
        if cloneSuccess and cloned then
            return cloned
        end
    end

    pcall(function()
        if delfile then delfile(fileName) end
    end)

    return G.LoadGithubModel(url, retryCount + 1)
end

local activeCeaseMoveConn = nil

local function setCeaseCFrame(entity, ambushPart, cf)
    if typeof(entity) == "Instance" and entity:IsA("Model") then
        if entity.PrimaryPart then
            entity:PivotTo(cf)
            return
        end
    end
    if ambushPart and ambushPart.Parent then
        ambushPart.CFrame = cf
    end
end

local function dragCeaseToPos(entity, ambushPart, pos, speed)
    if activeCeaseMoveConn then
        activeCeaseMoveConn:Disconnect()
        activeCeaseMoveConn = nil
    end

    local runService = game:GetService("RunService")
    local targetPos = Vector3.new(pos.X, pos.Y, pos.Z)

    activeCeaseMoveConn = runService.Stepped:Connect(function(_, step)
        if not entity or not entity.Parent or not ambushPart or not ambushPart.Parent or not ambushPart.Anchored then
            if activeCeaseMoveConn then
                activeCeaseMoveConn:Disconnect()
                activeCeaseMoveConn = nil
            end
            return
        end

        if entity:GetAttribute("NoAI") then
            return
        end

        local currentPos = ambushPart.Position
        local diff = targetPos - currentPos

        if diff.Magnitude > 0.1 then
            local stepDist = math.min(step * speed, diff.Magnitude)
            setCeaseCFrame(entity, ambushPart, CFrame.new(currentPos + diff.Unit * stepDist))
        else
            if activeCeaseMoveConn then
                activeCeaseMoveConn:Disconnect()
                activeCeaseMoveConn = nil
            end
        end
    end)

    repeat
        task.wait()
    until not activeCeaseMoveConn or not activeCeaseMoveConn.Connected
end

local function Cease()
    if (workspace:FindFirstChild("Ambience_Seek") and workspace.Ambience_Seek.Playing) then
        return
    end

    local killed = false
    local Plr = game.Players.LocalPlayer
    local ReSt = game.ReplicatedStorage
    local val = 80
    local cameraShaker = require(game.ReplicatedStorage.CameraShaker)
    local camera = workspace.CurrentCamera

    local camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
        camera.CFrame = camera.CFrame * cf
    end)

    camShake:Start()

    local function MakeNormal(Light)
        spawn(function()
            local lightcolor = Light.Color
            task.wait(5)
            game.TweenService:Create(Light, TweenInfo.new(0.5), {Color = lightcolor}):Play()
        end)
    end

    local moveSpeed = 40
    local ambushheight = Vector3.new(0, 3, 0)
    local redtweeninfo = TweenInfo.new(0.5)
    local redinfo = {Color = Color3.new(0.454902, 0.529412, 1)}

    camShake:Shake(cameraShaker.Presets.Earthquake)

    for _, v in pairs(workspace.CurrentRooms:GetDescendants()) do
        if v:IsA("Light") then
            pcall(MakeNormal, v)
            game.TweenService:Create(v, redtweeninfo, redinfo):Play()
            if v.Parent.Name == "LightFixture" then
                pcall(MakeNormal, v.Parent:FindFirstChild("Neon"))
                pcall(function()
                    game.TweenService:Create(v.Parent:FindFirstChild("Neon"), redtweeninfo, redinfo):Play()
                end)
            end
        end
    end

    local rawUrl = "https://raw.githubusercontent.com/Francisco1692qzd/RevivedOldHardcore/main/oldCease.rbxm"
    local entity = nil

    if G.LoadGithubModel then
        entity = G.LoadGithubModel(rawUrl)
    end

    if not entity then return end

    if entity:IsA("Model") then
        entity.PrimaryPart = entity.PrimaryPart or entity:FindFirstChildWhichIsA("BasePart")
        if entity.PrimaryPart then
            entity.PrimaryPart.Anchored = true
        end
    end
    entity:SetAttribute("NoAI", false)

    local ambush = (entity:IsA("Model") and entity.PrimaryPart) or entity:FindFirstChildWhichIsA("BasePart")
    if not ambush then
        entity:Destroy()
        return
    end

    ambush.Anchored = true

    local gruh = workspace.CurrentRooms
    local maxRoom = ReSt.GameData.LatestRoom.Value
    local entityNodes = {}
    for i = 1, maxRoom do
        local room = gruh:FindFirstChild(tostring(i))
        if room then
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
    end

    if #entityNodes == 0 then
        entity:Destroy()
        return
    end

    local startNodeOffset = 50
    setCeaseCFrame(entity, ambush, entityNodes[1].CFrame * CFrame.new(0, 0, startNodeOffset) + ambushheight)
    entity.Parent = workspace

    if ambush:FindFirstChild("Rush") then
        ambush.Rush.Volume = 10
        ambush.Rush.RollOffMinDistance = 2
        ambush.Rush.RollOffMaxDistance = 150
    end

    if ambush:FindFirstChild("Silence") then
        ambush.Silence:Play()
    end

    local function canSeeTarget(target, size)
        if killed == true then
            return false
        end
        local origin = ambush.Position
        local direction = (target.HumanoidRootPart.Position - ambush.Position).unit * size
        local ray = Ray.new(origin, direction)

        local hit, pos = workspace:FindPartOnRay(ray, ambush)

        if hit then
            if hit:IsDescendantOf(target) then
                killed = true
                return true
            end
        else
            return false
        end
    end

    local function ForceCeaseDeathHint(playerObj)
        local hints = {
            "Hmm..",
            "I dont know who you died to...",
            "Dont Move..?"
        }

        pcall(function()
            ReSt.GameStats["Player_" .. playerObj.Name].Total.DeathCause.Value = "Cease"
        end)

        pcall(function()
            firesignal(ReSt.Bricks.DeathHint.OnClientEvent, hints)
        end)
    end

    spawn(function()
        task.wait(3)
        while entity ~= nil and entity.Parent ~= nil and ambush ~= nil do
            task.wait(0.2)
            local character = Plr.Character
            if character and character:FindFirstChildWhichIsA("Humanoid") then
                local hum = character:FindFirstChildWhichIsA("Humanoid")
                if hum.MoveDirection ~= Vector3.new(0, 0, 0) then
                    if character:GetAttribute("Hiding") or canSeeTarget(character, 50) then
                        if ambush:FindFirstChild("Rush") then
                            ambush.Rush:Stop()
                        end

                        pcall(function()
                            ReSt.GameStats["Player_" .. Plr.Name].Total.DeathCause.Value = "Cease"
                        end)

                        ForceCeaseDeathHint(Plr)

                        if hum.Health > 0 then
                            hum:TakeDamage(100)
                            if hum.Health > 0 then
                                hum.Health = 0
                            end
                        end

                        task.delay(0.05, function()
                            ForceCeaseDeathHint(Plr)
                        end)
                        task.delay(0.25, function()
                            ForceCeaseDeathHint(Plr)
                        end)

                        break
                    end
                end
            end

            if character and character:FindFirstChild("HumanoidRootPart") then
                if (ambush.Position - character.HumanoidRootPart.Position).magnitude < val then
                    camShake:ShakeOnce(6, 66, 0, 2, 1, 6)
                end
            end
        end
    end)

    if ambush:FindFirstChild("Rush") then
        ambush.Rush:Play()
        ambush.Rush.Pitch = 0.1
        game.TweenService:Create(ambush.Rush, TweenInfo.new(6), {Volume = 0.8}):Play()
    end

    for nodeIdx = 1, #entityNodes do
        if not ambush or not ambush.Parent then
            break
        end

        local waypoint = entityNodes[nodeIdx]
        if waypoint and waypoint.Parent then
            dragCeaseToPos(entity, ambush, waypoint.Position + ambushheight, moveSpeed)

            local room = waypoint:FindFirstAncestorWhichIsA("Model")
            if room and room.Name == tostring(ReSt.GameData.LatestRoom.Value) then
                pcall(function()
                    room:WaitForChild("Door").ClientOpen:FireServer()
                end)
            end
        end
    end

    if activeCeaseMoveConn then
        activeCeaseMoveConn:Disconnect()
        activeCeaseMoveConn = nil
    end

    pcall(function()
        workspace.CurrentRooms[tostring(ReSt.GameData.LatestRoom.Value)]:WaitForChild("Door").ClientOpen:FireServer()
    end)

    ambush.Anchored = false
    ambush.CanCollide = false
    task.wait(2)
    entity:Destroy()
end

spawn(Cease)
