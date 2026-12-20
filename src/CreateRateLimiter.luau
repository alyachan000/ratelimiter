--!strict
--[[
	RateLimiter (v1.0.0)
	A lightweight, zero-dependency, strictly-typed per-player rate limiter for Luau / Roblox.

	Features:
		- Zero external dependencies (single-script drag & drop)
		- Full --!strict Luau typing with exported `Limiter` type
		- Closure-encapsulated state (timestamp table is completely private)
		- High-precision monotonic timing via `os.clock()` with per-call overrides

	--------------------------------------------------------------------------------
	HOW TO USE
	--------------------------------------------------------------------------------
	local Players = game:GetService("Players")
	local RateLimiter = require(path.to.RateLimiter)

	-- 1. Create a limiter instance with a default cooldown (in seconds)
	local limiter = RateLimiter(0.5)

	-- 2. Guard actions inside your RemoteEvent / service handlers
	--    (Note: Uses dot syntax `.`, NOT colon `:`)
	remoteEvent.OnServerEvent:Connect(function(player: Player, actionName: string)
		if actionName == "Attack" then
			-- Uses default cooldown (0.5s)
			if limiter.isLimited(player, "Attack") then
				return
			end
		elseif actionName == "HeavyAttack" then
			-- Optional: override default cooldown for this call (2.0s)
			if limiter.isLimited(player, "HeavyAttack", 2.0) then
				return
			end
		end

		-- Execute validated action...
	end)

	-- 3. Clean up when a player leaves to prevent memory leaks
	Players.PlayerRemoving:Connect(function(player: Player)
		limiter.clear(player)
	end)

	--------------------------------------------------------------------------------
	API REFERENCE
	--------------------------------------------------------------------------------
	RateLimiter(defaultCooldown: number) -> Limiter
		Returns a new rate limiter using `defaultCooldown` (in seconds) whenever
		no per-call cooldown override is supplied.

	limiter.isLimited(player: Player, action: string, cooldown: number?) -> boolean
		Checks if `player` is currently rate-limited for `action`.
		- Returns `true` if still on cooldown (stored timestamp is unchanged).
		- Returns `false` if allowed (updates timestamp to current `os.clock()`).
		- Passing `cooldown` overrides `defaultCooldown` for that specific check.

	limiter.clear(player: Player) -> ()
		Clears all recorded action timestamps for `player`.
		Always call this on `Players.PlayerRemoving` to avoid leaking Player references.
]]
export type Limiter = {
	isLimited: (player: Player, action: string, cooldown: number?) -> boolean,
	clear: (player: Player) -> (),
}

return function(defaultCooldown: number): Limiter
	local timeStamps: { [Player]: { [string]: number } } = {}
	return {
		isLimited = function(player: Player, action: string, cooldown: number?): boolean
			local now = os.clock()
			local waitTime = cooldown or defaultCooldown
			local playerTimes = timeStamps[player]
			if not playerTimes then
				playerTimes = {}
				timeStamps[player] = playerTimes
			end
			local lastCall = playerTimes[action]
			if lastCall and (now - lastCall) < waitTime then
				return true
			end

			playerTimes[action] = now
			return false
		end,
		clear = function(player: Player)
			timeStamps[player] = nil
		end,
	}
end
