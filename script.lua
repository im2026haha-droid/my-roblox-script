local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "처음 만든 스크립트",
   Icon = 0, -- Icon in Topbar. Can use Lucide Icons (string) or Roblox Image (number). 0 to use no icon (default).
   LoadingTitle = "로딩중.....",
   LoadingSubtitle = "by 너무심심해",
   ShowText = "Rayfield", -- for mobile users to unhide Rayfield, change if you'd like
   Theme = "Default", -- Check https://docs.sirius.menu/rayfield/configuration/themes

   ToggleUIKeybind = "K", -- The keybind to toggle the UI visibility (string like "K" or Enum.KeyCode)

   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false, -- Prevents Rayfield from emitting warnings when the script has a version mismatch with the interface.

   -- ScriptID = "sid_xxxxxxxxxxxx", -- Your Script ID from developer.sirius.menu — enables analytics, managed keys, and script hosting

   ConfigurationSaving = {
      Enabled = true,
      FolderName = nil, -- Create a custom folder for your hub/game
      FileName = "Big Hub"
   },

   Discord = {
      Enabled = false, -- Prompt the user to join your Discord server if their executor supports it
      Invite = "https://discord.gg/vUmJnF27Gh", -- The Discord invite code, do not include Discord.gg/. E.g. Discord.gg/ABCD would be ABCD
      RememberJoins = true -- Set this to false to make them join the Discord every time they load it up
   },

   KeySystem = true, -- Set this to true to use our key system
   KeySettings = {
      Title = "스크립트 키",
      Subtitle = "디스코드로 오세요!",
      Note = "join my discord", -- Use this to tell the user how to get a key
      FileName = "Key", -- It is recommended to use something unique, as other scripts using Rayfield may overwrite your key file
      SaveKey = true, -- The user's key will be saved, but if you change the key, they will be unable to use your script
      GrabKeyFromSite = true, -- If this is true, set Key below to the RAW site you would like Rayfield to get the key from
      Key = {"https://pastebin.com/raw/SZCtt2MP"} -- List of keys that the system will accept, can be RAW file links (pastebin, github, etc.) or simple strings ("hello", "key22")
   }
})

local Tab = Window:CreateTab("메인", nil) -- Title, Image
local MainSection = Tab:CreateSection("메인")

Rayfield:Notify({
   Title = "스크립트가 실행중입니다.",
   Content = "너무심심해 구독!",
   Duration = 6.5,
   Image = 4483362458,
})

