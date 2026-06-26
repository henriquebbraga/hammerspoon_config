local getOrOpen = function(name)
	local foundApp = hs.application.get(name)
	if foundApp ~= nil then
		foundApp:activate()
		return
	end
	hs.application.open(name)
end

return {
	getOrOpen = getOrOpen,
}
