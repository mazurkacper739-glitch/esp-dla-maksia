local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local OUTLINE_COLOR = Color3.fromRGB(75, 0, 130)
local FILL_TRANSPARENCY = 1
local OUTLINE_TRANSPARENCY = 0
local DEPTH_MODE = Enum.HighlightDepthMode.AlwaysOnTop
local APPLY_TO_TEAMMATES = true
local IGNORE_LOCAL_PLAYER = true

local TOGGLE_KEY = Enum.KeyCode.H
local espEnabled = true

local function addHighlightToCharacter(character)
if not character then return end
if character:FindFirstChild("FakeESP_Highlight") then return end

local highlight = Instance.new("Highlight")
highlight.Name = "FakeESP_Highlight"
highlight.Adornee = character
highlight.FillTransparency = FILL_TRANSPARENCY
highlight.OutlineTransparency = OUTLINE_TRANSPARENCY
highlight.OutlineColor = OUTLINE_COLOR
highlight.DepthMode = DEPTH_MODE
highlight.Parent = character
end

local function removeHighlightFromCharacter(character)
if not character then return end
local h = character:FindFirstChild("FakeESP_Highlight")
if h then h:Destroy() end
end

local function shouldHighlight(player)
if not player then return false end
if IGNORE_LOCAL_PLAYER and player == LocalPlayer then return false end
if not APPLY_TO_TEAMMATES then
if LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then
return false
end
end
return true
end

local function hookupPlayer(player)
player.CharacterAdded:Connect(function(character)
character:WaitForChild("Humanoid", 5)
if espEnabled and shouldHighlight(player) then
addHighlightToCharacter(character)
end
end)

if player.Character then
if espEnabled and shouldHighlight(player) then
addHighlightToCharacter(player.Character)
end
end

player.CharacterRemoving:Connect(function(character)
removeHighlightFromCharacter(character)
end)
end

for _, player in ipairs(Players:GetPlayers()) do
hookupPlayer(player)
end

Players.PlayerAdded:Connect(function(player)
hookupPlayer(player)
end)

Players.PlayerRemoving:Connect(function(player)
if player.Character then
removeHighlightFromCharacter(player.Character)
end
end)

local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed then return end
if input.KeyCode == TOGGLE_KEY then
espEnabled = not espEnabled
for _, pl in ipairs(Players:GetPlayers()) do
if pl.Character and shouldHighlight(pl) then
if espEnabled then
addHighlightToCharacter(pl.Character)
else
removeHighlightFromCharacter(pl.Character)
end
end
end
end
end)

LocalPlayer.CharacterRemoving:Connect(function(oldChar)
removeHighlightFromCharacter(oldChar)
end)
