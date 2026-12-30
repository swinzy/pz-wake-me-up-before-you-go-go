-- With the mod: animals in an animal zone move and are visible after a restart and after a crash of the server, although a
-- running engine keeps their area loaded. The same steps without the mod are in bug_without_mod.lua.
-- Restarting the server in a test needs a runner that allows action = "stop", "start" and "kill" on the server.
local X, Y = 10696, 9366 -- open ground near Muldraugh; the area of 64 x 64 squares is 10688-10751, 9344-9407
local HENS = 6

local function getAnimals()
	local result = {}
	local animals = getCell():getAnimals()
	for i = 0, animals:size() - 1 do
		local animal = animals:get(i)
		if animal:getCustomName() and animal:getCustomName():find("^Test") then result[animal:getCustomName()] = animal end
	end
	return result
end

local function describe()
	local result = { hour = getGameTime():getWorldAgeHours() }
	for name, animal in pairs(getAnimals()) do
		result[name] = { x = animal:getX(), y = animal:getY(), size = animal:getData():getSize(), age = animal:getHoursSurvived(),
			thirst = animal:getStats():get(CharacterStat.THIRST), id = animal:getOnlineID() }
	end
	return result
end

local function make(type, name, x, y)
	local animal = addAnimal(getCell(), x, y, 0, type, AnimalDefinitions.getDef(type):getBreeds():get(0))
	animal:setCustomName(name)
	animal:addToWorld()
end

local function getCar()
	local vehicles = getCell():getVehicles():iterator()
	while vehicles:hasNext() do
		local vehicle = vehicles:next()
		if vehicle:getScriptName():find("CarNormal") and math.abs(vehicle:getX() - X) < 60 then return vehicle end
	end
end

local function makeCar()
	for x = X + 12, 10746, 4 do
		for y = 9350, 9402, 4 do
			local square = getSquare(x, y, 0)
			if square and square:isOutside() then
				local car = addVehicleDebug("Base.CarNormal", IsoDirections.N, nil, square)
				if car and car:getId() ~= -1 then return { x = x, y = y } end
			end
		end
	end
end

local function waitSeconds(seconds)
	return function(t)
		t.data.since = t.data.since or getTimestampMs()
		return getTimestampMs() - t.data.since > seconds * 1000
	end
end

local function count(list, prefix)
	local n = 0
	for name in pairs(list) do
		if name:find(prefix) then n = n + 1 end
	end
	return n
end

local function checkAwake(t, before)
	local now, moved = describe(), 0
	t.equal(count(now, "^TestHen"), HENS, "hens on the server")
	for name, animal in pairs(now) do
		if name:find("^TestHen") then
			t.ok(animal.age - before[name].age <= 1, name .. " got older by more than the hour that may have passed")
			if animal.x ~= before[name].x or animal.y ~= before[name].y then moved = moved + 1 end
		end
	end
	t.ok(moved > 0, "no hen has moved")
	return { moved = moved }
end

return {
	clients = 1,
	mods = { "../Contents/mods/WakeMeUpBeforeYouGoGo" },
	steps = {
		{ on = "server", name = "allow teleporting", run = function() getServerOptions():changeOption("AntiCheatSpeed", "4") end },
		{ on = "client1", name = "go", run = function()
			local player = getPlayer()
			player:setX(X + 3) player:setY(Y + 6) player:setZ(0)
			player:setLastX(X + 3) player:setLastY(Y + 6) player:setLastZ(0)
		end },
		{ on = "server", name = "ground is loaded", timeout = 60, wait = function()
			local player = getOnlinePlayers():get(0)
			return math.abs(player:getX() - X) < 5 and getSquare(X, Y, 0) and getSquare(10746, 9402, 0)
		end },
		{ on = "server", name = "make a car", run = makeCar, wait = getCar, check = function() end },
		{ on = "server", name = "engine runs", run = function()
			local car = getCar()
			car:repair()
			car:cheatHotwire(true, false)
			car:engineDoRunning()
		end, wait = waitSeconds(8), check = function(t)
			t.ok(getCar():isEngineRunning(), "the engine is off")
			return { x = getCar():getX(), y = getCar():getY() }
		end },
		{ on = "server", name = "make animals", exceptions = "fail", run = function()
			DesignationZoneAnimal.new("Test", X - 4, Y - 4, 0, X + 4, Y + 4, true)
			for i = 1, HENS do make("hen", "TestHen" .. i, X - 3 + i, Y) end
			make("hen", "TestOutside", X + 7, Y)
		end, wait = waitSeconds(10), check = describe },
		{ on = "client1", name = "client sees all before", timeout = 30,
			wait = function() return count(getAnimals(), "^Test") == HENS + 1 end, check = describe },
		{ on = "server", name = "before the stop", run = describe },
		{ on = "client1", name = "client leaves", action = "stop" },
		{ on = "server", name = "server stops", action = "stop" },
		{ on = "server", name = "server starts", action = "start" },
		{ on = "client1", name = "client is back", action = "start" },
		{ on = "server", name = "after the restart", timeout = 60, exceptions = "fail", wait = waitSeconds(5), check = describe },
		{ on = "server", name = "awake after the restart", timeout = 60, exceptions = "fail", wait = waitSeconds(15),
			check = function(t) return checkAwake(t, t.results["after the restart"]) end },
		{ on = "client1", name = "client sees all after the restart", wait = function() return count(getAnimals(), "^Test") == HENS + 1 end },
		{ on = "server", name = "save", run = function() saveGame() end },
		{ on = "client1", name = "client leaves again", action = "stop" },
		{ on = "server", name = "server crashes", action = "kill" },
		{ on = "server", name = "server starts after the crash", action = "start" },
		{ on = "client1", name = "client is back again", action = "start" },
		{ on = "server", name = "after the crash", timeout = 60, exceptions = "fail", wait = waitSeconds(5), check = describe },
		{ on = "server", name = "awake after the crash", timeout = 60, exceptions = "fail", wait = waitSeconds(15),
			check = function(t) return checkAwake(t, t.results["after the crash"]) end },
		{ on = "client1", name = "client sees all after the crash", wait = function() return count(getAnimals(), "^Test") == HENS + 1 end },
	},
}
