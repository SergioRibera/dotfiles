--!strict
local Greeting = {}

function Greeting.forPlayer(name: string): string
	return `Welcome, {name}!`
end

return Greeting
