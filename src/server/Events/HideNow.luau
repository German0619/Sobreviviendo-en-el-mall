-- ¡Escondanse! (Config.Events.HideNow, 2026-11-30): sirena, WarningSeconds para meterse en
-- un escondite y luego algo barre el mall durante SweepSeconds. Quien este vivo y NO
-- escondido en algun momento del barrido pierde DamageFraction de su vida maxima (una vez).
--
-- Atributos de GameState para client/HideNowFX:
--   HideNowSweepAt  hora del servidor a la que empieza el barrido (marcas y sirena hasta entonces)
--   HideNowSweeping true mientras barre (luz roja y retumbe)

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local GameState = require(Shared.GameState)

local DefenseService = require(script.Parent.Parent.DefenseService)
local EventUtil = require(script.Parent.EventUtil)

local function hit(player: Player, fraction: number)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	-- (proteccion tras revivir: ReviveService.ProtectedUntil)
	local protected = player:GetAttribute("ProtectedUntil")
	if type(protected) == "number" and protected > Workspace:GetServerTimeNow() then
		return
	end
	player:SetAttribute("LastHitBy", "HideNow") -- (analiticas de muertes)
	player:SetAttribute("LastHitAt", Workspace:GetServerTimeNow())
	humanoid:TakeDamage(humanoid.MaxHealth * fraction)
	Remotes.event("Notify"):FireClient(player, "¡Te alcanzó el barrido! La próxima vez, escóndete.", "bad")
	if RunService:IsStudio() then
		print(string.format("[¡Escóndanse!] alcanza a %s", player.Name))
	end
end

return {
	CanStart = function(_ctx)
		return #EventUtil.alivePlayers() > 0
	end,
	Start = function(ctx)
		local def = ctx.Def
		local folder = GameState.Folder
		folder:SetAttribute("HideNowSweepAt", Workspace:GetServerTimeNow() + def.WarningSeconds)
		folder:SetAttribute("HideNowSweeping", nil)
		ctx.SetEndsAt(def.WarningSeconds)

		task.spawn(function()
			task.wait(def.WarningSeconds)
			if ctx.Ended then
				return
			end
			folder:SetAttribute("HideNowSweeping", true)
			ctx.SetEndsAt(def.SweepSeconds)
			Remotes.event("Notify"):FireAllClients("¡Ya pasa! No salgas del escondite.", "bad")

			local alreadyHit: { [Player]: boolean } = {}
			local sweepEnd = os.clock() + def.SweepSeconds
			while os.clock() < sweepEnd and not ctx.Ended do
				for _, player in EventUtil.alivePlayers() do
					if not alreadyHit[player] and not DefenseService.IsHidden(player) then
						alreadyHit[player] = true
						hit(player, def.DamageFraction)
					end
				end
				task.wait(0.2)
			end
			if not ctx.Ended then
				Remotes.event("Notify"):FireAllClients("El barrido terminó: ya pueden salir.", "good")
				ctx.Finish()
			end
		end)

		return function()
			folder:SetAttribute("HideNowSweepAt", nil)
			folder:SetAttribute("HideNowSweeping", nil)
		end
	end,
}
