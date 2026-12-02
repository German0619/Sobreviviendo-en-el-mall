-- MonetizationService: compras con Robux (Developer Products).
--
-- MarketplaceService.ProcessReceipt solo puede tener UN callback por servidor:
-- todas las compras pasan por aqui.
--   * Cada recibo se entrega una sola vez: su PurchaseId queda guardado en
--     data.ProcessedReceipts y se guarda en DataStore ANTES de confirmar.
--   * Si algo falla, se devuelve NotProcessedYet y Roblox lo reintenta luego.
-- Los IDs van en Config.DevProducts (0 = aun no creado en la web de Roblox).
-- Los Game Passes van aparte, en PassService.
--
-- Politica de objetos aleatorios: los diamantes solo sirven para la ruleta
-- (aleatoria). Si el pais del jugador restringe objetos aleatorios pagados
-- (atributo PaidRandomRestricted, lo pone ClassService), no se le venden.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)

local Place = require(Shared.Place)

local DataService = require(script.Parent.DataService)
local ReviveService = require(script.Parent.ReviveService)
local VendingService = require(script.Parent.VendingService)
local ClassService = require(script.Parent.ClassService)

local MonetizationService = {}

local MAX_STORED_RECEIPTS = 100

local function notify(player: Player, message: any, kind: string?)
	Remotes.event("Notify"):FireClient(player, message, kind or "info")
end

-- productId -> function(player): boolean (true = entregado)
local handlers: { [number]: (Player) -> boolean } = {}

local function register(productId: number, handler: (Player) -> boolean)
	if productId and productId ~= 0 then
		handlers[productId] = handler
	end
end

local function buildHandlers()
	register(Config.DevProducts.Revive, function(player)
		return ReviveService.OnRevivePurchased(player)
	end)

	register(Config.DevProducts.ClassSlot, function(player)
		local data = DataService.GetData(player)
		if not data then
			return false
		end
		if data.MaxSlots >= Config.Roulette.MaxSlots then
			-- Ya tenia el maximo: compensar con diamantes para no perder la compra
			DataService.AddDiamonds(player, Config.Roulette.SpinCost * 2, true)
			notify(player, Lang.msg("shop.slotsAlreadyAll"), "info")
			return true
		end
		DataService.Update(player, function(d)
			d.MaxSlots += 1
			d.ClassSlots[d.MaxSlots] = Config.DefaultClass -- el slot nuevo empieza con la clase por defecto
		end)
		notify(player, Lang.msg("shop.newSlot", { n = data.MaxSlots }), "good")
		return true
	end)

	register(Config.DevProducts.PremiumSoda, function(player)
		return VendingService.OnChoiceSodaPurchased(player)
	end)

	-- Recarga de taser (mall): +10 usos al taser que llevas
	register(Config.DevProducts.TaserRecharge, function(player)
		if not Place.IsMall then
			return false -- se entregara cuando este en el mall
		end
		-- (se carga aqui: WeaponService es del mall y este servicio tambien corre en el lobby)
		local WeaponService = require(script.Parent.WeaponService) :: any
		WeaponService.AddTaserUses(player, Config.DevProducts.TaserRechargeUses)
		return true
	end)

	-- Giro de la caja de cosmeticos (lobby)
	register(Config.DevProducts.CosmeticSpin, function(player)
		if not Place.IsLobby then
			return false -- se entregara cuando este en el lobby
		end
		local CosmeticsService = require(script.Parent.CosmeticsService) :: any
		return CosmeticsService.RobuxSpin(player)
	end)

	-- Reinicio de mejoras permanentes (lobby): devuelve lo gastado en puntos de mejora
	register(Config.DevProducts.PermanentReset, function(player)
		if not Place.IsLobby then
			return false -- se entregara cuando este en el lobby
		end
		local PermanentUpgradeService = require(script.Parent.PermanentUpgradeService) :: any
		return PermanentUpgradeService.Reset(player)
	end)

	-- Tiro afortunado: solo se entrega en el lobby (si no, Roblox lo reintenta luego)
	register(Config.DevProducts.LuckySpin, function(player)
		return ClassService.LuckySpin(player)
	end)

	for _, pack in Config.DevProducts.DiamondPacks do
		register(pack.Id, function(player)
			if not DataService.GetData(player) then
				return false
			end
			DataService.AddDiamonds(player, pack.Amount, true)
			notify(player, Lang.msg("shop.diamondsGained", { n = pack.Amount }), "good")
			return true
		end)
	end
end

-- Recibos que se estan entregando ahora mismo. Algunos handlers esperan (revivir carga el
-- personaje, el tiro afortunado guarda): si Roblox repite el mismo recibo en ese rato, se
-- le dice que aun no esta y se entrega una sola vez.
local processing: { [string]: boolean } = {}

