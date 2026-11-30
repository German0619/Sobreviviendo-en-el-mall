-- Mision: Tapar maniquies.
-- En los grandes almacenes cerrados (a oscuras) alguien ha quitado las sabanas de 3
-- maniquies (tag SheetMannequin en su peana, atributo Zone). Al empezar la tarea se han
-- girado solos hacia otro lado. Hay que volver a taparlos con su sabana (SheetDrape:
-- tela modelada que cae de la cabeza al suelo con pliegues).
-- Las sabanas se quitan (y los maniquies vuelven a su sitio) al empezar la noche siguiente.

local CollectionService = game:GetService("CollectionService")
local Tags = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Tags)
local Multi = require(script.Parent.Multi)
local SheetDrape = require(script.Parent.Parent.SheetDrape)

local function mannequinOf(stand: BasePart): Model?
	return stand:FindFirstChildWhichIsA("Model")
end

-- Sabana a la medida del maniqui (lo cubre entero, cabeza y brazos incluidos)
local function cover(stand: BasePart)
	if stand:FindFirstChild("Sheet") then
		return
	end
	local model = mannequinOf(stand)
	if not model then
		return
	end
	local base, profile = SheetDrape.measure(model)
	SheetDrape.build(stand, base, profile)
end

local function uncover(stand: Instance)
	local sheet = stand:FindFirstChild("Sheet")
	if sheet then
		sheet:Destroy()
	end
	local home = stand:GetAttribute("HomeCFrame")
	local model = stand:IsA("BasePart") and mannequinOf(stand)
	if model and typeof(home) == "CFrame" then
		model:PivotTo(home)
	end
end

return Multi.new({
	Type = "CoverMannequins",
	TargetTag = Tags.SheetMannequin,
	TargetAttribute = "Zone",
	ActionText = "Tapar",
	ObjectText = "Maniquí",
	OnActivate = function(stand: BasePart)
		uncover(stand)
		-- Se ha girado solo (hacia un lado al azar)
		local model = mannequinOf(stand)
		if model then
			model:PivotTo(model:GetPivot() * CFrame.Angles(0, math.rad(math.random(100, 260)), 0))
		end
		return nil
	end,
	OnStep = function(stand: BasePart)
		cover(stand)
	end,
	ResetNight = function()
		for _, stand in CollectionService:GetTagged(Tags.SheetMannequin) do
			uncover(stand)
		end
	end,
})