local Button = Tab:CreateButton({
   Name = "어드민 스크립트",
   Callback = function()
   loadstring(game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source'))()
   end,
})

local Toggle = Tab:CreateToggle({
    Name = "ESP",
    CurrentValue = false,
    Flag = "ESP_Toggle_Flag",
    Callback = function(Value)
        _G.ESP_Enabled = Value

        -- [안전 조치] 기존에 돌고 있던 모든 잔재 완벽히 정리하는 함수
        local function CleanUpESP()
            if _G.ESP_Connections then
                for _, conn in pairs(_G.ESP_Connections) do
                    if conn and conn.Connected then 
                        conn:Disconnect() 
                    end
                end
            end
            _G.ESP_Connections = {}

            if _G.ESP_Cache then
                for _, cache in pairs(_G.ESP_Cache) do
                    pcall(function() if cache.Box then cache.Box:Remove() end end)
                    pcall(function() if cache.Name then cache.Name:Remove() end end)
                    pcall(function() if cache.HealthBar then cache.HealthBar:Remove() end end)
                    pcall(function() if cache.HealthBarBg then cache.HealthBarBg:Remove() end end)
                end
            end
            _G.ESP_Cache = {}
        end

        -- 상태 변화에 따른 작동
        if _G.ESP_Enabled then
            -- 켜기 전에 무조건 깔끔하게 청소 후 시작 (재연결 오류 원천 차단)
            CleanUpESP()

            local Players = game:GetService("Players")
            local RunService = game:GetService("RunService")
            local LocalPlayer = Players.LocalPlayer
            local Camera = workspace.CurrentCamera

            local function CreateESP(player)
                if player == LocalPlayer then return end

                -- 드로잉 오브젝트 안전하게 초기화
                local box = Drawing.new("Square")
                box.Visible = false
                box.Color = Color3.fromRGB(255, 0, 0)
                box.Thickness = 2
                box.Filled = false

                local nameTag = Drawing.new("Text")
                nameTag.Visible = false
                nameTag.Color = Color3.fromRGB(255, 255, 0)
                nameTag.Size = 18
                nameTag.Center = true
                nameTag.Outline = true
                nameTag.OutlineColor = Color3.fromRGB(0, 0, 0)
                nameTag.Font = 3

                local healthBg = Drawing.new("Square")
                healthBg.Visible = false
                healthBg.Color = Color3.fromRGB(0, 0, 0)
                healthBg.Filled = true
                healthBg.Thickness = 1

                local healthBar = Drawing.new("Square")
                healthBar.Visible = false
                healthBar.Color = Color3.fromRGB(0, 255, 0)
                healthBar.Filled = true
                healthBar.Thickness = 1

                -- 캐시에 저장
                local cacheIndex = #_G.ESP_Cache + 1
                _G.ESP_Cache[cacheIndex] = {Box = box, Name = nameTag, HealthBar = healthBar, HealthBarBg = healthBg}

                local connection
                connection = RunService.RenderStepped:Connect(function()
                    -- 메인 토글이 꺼졌거나 게임/플레이어 상태가 올바르지 않으면 즉시 숨김 처리
                    if not _G.ESP_Enabled or not player or not player:IsDescendantOf(Players) or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") or not player.Character:FindFirstChild("Humanoid") or player.Character.Humanoid.Health <= 0 then
                        
                        -- 에러 방지를 위해 안전하게 숨기기 시도
                        pcall(function()
                            box.Visible = false
                            nameTag.Visible = false
                            healthBar.Visible = false
                            healthBg.Visible = false
                        end)
                        
                        -- 플레이어가 게임을 완전히 나갔을 때만 이 루프 내에서 자체 제거
                        if player and not player:IsDescendantOf(Players) then
                            pcall(function() box:Remove() end)
                            pcall(function() nameTag:Remove() end)
                            pcall(function() healthBar:Remove() end)
                            pcall(function() healthBg:Remove() end)
                            if connection then connection:Disconnect() end
                        end
                        return
                    end

                    -- 화면 좌표 계산 및 갱신
                    local char = player.Character
                    local hrp = char.HumanoidRootPart
                    local humanoid = char.Humanoid
                    local hrpPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

                    if onScreen then
                        local sizeX = 2500 / hrpPos.Z
                        local sizeY = 3500 / hrpPos.Z
                        local posX = hrpPos.X - sizeX / 2
                        local posY = hrpPos.Y - sizeY / 2

                        box.Size = Vector2.new(sizeX, sizeY)
                        box.Position = Vector2.new(posX, posY)
                        box.Visible = true

                        nameTag.Text = player.Name
                        nameTag.Position = Vector2.new(hrpPos.X, posY - 22)
                        nameTag.Visible = true

                        local healthPercentage = humanoid.Health / humanoid.MaxHealth
                        local barHeight = sizeY * healthPercentage

                        healthBg.Size = Vector2.new(4, sizeY)
                        healthBg.Position = Vector2.new(posX - 6, posY)
                        healthBg.Visible = true

                        healthBar.Size = Vector2.new(2, barHeight)
                        healthBar.Position = Vector2.new(posX - 5, posY + (sizeY - barHeight))
                        healthBar.Color = Color3.fromRGB(255 - (255 * healthPercentage), 255 * healthPercentage, 0)
                        healthBar.Visible = true
                    else
                        box.Visible = false
                        nameTag.Visible = false
                        healthBar.Visible = false
                        healthBg.Visible = false
                    end
                end)

                table.insert(_G.ESP_Connections, connection)
            end

            -- 기존 유저들에게 ESP 부여
            for _, player in ipairs(Players:GetPlayers()) do 
                CreateESP(player) 
            end
            
            -- 새로 들어오는 유저 자동 처리 감지기 등록
            table.insert(_G.ESP_Connections, Players.PlayerAdded:Connect(CreateESP))

        else
            -- [ESP 끄기] 토글이 OFF 되면 즉시 청소 실행
            CleanUpESP()
        end
    end,
})

-- [전역 변수 설정]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Smoothness = 0.15

-- 기존에 돌던 에임핵 루프 및 FOV 원 제거 함수
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [전역 변수 설정]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Speed = 15 -- 직관적인 속도 값으로 변경 (1 ~ 100 사이, 높을수록 빠름)

-- 기존에 돌던 에임핵 루프 및 FOV 원 제거 함수
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [전역 변수 설정]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15 -- 값이 낮을수록 빠르고, 높을수록 느려짐 (기본값 15)

-- 기존에 돌던 에임핵 루프 및 FOV 원 제거 함수
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [전역 변수 설정]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15 -- 낮을수록 빠름 (기본값: 15)

-- 기존 잔재 청소 함수
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [전역 변수 설정]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15 -- 낮을수록 빠름 (기본값: 15)

-- 기존 잔재 청소 함수
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [전역 변수 설정]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15 -- 값이 낮을수록 빠르고, 높을수록 느려짐 (기본값 15)

-- 기존에 돌던 에임핵 루프 및 FOV 원 제거 함수
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [전역 변수 설정]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15 -- 낮을수록 빠름 (기본값: 15)

-- 기존 잔재 청소 함수
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- ================= [ 1. 에임핵 메인 토글 ] =================
local AimbotToggle = Tab:CreateToggle({
    Name = "에임핵",
    CurrentValue = false,
    Flag = "Aimbot_Main_Toggle",
    Callback = function(Value)
        _G.Aimbot_Enabled = Value

        if _G.Aimbot_Enabled then
            CleanUpAimbot()

            local Players = game:GetService("Players")
            local RunService = game:GetService("RunService")
            local UserInputService = game:GetService("UserInputService")
            local LocalPlayer = Players.LocalPlayer
            local Camera = workspace.CurrentCamera

            -- FOV 원 생성
            local fovCircle = Drawing.new("Circle")
            fovCircle.Visible = true
            fovCircle.Color = Color3.fromRGB(0, 255, 255)
            fovCircle.Thickness = 1.5
            fovCircle.NumSides = 64
            fovCircle.Radius = _G.Aimbot_FOV
            fovCircle.Filled = false
            _G.Fov_Circle = fovCircle

            -- 벽 관통 감지
            local function IsVisible(targetPart)
                if not LocalPlayer.Character then return false end
                local raycastParams = RaycastParams.new()
                raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
                raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                raycastParams.IgnoreWater = true

                local origin = Camera.CFrame.Position
                local direction = targetPart.Position - origin
                local raycastResult = workspace:Raycast(origin, direction, raycastParams)
                return raycastResult == nil
            end

            -- 타겟 탐색
            local function GetClosestPlayerInFOV()
                local closestPlayer = nil
                local shortestDistance = _G.Aimbot_FOV
                local mousePos = UserInputService:GetMouseLocation()

                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                        local head = player.Character.Head
                        local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                        
                        if onScreen and IsVisible(head) then
                            local distance = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
                            if distance < shortestDistance then
                                shortestDistance = distance
                                closestPlayer = player
                            end
                        end
                    end
                end
                return closestPlayer
            end

            -- 연산 프레임 루프
            local renderConn
            renderConn = RunService.RenderStepped:Connect(function()
                if not _G.Aimbot_Enabled then
                    if fovCircle then pcall(function() fovCircle:Remove() end) end
                    if renderConn then renderConn:Disconnect() end
                    return
                end

                local mousePos = UserInputService:GetMouseLocation()
                if _G.Fov_Circle then
                    _G.Fov_Circle.Position = mousePos
                    _G.Fov_Circle.Radius = _G.Aimbot_FOV
                end

                -- 자동 조준 처리
                local targetPlayer = GetClosestPlayerInFOV()
                if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("Head") then
                    local targetHeadPos = targetPlayer.Character.Head.Position
                    local currentLookVector = Camera.CFrame.LookVector
                    local targetDirection = (targetHeadPos - Camera.CFrame.Position).Unit
                    
                    -- [공식 역산] 낮을수록 빨라지고 높을수록 느려지는 부드러운 Lerp 계산
                    local rawValue = 1 / (_G.Aimbot_Slowness)
                    local calculatedSmoothness = math.clamp(rawValue, 0.005, 1.0)
                    
                    local newLookVector = currentLookVector:Lerp(targetDirection, calculatedSmoothness)
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + newLookVector)
                end
            end)

            table.insert(_G.Aimbot_Connections, renderConn)
        else
            CleanUpAimbot()
        end
    end,
})