local function deliver(receipt, player: Player, purchaseId: string)
	local data = DataService.GetData(player)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if table.find(data.ProcessedReceipts, purchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted -- ya entregado antes
	end

	local handler = handlers[receipt.ProductId]
	if not handler then
		warn("[MonetizationService] Producto sin handler:", receipt.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local ok, granted = pcall(handler, player)
	if not ok then
		warn("[MonetizationService] Error entregando", receipt.ProductId, granted)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not granted then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	DataService.Update(player, function(d)
		table.insert(d.ProcessedReceipts, purchaseId)
		while #d.ProcessedReceipts > MAX_STORED_RECEIPTS do
			table.remove(d.ProcessedReceipts, 1)
		end
	end)
	-- En Studio sin API Services no se puede guardar; igual se entrega.
	if DataService.IsPersistent(player) and not DataService.Save(player) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function processReceipt(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not DataService.WaitForData(player, 15) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local purchaseId = tostring(receipt.PurchaseId)
	if processing[purchaseId] then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- se esta entregando en otra llamada
	end
	processing[purchaseId] = true
	local ok, decision = pcall(deliver, receipt, player, purchaseId)
	processing[purchaseId] = nil
	if not ok then
		warn("[MonetizationService] Error procesando el recibo", purchaseId, decision)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return decision
end

-- Pide al cliente la compra de un producto por nombre.
local function promptProduct(player: Player, kind: any, index: any)
	local productId = 0
	if kind == "ClassSlot" then
		local data = DataService.GetData(player)
		if data and data.MaxSlots >= Config.Roulette.MaxSlots then
			notify(player, Lang.msg("shop.maxSlots"), "info")
			return
		end
		productId = Config.DevProducts.ClassSlot
	elseif kind == "Diamonds" and type(index) == "number" then
		-- nil = aun no se sabe: se trata como restringido
		if player:GetAttribute("PaidRandomRestricted") ~= false then
			notify(player, Lang.msg("shop.noDiamondsSale"), "info")
			return
		end
		local pack = Config.DevProducts.DiamondPacks[index]
		productId = if pack then pack.Id else 0
	elseif kind == "LuckySpin" then
		-- Es un objeto aleatorio pagado: no se vende donde esta restringido
		if player:GetAttribute("PaidRandomRestricted") ~= false then
			notify(player, Lang.msg("shop.noLucky"), "info")
			return
		end
		-- La clase que salga iria al slot equipado: no si esta bloqueado
		if ClassService.IsSlotLocked(player) then
			notify(player, ClassService.LockedMessage(player), "info")
			return
		end
		-- Pedido desde el boton 🍀 de la ruleta fisica: al comprarlo gira esa rueda
		if index == "Wheel" then
			ClassService.MarkLuckyFromWheel(player)
		end
		productId = Config.DevProducts.LuckySpin
	elseif kind == "CosmeticSpin" then
		-- Objeto aleatorio pagado: no se vende donde esta restringido
		if player:GetAttribute("PaidRandomRestricted") ~= false then
			notify(player, Lang.msg("shop.noRobuxSpin"), "info")
			return
		end
		productId = Config.DevProducts.CosmeticSpin
	elseif kind == "PermanentReset" then
		-- Solo si hay algo que reiniciar
		local PermanentUpgradeService = require(script.Parent.PermanentUpgradeService) :: any
		if not Place.IsLobby or PermanentUpgradeService.GetSpent(player) <= 0 then
			notify(player, Lang.msg("shop.noUpgradesToReset"), "info")
			return
		end
		productId = Config.DevProducts.PermanentReset
	elseif kind == "TaserRecharge" then
		-- Solo si llevas un taser que se gasta (con el pase Taser infinito no hace falta)
		local taserUses = player:GetAttribute("WeaponUses_Taser")
		if type(taserUses) ~= "number" then
			notify(player, Lang.msg("shop.needTaser"), "info")
			return
		end
		if taserUses < 0 then
			notify(player, Lang.msg("shop.taserInfinite"), "info")
			return
		end
		productId = Config.DevProducts.TaserRecharge
	else
		return
	end
	if productId == 0 then
		notify(player, Lang.msg("shop.productNotConfigured"), "bad")
		return
	end
	MarketplaceService:PromptProductPurchase(player, productId)
end

function MonetizationService.Start()
	buildHandlers()
	MarketplaceService.ProcessReceipt = processReceipt
	Remotes.event("RequestBuyProduct").OnServerEvent:Connect(promptProduct)
end

return MonetizationService
