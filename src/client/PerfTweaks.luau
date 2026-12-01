-- PerfTweaks (mall): ajustes de rendimiento del cliente (2026-11-30, pensado para moviles).
--
-- * Los carteles y pantallas del mall (SurfaceGui: ~800) dejan de dibujarse a mas de
--   SIGN_DISTANCE studs (por defecto Roblox los dibuja hasta 1000). Dentro del mall, a esa
--   distancia ya no se leen; los que deban verse de lejos pueden llevar el atributo
--   KeepFar = true en su SurfaceGui o en su pieza.

local Workspace = game:GetService("Workspace")

local PerfTweaks = {}

local SIGN_DISTANCE = 140

local function tweak(inst: Instance)
	if inst:IsA("SurfaceGui") then
		local part = inst.Parent
		local keep = inst:GetAttribute("KeepFar") == true or (part ~= nil and part:GetAttribute("KeepFar") == true)
		-- (solo los que siguen con el valor por defecto o sin limite)
		if not keep and (inst.MaxDistance == 0 or inst.MaxDistance > SIGN_DISTANCE) then
			inst.MaxDistance = SIGN_DISTANCE
		end
	end
end

local function watch(map: Instance)
	for _, d in map:GetDescendants() do
		tweak(d)
	end
	map.DescendantAdded:Connect(tweak)
end

function PerfTweaks.Start()
	local map = Workspace:FindFirstChild("Mall") or Workspace:WaitForChild("Mall", 60)
	if map then
		watch(map)
	end
end

return PerfTweaks