-- ================= [ 2. 원 크기 조절 슬라이더 ] =================
local FOVSlider = Tab:CreateSlider({
    Name = "에임 원 크기 (FOV)",
    Range = {10, 100000},            -- 라이브러리 전용 신형 Range 양식 적용
    Increment = 10,               -- 10 단위로 조절
    Suffix = "Size",
    CurrentValue = 150,
    Flag = "Aimbot_FOV_Slider_Flag",
    Callback = function(Value)
        _G.Aimbot_FOV = Value
        if _G.Fov_Circle then
            pcall(function() _G.Fov_Circle.Radius = Value end)
        end
    end,
})

-- ================= [ 3. 에임 속도 조절 슬라이더 (낮을수록 빠르게) ] =================
local SpeedSlider = Tab:CreateSlider({
    Name = "에임 설정 값 (낮을수록 반응 속도가 빨라짐)",
    Range = {1, 100},             -- 라이브러리 전용 신형 Range 양식 적용
    Increment = 1,                -- 1 단위로 조절
    Suffix = "Value",
    CurrentValue = 15,
    Flag = "Aimbot_Speed_Slider_Flag",
    Callback = function(Value)
        _G.Aimbot_Slowness = Value
    end,
})

-- [전역 변수 및 안전 초기화]
_G.KM_ESP_Enabled = false

