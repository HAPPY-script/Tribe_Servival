if _G.Tribe_Servival then
    warn("Script đã chạy! Không thể chạy lại.")
    return
end
_G.Tribe_Servival = true

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local DASH_DISTANCE = 25
local DASH_TIME = 0.15

local function getXZDirection()
    local mouse = player:GetMouse()
    local unitRay = Workspace.CurrentCamera:ScreenPointToRay(mouse.X, mouse.Y)
    local direction = unitRay.Direction

    -- Chỉ XZ, bỏ Y
    direction = Vector3.new(direction.X, 0, direction.Z)

    if direction.Magnitude < 0.1 then
        return Vector3.new(1, 0, 0)
    end

    return direction.Unit
end

local function dash()
    local character = player.Character or player.CharacterAdded:Wait()
    local hrp = character:WaitForChild("HumanoidRootPart")

    local dirXZ = getXZDirection()

    -- 🔥 Raycast để kiểm tra vật cản
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {character}
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude

    local rayResult = Workspace:Raycast(
        hrp.Position,
        dirXZ * DASH_DISTANCE,
        raycastParams
    )

    local finalPos

    if rayResult then
        -- 🧱 Có vật cản → dash đến ngay trước vật đó
        finalPos = rayResult.Position - dirXZ * 2 -- lùi nhẹ 2 studs để không chạm vào tường
    else
        -- Không có vật cản → dash đủ khoảng cách
        finalPos = hrp.Position + dirXZ * DASH_DISTANCE
    end

    -- Tween dash
    local tween = TweenService:Create(
        hrp,
        TweenInfo.new(DASH_TIME, Enum.EasingStyle.Linear),
        { CFrame = CFrame.new(finalPos, finalPos + hrp.CFrame.LookVector) }
    )
    tween:Play()
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Q then
        dash()
    end
end)
