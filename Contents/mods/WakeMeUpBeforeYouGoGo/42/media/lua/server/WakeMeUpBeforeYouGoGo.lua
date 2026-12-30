-- Wake Me Up Before You Go-Go
-- The game (42.23.0) wakes the animals of an animal zone when the zone goes from "not loaded" to "loaded". After a server
-- start every zone begins as "loaded", although no part of the map is. If something keeps the area loaded, such as a car
-- with its engine running, the zone never changes, and its animals stay frozen and are not sent to the players.
if not isServer() then return end

-- Runs once, after the zones were read from the save and before the first part of the map is loaded. unloading() is the
-- game's own function: it marks a zone as "not loaded" if none of it is, as the game does itself at its first check of
-- any other zone. The game then wakes the animals in its normal way.
local function onServerStarted()
	local zones = DesignationZoneAnimal.getAllZones()
	for i = 0, zones:size() - 1 do
		zones:get(i):unloading()
	end
end

Events.OnServerStarted.Add(onServerStarted)