local function CleanUpKM_ESP()
    if _G.KM_ESP_Connections then
        for _, conn in pairs(_G.KM_ESP_Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
    end
    _G.KM_ESP_Connections = {}

    if _G.KM_ESP_Cache then
        for _, cache in pairs(_G.KM_ESP_Cache) do
            pcall(function() if cache.Box then cache.Box:Remove() end end)
            pcall(function() if cache.Name then cache.Name:Remove() end end)
        end
    end
    _G.KM_ESP_Cache = {}
end

local Tab = Window:CreateTab("한국머더", nil) -- Title, Image
local MainSection = Tab:CreateSection("한국머더")

Rayfield:Notify({
   Title = "스크립트가 실행중입니다.",
   Content = "너무심심해 구독!",
   Duration = 6.5,
   Image = 4483362458,
})

-- ================= [ 한국머더 ESP 토글 (Tab 생성 코드 제외) ] =================
local Toggle = Tab:CreateToggle({
    Name = "한국머더 역할 ESP",
    CurrentValue = false, -- 기본값: 꺼짐
    Flag = "Korean_Murder_ESP_System_Flag",
    Callback = function(Value)
        -- [ 전역 변수 및 테이블 안전 초기화 ]
        _G.KM_ESP_Cache = _G.KM_ESP_Cache or {}
        _G.KM_ESP_Connections = _G.KM_ESP_Connections or {}

        -- [ ESP 잔재 정리 로컬 함수 ]
        local function CleanUpKM_ESP()
            if _G.KM_ESP_Connections then
                for _, connection in ipairs(_G.KM_ESP_Connections) do
                    if connection and connection.Disconnect then
                        pcall(function() connection:Disconnect() end)
                    end
                end
                _G.KM_ESP_Connections = {}
            end
            if _G.KM_ESP_Cache then
                for _, esp in ipairs(_G.KM_ESP_Cache) do
                    pcall(function()
                        if esp.Box then esp.Box:Remove() end
                        if esp.Name then esp.Name:Remove() end
                    end)
                end
                _G.KM_ESP_Cache = {}
            end
        end

        -- 토글 스위치 상태에 따라 true(켬) / false(끔) 반영
        _G.KM_ESP_Enabled = Value

        if _G.KM_ESP_Enabled then
            -- [ ESP 켜기 ]
            CleanUpKM_ESP() 
            
            local Players = game:GetService("Players")
            local RunService = game:GetService("RunService")
            local LocalPlayer = Players.LocalPlayer
            local Camera = workspace.CurrentCamera

            -- 역할 및 색상 판별 함수
            local function GetPlayerRoleAndColor(player)
                local char = player.Character
                local roleName = "시민"
                local roleColor = Color3.fromRGB(0, 255, 0)

                if char then
                    local backpack = player:FindFirstChild("Backpack")
                    local hasGun = (backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver") or backpack:FindFirstChild("총"))) or 
                                   (char:FindFirstChild("Gun") or char:FindFirstChild("Revolver") or char:FindFirstChild("총"))
                    local hasKnife = (backpack and (backpack:FindFirstChild("Knife") or backpack:FindFirstChild("칼"))) or 
                                     (char:FindFirstChild("Knife") or char:FindFirstChild("칼"))

                    local roleValue = player:FindFirstChild("Role") or player:FindFirstChild("role") or char:FindFirstChild("Role")
                    local tempRole = ""
                    if roleValue then
                        tempRole = tostring(roleValue.Value):lower()
                    end

                    if tempRole:match("murder") or tempRole:match("머더") or tempRole:match("살인") or hasKnife then
                        roleName = "살인자"
                        roleColor = Color3.fromRGB(255, 0, 0)
                    elseif tempRole:match("sheriff") or tempRole:match("보안관") then
                        roleName = "보안관"
                        roleColor = Color3.fromRGB(0, 100, 255)
                    elseif tempRole:match("hero") or tempRole:match("영웅") or hasGun then
                        roleName = "영웅/보안관"
                        roleColor = Color3.fromRGB(255, 255, 0)
                    end
                end
                return roleName, roleColor
            end

            -- ESP 객체 생성 함수
            local function CreatePlayerESP(player)
                if player == LocalPlayer then return end

                local box = Drawing.new("Square")
                box.Visible = false
                box.Thickness = 2
                box.Filled = false

                local nameTag = Drawing.new("Text")
                nameTag.Visible = false
                nameTag.Size = 16
                nameTag.Center = true
                nameTag.Outline = true
                nameTag.OutlineColor = Color3.fromRGB(0, 0, 0)
                nameTag.Font = 3

                table.insert(_G.KM_ESP_Cache, {Box = box, Name = nameTag})

                local connection
                connection = RunService.RenderStepped:Connect(function()
                    if not _G.KM_ESP_Enabled or not player or not player:IsDescendantOf(Players) or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") or not player.Character:FindFirstChild("Humanoid") or player.Character.Humanoid.Health <= 0 then
                        pcall(function()
                            box.Visible = false
                            nameTag.Visible = false
                        end)
                        if not _G.KM_ESP_Enabled or not player:IsDescendantOf(Players) then
                            pcall(function() box:Remove() end)
                            pcall(function() nameTag:Remove() end)
                            if connection then connection:Disconnect() end
                        end
                        return
                    end

                    local char = player.Character
                    local hrp = char.HumanoidRootPart
                    local hrpPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

                    if onScreen then
                        local roleName, roleColor = GetPlayerRoleAndColor(player)
                        local sizeX = 2500 / hrpPos.Z
                        local sizeY = 3500 / hrpPos.Z
                        local posX = hrpPos.X - sizeX / 2
                        local posY = hrpPos.Y - sizeY / 2

                        box.Size = Vector2.new(sizeX, sizeY)
                        box.Position = Vector2.new(posX, posY)
                        box.Color = roleColor
                        box.Visible = true

                        nameTag.Text = "[" .. roleName .. "] " .. player.Name
                        nameTag.Position = Vector2.new(hrpPos.X, posY - 22)
                        nameTag.Color = roleColor
                        nameTag.Visible = true
                    else
                        box.Visible = false
                        nameTag.Visible = false
                    end
                end)

                table.insert(_G.KM_ESP_Connections, connection)
            end

            for _, player in ipairs(Players:GetPlayers()) do CreatePlayerESP(player) end
            table.insert(_G.KM_ESP_Connections, Players.PlayerAdded:Connect(CreatePlayerESP))
        else
            -- [ ESP 끄기 ]
            CleanUpKM_ESP()
        end
    end,
})

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}

local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Aimbot_Connections = {}
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- ================= [ 1. 에임핵 메인 토글 ] =================
local AimbotToggle = Tab:CreateToggle({
    Name = "에임핵",
    CurrentValue = false,
    Flag = "Aimbot_Main_Toggle",
    Callback = function(Value)
        _G.Aimbot_Enabled = Value

        if _G.Aimbot_Enabled then
            CleanUpAimbot()

            local Players = game:GetService("Players")
            local RunService = game:GetService("RunService")
            local UserInputService = game:GetService("UserInputService")
            local LocalPlayer = Players.LocalPlayer
            local Camera = workspace.CurrentCamera

            -- FOV 원 생성
            local fovCircle = Drawing.new("Circle")
            fovCircle.Visible = true
            fovCircle.Color = Color3.fromRGB(0, 255, 255)
            fovCircle.Thickness = 1.5
            fovCircle.NumSides = 64
            fovCircle.Radius = _G.Aimbot_FOV
            fovCircle.Filled = false
            _G.Fov_Circle = fovCircle

            -- [원본 복구] 가장 안정적인 물리 레이캐스트 벽 감지 시스템
            local function IsVisible(targetPart)
                if not LocalPlayer.Character then return false end
                local raycastParams = RaycastParams.new()
                raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
                raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                raycastParams.IgnoreWater = true

                local origin = Camera.CFrame.Position
                -- 거리 제한을 없애기 위해 10,000 스터드를 연산 곱함
                local direction = (targetPart.Position - origin).Unit * 10000
                local raycastResult = workspace:Raycast(origin, direction, raycastParams)
                return raycastResult == nil
            end

            -- 모형 칼을 제외하고 오직 '진짜 칼'을 가진 살인마만 추출하는 알고리즘
            local function GetClosestPlayerInFOV()
                local closestPlayer = nil
                local shortestDistance = _G.Aimbot_FOV
                local mousePos = UserInputService:GetMouseLocation()

                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                        
                        local char = player.Character
                        local backpack = player:FindFirstChild("Backpack")
                        
                        local isMurderer = false
                        local hasGun = false

                        -- 도구 가짜 무기 차단 및 검증 로컬 함수
                        local function CheckIsRealKnife(tool)
                            if not tool:IsA("Tool") then return false end
                            local nameLower = tool.Name:lower()

                            -- 모형, 가짜, 장식용 키워드는 무조건 차단
                            if nameLower:match("toy") or nameLower:match("model") or nameLower:match("fake") or nameLower:match("모형") or nameLower:match("가짜") or nameLower:match("장식") then
                                return false
                            end

                            if nameLower == "knife" or nameLower == "칼" or nameLower:match("murder") or nameLower:match("머더") then
                                return true
                            end
                            return false
                        end

                        -- 총 소지 유저 체크 함수
                        local function CheckIsGun(tool)
                            if not tool:IsA("Tool") then return false end
                            local nameLower = tool.Name:lower()
                            if nameLower:match("gun") or nameLower:match("revolver") or nameLower:match("총") or nameLower:match("권총") then
                                return true
                            end
                            return false
                        end

                        -- 1. 인벤토리(Backpack) 전수조사
                        if backpack then
                            for _, tool in ipairs(backpack:GetChildren()) do
                                if CheckIsGun(tool) then hasGun = true end
                                if CheckIsRealKnife(tool) then isMurderer = true end
                            end
                        end

                        -- 2. 현재 손에 든 무기(Character) 전수조사
                        if char then
                            for _, tool in ipairs(char:GetChildren()) do
                                if CheckIsGun(tool) then hasGun = true end
                                if CheckIsRealKnife(tool) then isMurderer = true end
                            end
                        end

                        -- 3. 시스템 고유 데이터 교차 검증 (백업 역할)
                        local roleValue = player:FindFirstChild("Role") or player:FindFirstChild("role") or char:FindFirstChild("Role") or player:FindFirstChild("역할")
                        if roleValue and roleValue.Value then
                            local roleStr = tostring(roleValue.Value):lower()
                            if roleStr == "murder" or roleStr == "머더" or roleStr == "살인자" then
                                isMurderer = true
                            elseif roleStr == "sheriff" or roleStr == "보안관" or roleStr == "hero" or roleStr == "영웅" then
                                hasGun = true
                            end
                        end

                        -- 진짜 칼을 쥔 살인마만 조준
                        if isMurderer and not hasGun then
                            local head = char.Head
                            local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                            
                            if onScreen and IsVisible(head) then
                                local distance = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
                                if distance < shortestDistance then
                                    shortestDistance = distance
                                    closestPlayer = player
                                end
                            end
                        end

                    end
                end
                return closestPlayer
            end

            -- 연산 프레임 루프 (가장 잘 구동되던 오리지널 카메라 부드러운 Lerp 방식 적용)
            local renderConn
            renderConn = RunService.RenderStepped:Connect(function()
                if not _G.Aimbot_Enabled then
                    if fovCircle then pcall(function() fovCircle:Remove() end) end
                    if renderConn then renderConn:Disconnect() end
                    return
                end

                local mousePos = UserInputService:GetMouseLocation()
                if _G.Fov_Circle then
                    _G.Fov_Circle.Visible = true
                    _G.Fov_Circle.Position = mousePos
                    _G.Fov_Circle.Radius = _G.Aimbot_FOV
                end

                -- 자동 조준 실행
                local targetPlayer = GetClosestPlayerInFOV()
                if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("Head") then
                    local targetHeadPos = targetPlayer.Character.Head.Position
                    local currentLookVector = Camera.CFrame.LookVector
                    local targetDirection = (targetHeadPos - Camera.CFrame.Position).Unit
                    
                    local rawValue = 1 / (_G.Aimbot_Slowness)
                    local calculatedSmoothness = math.clamp(rawValue, 0.005, 1.0)
                    
                    local newLookVector = currentLookVector:Lerp(targetDirection, calculatedSmoothness)
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + newLookVector)
                end
            end)

            table.insert(_G.Aimbot_Connections, renderConn)
        else
            CleanUpAimbot()
        end
    end,
})

-- ================= [ 2. 원 크기 조절 슬라이더 ] =================
local FOVSlider = Tab:CreateSlider({
    Name = "에임 원 크기 (FOV)",
    Range = {10, 500},            
    Increment = 10,               
    Suffix = "Size",
    CurrentValue = 150,
    Flag = "Aimbot_FOV_Slider_Flag",
    Callback = function(Value)
        _G.Aimbot_FOV = Value
        if _G.Fov_Circle then
            pcall(function() _G.Fov_Circle.Radius = Value end)
        end
    end,
})

-- ================= [ 3. 에임 속도 조절 슬라이더 ] =================
local SpeedSlider = Tab:CreateSlider({
    Name = "에임 설정 값 (낮을수록 반응 속도가 빨라짐)",
    Range = {1, 100},             
    Increment = 1,                
    Suffix = "Value",
    CurrentValue = 15,
    Flag = "Aimbot_Speed_Slider_Flag",
    Callback = function(Value)
        _G.Aimbot_Slowness = Value
    end,
})

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_Aimbot_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Aimbot_Slowness = 15
_G.Rivals_Aimbot_Connections = _G.Rivals_Aimbot_Connections or {}

local function CleanUpRivalsAimbot()
    if _G.Rivals_Aimbot_Connections then
        for _, conn in pairs(_G.Rivals_Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Aimbot_Connections = {}
    if _G.Rivals_Fov_Circle then
        pcall(function() _G.Rivals_Fov_Circle:Remove() end)
        _G.Rivals_Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_Aimbot_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Aimbot_Slowness = 15
_G.Rivals_Aimbot_Connections = _G.Rivals_Aimbot_Connections or {}

local function CleanUpRivalsAimbot()
    if _G.Rivals_Aimbot_Connections then
        for _, conn in pairs(_G.Rivals_Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Aimbot_Connections = {}
    if _G.Rivals_Fov_Circle then
        pcall(function() _G.Rivals_Fov_Circle:Remove() end)
        _G.Rivals_Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_Aimbot_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Aimbot_Slowness = 15 -- 이 수치가 낮을수록 흡착이 빨라지고, 높을수록 매우 부드럽게 따라갑니다.
_G.Rivals_Aimbot_Connections = _G.Rivals_Aimbot_Connections or {}

local function CleanUpRivalsAimbot()
    if _G.Rivals_Aimbot_Connections then
        for _, conn in pairs(_G.Rivals_Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Aimbot_Connections = {}
    if _G.Rivals_Fov_Circle then
        pcall(function() _G.Rivals_Fov_Circle:Remove() end)
        _G.Rivals_Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_Aimbot_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Aimbot_Slowness = 15
_G.Rivals_Aimbot_Connections = _G.Rivals_Aimbot_Connections or {}

local function CleanUpRivalsAimbot()
    if _G.Rivals_Aimbot_Connections then
        for _, conn in pairs(_G.Rivals_Aimbot_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Aimbot_Connections = {}
    if _G.Rivals_Fov_Circle then
        pcall(function() _G.Rivals_Fov_Circle:Remove() end)
        _G.Rivals_Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    if _G.Rivals_Fov_Circle then
        pcall(function() _G.Rivals_Fov_Circle:Remove() end)
        _G.Rivals_Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    if _G.Rivals_Fov_Circle then
        pcall(function() _G.Rivals_Fov_Circle:Remove() end)
        _G.Rivals_Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    if _G.Rivals_Fov_Circle then
        pcall(function() _G.Rivals_Fov_Circle:Remove() end)
        _G.Rivals_Fov_Circle = nil
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI나 원 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local CoreGui = game:GetService("CoreGui")
    if CoreGui:FindFirstChild("Rivals_SilentAim_UI") then
        CoreGui.Rivals_SilentAim_UI:Destroy()
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
        if LocalPlayer.PlayerGui:FindFirstChild("Rivals_SilentAim_UI") then
            LocalPlayer.PlayerGui.Rivals_SilentAim_UI:Destroy()
        end
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI 및 루프 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
        if LocalPlayer.PlayerGui:FindFirstChild("Rivals_SilentAim_UI") then
            LocalPlayer.PlayerGui.Rivals_SilentAim_UI:Destroy()
        end
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI 및 루프 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
        if LocalPlayer.PlayerGui:FindFirstChild("Rivals_SilentAim_UI") then
            LocalPlayer.PlayerGui.Rivals_SilentAim_UI:Destroy()
        end
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI 및 루프 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
        if LocalPlayer.PlayerGui:FindFirstChild("Rivals_SilentAim_UI") then
            LocalPlayer.PlayerGui.Rivals_SilentAim_UI:Destroy()
        end
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI 및 루프 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
        if LocalPlayer.PlayerGui:FindFirstChild("Rivals_SilentAim_UI") then
            LocalPlayer.PlayerGui.Rivals_SilentAim_UI:Destroy()
        end
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI 및 루프 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
        if LocalPlayer.PlayerGui:FindFirstChild("Rivals_SilentAim_UI") then
            LocalPlayer.PlayerGui.Rivals_SilentAim_UI:Destroy()
        end
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI 및 루프 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
        if LocalPlayer.PlayerGui:FindFirstChild("Rivals_SilentAim_UI") then
            LocalPlayer.PlayerGui.Rivals_SilentAim_UI:Destroy()
        end
    end
end

-- [ 전역 설정 및 초기화 변수 안전 확보 ]
_G.Rivals_SilentAim_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Aimbot_Slowness = 5 -- 낮을수록 강력하게 즉시 머리에 고정됩니다.
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존에 생성되었던 가상 UI 및 루프 제거 함수
local function CleanUpRivals()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}
    
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
        if LocalPlayer.PlayerGui:FindFirstChild("Rivals_SilentAim_UI") then
            LocalPlayer.PlayerGui.Rivals_SilentAim_UI:Destroy()
        end
    end
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ================= [ PC 환경 검증 엔진 ] =================
local isMobile = UserInputService.TouchEnabled or UserInputService.AccelerometerEnabled

if isMobile then
    Rayfield:Notify({
        Title = "❌ 실행 차단됨",
        Content = "이 스크립트는 PC 전용입니다. 모바일에서는 실행할 수 없습니다.",
        Duration = 5.0
    })
    return 
end

-- ================= [ PC 전역 설정 및 초기화 변수 안전 확보 ] =================
_G.Rivals_Aimbot_Enabled = false
_G.Rivals_Aimbot_FOV = 150
_G.Rivals_Aimbot_Slowness = 1     -- 반응 속도 극대화 기본값 고정

_G.Rivals_ESP_Enabled = false
_G.Rivals_Connections = _G.Rivals_Connections or {}

-- 기존 백그라운드 루프 및 드로잉 객체 완전 소멸 함수
local function CleanUpAll()
    if _G.Rivals_Connections then
        for _, conn in pairs(_G.Rivals_Connections) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
    end
    _G.Rivals_Connections = {}

    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    
    if LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Rivals_FOV_UI") then
        LocalPlayer.PlayerGui.Rivals_FOV_UI:Destroy()
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character and player.Character:FindFirstChild("Rivals_ESP") then
            player.Character.Rivals_ESP:Destroy()
        end
    end
end

local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- [팀 검증 도구] 우리팀을 완벽히 차단하고 오직 '적팀'만 골라내는 함수 (개인전/팀전 완벽 대응)
local function IsEnemy(player)
    if player == LocalPlayer then return false end
    if not LocalPlayer.Team or not player.Team then return true end
    if LocalPlayer.Team ~= player.Team and LocalPlayer.TeamColor ~= player.TeamColor then
        return true
    end
    return false
end

local Tab = Window:CreateTab("라이벌", nil) -- Title, Image
local MainSection = Tab:CreateSection("라이벌")

-- ================= [ 1. 에임핵 기능 구현부 ] =================
local AimbotToggle = Tab:CreateToggle({
    Name = "에임핵 (우클릭 유지 시 작동)",
    CurrentValue = false,
    Flag = "Rivals_Aimbot_Toggle_Flag",
    Callback = function(Value)
        _G.Rivals_Aimbot_Enabled = Value
        if not Value then CleanUpAll() return end

        local ScreenGui = Instance.new("ScreenGui")
        ScreenGui.Name = "Rivals_FOV_UI"
        ScreenGui.ResetOnSpawn = false
        ScreenGui.IgnoreGuiInset = true
        ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

        local CircleFrame = Instance.new("Frame")
        CircleFrame.Name = "FOVCircle"
        CircleFrame.BackgroundTransparency = 1
        CircleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        CircleFrame.Position = UDim2.new(0.5, 0, 0.5, 0) 
        CircleFrame.Size = UDim2.new(0, _G.Rivals_Aimbot_FOV * 2, 0, _G.Rivals_Aimbot_FOV * 2)
        CircleFrame.Visible = true
        CircleFrame.Parent = ScreenGui

        local UICorner = Instance.new("UICorner")
        UICorner.CornerRadius = UDim.new(1, 0)
        UICorner.Parent = CircleFrame

        local UIStroke = Instance.new("UIStroke")
        UIStroke.Color = Color3.fromRGB(0, 255, 255) 
        UIStroke.Thickness = 1.5
        UIStroke.Transparency = 0.4
        UIStroke.Parent = CircleFrame

        -- 벽 관통 감지 함수
        local function IsVisible(targetHead)
            if not LocalPlayer.Character or not targetHead then return false end
            local obscuringParts = Camera:GetPartsObscuringTarget({targetHead.Position}, {LocalPlayer.Character, targetHead.Parent})
            return #obscuringParts == 0
        end

        -- 유저 스캔 알고리즘
        local function GetClosestTargetToCenter()
            local closestTargetHead = nil
            local shortestDistance = _G.Rivals_Aimbot_FOV
            local centerPos = Vector2.new(Mouse.ViewSizeX / 2, Mouse.ViewSizeY / 2)

            for _, player in ipairs(Players:GetPlayers()) do
                if IsEnemy(player) and player.Character then
                    local char = player.Character
                    if char and char:FindFirstChild("Head") and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                        local isDown = char:FindFirstChild("IsDown") or char:FindFirstChild("Downed") or char:FindFirstChild("Ragdoll")
                        if not isDown then
                            local head = char.Head
                            local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                            
                            if onScreen and IsVisible(head) then
                                local distance = (Vector2.new(headPos.X, headPos.Y) - centerPos).Magnitude
                                if distance < shortestDistance then
                                    shortestDistance = distance
                                    closestTargetHead = head
                                end
                            end
                        end
                    end
                end
            end
            return closestTargetHead
        end

        -- [하이퍼 조속 오버드라이브] 딜레이 요소를 전면 상쇄하고 흡착 가속도를 물리 한계로 개조
        local aimConn
        aimConn = RunService.RenderStepped:Connect(function()
            if not _G.Rivals_Aimbot_Enabled then if aimConn then aimConn:Disconnect() end return end

            if CircleFrame then
                local currentSize = _G.Rivals_Aimbot_FOV * 2
                CircleFrame.Size = UDim2.new(0, currentSize, 0, currentSize)
            end

            -- 우클릭 유지 시 가동
            if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                local targetHead = GetClosestTargetToCenter()
                if targetHead then
                    pcall(function()
                        local headPos, onScreen = Camera:WorldToViewportPoint(targetHead.Position)
                        
                        if onScreen and mousemoverel then
                            local currentMouse = UserInputService:GetMouseLocation()
                            
                            -- 남은 거리 계산 (X, Y 델타값)
                            local diffX = headPos.X - currentMouse.X
                            local diffY = headPos.Y - currentMouse.Y
                            
                            -- [핵심 최고 속도 업그레이드 수식]
                            -- 1단계 지정 시 분모 보간값을 물리 한계선인 0.08 수준으로 압축 적용하여
                            -- 뚝뚝 끊기는 부자연스러운 틱 워프 없이, 현존 최고 수준의 극강 흡착 반응 속도를 출력합니다.
                            local smoothFactor = math.max((_G.Rivals_Aimbot_Slowness * 0.08), 0.05)
                            local moveX = diffX / smoothFactor
                            local moveY = diffY / smoothFactor
                            
                            -- 손 찢어짐 없는 한계 내부에서 우주 속도 레벨로 추적 실행
                            mousemoverel(moveX, moveY)
                        end
                    end)
                end
            end
        end)
        table.insert(_G.Rivals_Connections, aimConn)
    end,
})

-- ================= [ 2. 오직 적팀만 적용되는 월핵 ESP ] =================
local EspToggle = Tab:CreateToggle({
    Name = "적군 실루엣 ESP (벽 관통 표시)",
    CurrentValue = false,
    Flag = "Rivals_ESP_Toggle_Flag",
    Callback = function(Value)
        _G.Rivals_ESP_Enabled = Value
        if not Value then CleanUpAll() return end

        local function ApplyHighlight(char)
            if not char or char:FindFirstChild("Rivals_ESP") then return end
            
            local Highlight = Instance.new("Highlight")
            Highlight.Name = "Rivals_ESP"
            Highlight.FillColor = Color3.fromRGB(255, 0, 0) 
            Highlight.FillTransparency = 0.55             
            Highlight.OutlineColor = Color3.fromRGB(255, 255, 255) 
            Highlight.OutlineTransparency = 0              
            Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop 
            Highlight.Parent = char
        end

        local espLoopConn
        espLoopConn = RunService.Heartbeat:Connect(function()
            if not _G.Rivals_ESP_Enabled then if espLoopConn then espLoopConn:Disconnect() end return end

            for _, player in ipairs(Players:GetPlayers()) do
                if IsEnemy(player) and player.Character then
                    ApplyHighlight(player.Character)
                elseif player.Character and player.Character:FindFirstChild("Rivals_ESP") and not IsEnemy(player) then
                    player.Character.Rivals_ESP:Destroy()
                end
            end
        end)
        table.insert(_G.Rivals_Connections, espLoopConn)
    end,
})

-- ================= [ 3. 슬라이더 설정 조절부 ] =================
local FOVSlider = Tab:CreateSlider({
    Name = "에임 원 크기 (FOV 범위)",
    Range = {10, 500},            
    Increment = 10,               
    Suffix = "Size",
    CurrentValue = 150,
    Flag = "Rivals_FOV_Slider_Flag_Fixed",
    Callback = function(Value)
        _G.Rivals_Aimbot_FOV = Value
    end,
})

local SpeedSlider = Tab:CreateSlider({
    Name = "에임 조준 부드러움 (1단계 최하로 설정 시 번개 흡착)",
    Range = {1, 20},              
    Increment = 1,                
    Suffix = "Smooth",
    CurrentValue = 1,             
    Flag = "Rivals_Smoothness_Slider_Flag_Fixed",
    Callback = function(Value)
        _G.Rivals_Aimbot_Slowness = Value
    end
})

-- ================= [ 전역 변수 초기화 ] =================
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15 -- 낮을수록 빠름, 높을수록 느림 (기본값: 15)
_G.Aimbot_Connections = _G.Aimbot_Connections or {}
_G.Fov_Circle = _G.Fov_Circle or nil

-- ================= [ 기존 리소스 청소 함수 ] =================
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then 
                pcall(function() conn:Disconnect() end) 
            end
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end
end

-- ================= [ 전역 변수 초기화 ] =================
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}
_G.Fov_Circle = _G.Fov_Circle or nil

-- ================= [ 리소스 및 ESP 청소 함수 ] =================
local function CleanUpAimbot()
    -- 1. 이벤트 커넥션 정리
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            if conn and conn.Connected then 
                pcall(function() conn:Disconnect() end) 
            end
        end
    end
    _G.Aimbot_Connections = {}

    -- 2. FOV 원 제거
    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end

    -- 3. 기존에 생성된 모든 ESP 오브젝트 삭제
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:GetName() == "Custom_ESP_Highlight" or obj:GetName() == "Custom_ESP_Tag" then
            pcall(function() obj:Destroy() end)
        end
    end
end

-- ================= [ 전역 변수 초기화 ] =================
_G.Aimbot_Enabled = false
_G.Aimbot_FOV = 150
_G.Aimbot_Slowness = 15
_G.Aimbot_Connections = _G.Aimbot_Connections or {}
_G.Fov_Circle = _G.Fov_Circle or nil

-- ================= [ 리소스 및 ESP 안전 제거 함수 ] =================
local function CleanUpAimbot()
    if _G.Aimbot_Connections then
        for _, conn in pairs(_G.Aimbot_Connections) do
            pcall(function() 
                if conn and conn.Connected then conn:Disconnect() end 
            end)
        end
    end
    _G.Aimbot_Connections = {}

    if _G.Fov_Circle then
        pcall(function() _G.Fov_Circle:Remove() end)
        _G.Fov_Circle = nil
    end

    -- 게임 성능에 무리를 주지 않는 안전한 태그 기반 태스크 파괴
    task.spawn(function()
        for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
            if player.Character then
                local h = player.Character:FindFirstChild("Custom_ESP_Highlight")
                local t = player.Character:FindFirstChild("Custom_ESP_Tag")
                if h then pcall(function() h:Destroy() end) end
                if t then pcall(function() t:Destroy() end) end
            end
        end
        for _, v in ipairs(workspace:GetChildren()) do
            if v:IsA("Model") then
                local h = v:FindFirstChild("Custom_ESP_Highlight")
                local t = v:FindFirstChild("Custom_ESP_Tag")
                if h then pcall(function() h:Destroy() end) end
                if t then pcall(function() t:Destroy() end) end
            end
        end
    end)
end

local Tab = Window:CreateTab("내가만든맵의핵", nil) -- Title, Image
local MainSection = Tab:CreateSection("내가만든맵의핵")

-- ================= [ 1. 에임핵 및 ESP 메인 토글 ] =================
local AimbotToggle = Tab:CreateToggle({
    Name = "에임핵 & ESP 작동",
    CurrentValue = false,
    Flag = "Aimbot_Main_Toggle",
    Callback = function(Value)
        _G.Aimbot_Enabled = Value

        if _G.Aimbot_Enabled then
            CleanUpAimbot() 

            local Players = game:GetService("Players")
            local RunService = game:GetService("RunService")
            local UserInputService = game:GetService("UserInputService")
            local LocalPlayer = Players.LocalPlayer
            local Camera = workspace.CurrentCamera

            -- FOV 원 생성
            local fovCircle = Drawing.new("Circle")
            fovCircle.Visible = true
            fovCircle.Color = Color3.fromRGB(0, 255, 255)
            fovCircle.Thickness = 1.5
            fovCircle.NumSides = 64
            fovCircle.Radius = _G.Aimbot_FOV
            fovCircle.Filled = false
            _G.Fov_Circle = fovCircle

            -- 레이캐스트 벽 검사 함수 (오류 방지 가드 강화)
            local function IsVisible(targetPart)
                if not LocalPlayer.Character or not targetPart or not targetPart.Parent then return false end
                
                local raycastParams = RaycastParams.new()
                raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
                raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                raycastParams.IgnoreWater = true

                local origin = Camera.CFrame.Position
                local direction = targetPart.Position - origin
                local raycastResult = workspace:Raycast(origin, direction, raycastParams)
                return raycastResult == nil
            end

            -- 안전한 타겟 유효성 검사
            local function IsValidTarget(model)
                if not model or not model:IsA("Model") or model == LocalPlayer.Character then return false end
                
                local head = model:FindFirstChild("Head")
                local humanoid = model:FindFirstChildOfClass("Humanoid")
                
                if head and humanoid and humanoid.Health > 0 then
                    return true
                end
                return false
            end

            -- 실시간 안전 ESP 생성 및 리프레시 함수
            local function ApplyESP(model)
                if not IsValidTarget(model) then return end
                
                local humanoid = model:FindFirstChildOfClass("Humanoid")
                local isPlayer = Players:GetPlayerFromCharacter(model)
                
                -- 1. 외곽선 실루엣 생성
                local highlight = model:FindFirstChild("Custom_ESP_Highlight")
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "Custom_ESP_Highlight"
                    highlight.FillColor = isPlayer and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
                    highlight.FillTransparency = 0.6
                    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                    highlight.OutlineTransparency = 0.2
                    highlight.Parent = model
                end

                -- 2. 머리 위 정보 태그 생성
                local tag = model:FindFirstChild("Custom_ESP_Tag")
                if not tag then
                    tag = Instance.new("BillboardGui")
                    tag.Name = "Custom_ESP_Tag"
                    tag.Size = UDim2.new(0, 140, 0, 35)
                    tag.AlwaysOnTop = true 
                    tag.ExtentsOffset = Vector3.new(0, 3, 0) 
                    tag.Parent = model

                    local label = Instance.new("TextLabel")
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.BackgroundTransparency = 1
                    label.TextColor3 = Color3.fromRGB(255, 255, 255)
                    label.TextStrokeTransparency = 0 
                    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                    label.TextSize = 12
                    label.Font = Enum.Font.SourceSansBold
                    label.Parent = tag
                end
                
                -- 실시간 데이터 바인딩
                if tag then
                    local label = tag:FindFirstChildOfClass("TextLabel")
                    if label and humanoid then
                        local name = isPlayer and isPlayer.Name or model.Name
                        local currentHp = math.floor(humanoid.Health)
                        local maxHp = math.floor(humanoid.MaxHealth)
                        label.Text = string.format("[%s]\nHP: %d / %d", name, currentHp, maxHp)
                    end
                end
            end

            -- [오류 해결의 핵심] 초고속 최적화 에임 및 ESP 타겟 탐색 구조
            local function ScanTargets()
                local closestPart = nil
                local shortestDistance = _G.Aimbot_FOV
                local mousePos = UserInputService:GetMouseLocation()

                -- 1. 가장 빈번한 타겟인 실제 플레이어 리스트 선스캔
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then
                        local char = player.Character
                        if IsValidTarget(char) then
                            ApplyESP(char)
                            local head = char.Head
                            local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                            if onScreen then
                                local distance = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
                                if distance < shortestDistance and IsVisible(head) then
                                    shortestDistance = distance
                                    closestPart = head
                                end
                            end
                        end
                    end
                end

                -- 2. NPC와 몬스터 스캔 (workspace 바로 아래 배치된 모델 및 폴더 내부만 초고속 스캔)
                local function checkModel(obj)
                    if IsValidTarget(obj) then
                        ApplyESP(obj)
                        local head = obj.Head
                        local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                        if onScreen then
                            local distance = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude
                            if distance < shortestDistance and IsVisible(head) then
                                shortestDistance = distance
                                closestPart = head
                            end
                        end
                    end
                end

                for _, obj in ipairs(workspace:GetChildren()) do
                    if obj:IsA("Model") then
                        checkModel(obj)
                    elseif obj:IsA("Folder") then
                        -- 대다수의 RPG나 FPS 게임은 특정 폴더 안에 몬스터를 스폰시킵니다.
                        for _, subObj in ipairs(obj:GetChildren()) do
                            if subObj:IsA("Model") then checkModel(subObj) end
                        end
                    end
                end

                return closestPart
            end

            -- 연산 프레임 분리 처리 루프
            local renderConn
            renderConn = RunService.RenderStepped:Connect(function()
                if not _G.Aimbot_Enabled then
                    CleanUpAimbot()
                    return
                end

                local mousePos = UserInputService:GetMouseLocation()
                if _G.Fov_Circle then
                    _G.Fov_Circle.Position = mousePos
                    _G.Fov_Circle.Radius = _G.Aimbot_FOV
                end

                -- UI 크래시를 방지하기 위해 안전 제어로 타겟 수색 수행
                local success, targetHead = pcall(ScanTargets)
                if success and targetHead and targetHead:IsDescendantOf(workspace) then
                    local targetHeadPos = targetHead.Position
                    local currentLookVector = Camera.CFrame.LookVector
                    local targetDirection = (targetHeadPos - Camera.CFrame.Position).Unit
                    
                    local rawValue = 1 / (_G.Aimbot_Slowness)
                    local calculatedSmoothness = math.clamp(rawValue, 0.005, 1.0)
                                        -- [에임 조준 및 카메라 회전 적용 구역]
                    local newLookVector = currentLookVector:Lerp(targetDirection, calculatedSmoothness)
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + newLookVector)
                end
            end)

            table.insert(_G.Aimbot_Connections, renderConn)
        else
            CleanUpAimbot()
        end
    end,
})

-- ================= [ 2. 원 크기 조절 슬라이더 ] =================
local FOVSlider = Tab:CreateSlider({
    Name = "에임 원 크기 (FOV)",
    Range = {10, 800},
    Increment = 10,
    Suffix = "Size",
    CurrentValue = 150,
    Flag = "Aimbot_FOV_Slider_Flag",
    Callback = function(Value)
        _G.Aimbot_FOV = Value
        
        if _G.Fov_Circle then
            pcall(function() 
                _G.Fov_Circle.Radius = Value 
            end)
        end
    end,
})

-- ================= [ 3. 에임 속도 조절 슬라이더 ] =================
local SpeedSlider = Tab:CreateSlider({
    Name = "에임 설정 값 (낮을수록 반응 속도가 빨라짐)",
    Range = {1, 100},
    Increment = 1,
    Suffix = "Value",
    CurrentValue = 15,
    Flag = "Aimbot_Speed_Slider_Flag",
    Callback = function(Value)
        _G.Aimbot_Slowness = Value
    end,
})
