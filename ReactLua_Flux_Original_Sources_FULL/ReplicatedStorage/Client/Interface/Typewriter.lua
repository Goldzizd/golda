--!strict

local RunService = game:GetService("RunService")

local Typewriter = {}
Typewriter.__index = Typewriter

export type TypewriterOptions = {
	text: string,
	charDelay: number?,
	randomizeSpeed: boolean?,
	minDelay: number?,
	maxDelay: number?,
	sound: Sound?,
	soundPitchRandomization: number?,
	skipWhitespaceSound: boolean?,
	richText: boolean?,
}

export type Typewriter = typeof(setmetatable(
	{} :: {
		label: TextLabel,
		targetText: string,
		charDelay: number,
		randomizeSpeed: boolean,
		minDelay: number,
		maxDelay: number,
		sound: Sound?,
		soundPitchRandomization: number,
		skipWhitespaceSound: boolean,
		richText: boolean,
		_baseSoundPlaybackSpeed: number,

		_chars: { string },
		_prefixes: { string },
		_cumulativeTimes: { number },
		_totalDuration: number,
		_totalCharacters: number,

		_playing: boolean,
		_elapsedTime: number,
		_visibleCount: number,
		_connection: RBXScriptConnection?,

		Completed: RBXScriptSignal,
		_completedEvent: BindableEvent,
	},
	Typewriter
	))

local function isWhitespace(char: string): boolean
	return char == " " or char == "\t" or char == "\n" or char == "\r"
end

local function buildTextData(str: string, richText: boolean): ({ string }, { string })
	local visibleChars: { string } = {}
	local prefixes: { string } = { [0] = "" }

	if not richText then
		local ok = pcall(function()
			local built = ""
			local count = 0
			for _, codepoint in utf8.codes(str) do
				local ch = utf8.char(codepoint)
				count += 1
				visibleChars[count] = ch
				built ..= ch
				prefixes[count] = built
			end
		end)

		if not ok then
			visibleChars = {}
			prefixes = { [0] = "" }
			local built = ""
			for i = 1, #str do
				local ch = str:sub(i, i)
				visibleChars[i] = ch
				built ..= ch
				prefixes[i] = built
			end
		end

		return visibleChars, prefixes
	end

	local count = 0
	local built = ""
	local i = 1
	local len = #str

	while i <= len do
		local byte = str:byte(i)

		if byte == 60 then
			local closeIdx = str:find(">", i, true)
			if closeIdx then
				built ..= str:sub(i, closeIdx)
				i = closeIdx + 1
			else
				count += 1
				visibleChars[count] = "<"
				built ..= "<"
				prefixes[count] = built
				i += 1
			end
		else
			local charLen = 1
			if byte >= 0xF0 then
				charLen = 4
			elseif byte >= 0xE0 then
				charLen = 3
			elseif byte >= 0xC0 then
				charLen = 2
			end

			local ch = str:sub(i, i + charLen - 1)
			count += 1
			visibleChars[count] = ch
			built ..= ch
			prefixes[count] = built
			i += charLen
		end
	end

	return visibleChars, prefixes
end

function Typewriter.new(label: TextLabel, options: TypewriterOptions): Typewriter
	assert(label and label:IsA("TextLabel"), "Argument #1 (label) must be a TextLabel")
	assert(options and typeof(options.text) == "string", "Argument #2 (options) must be a table with a 'text' string")

	local self = setmetatable({}, Typewriter) :: any

	self.label = label
	self.targetText = options.text
	self.charDelay = options.charDelay or 0.03
	self.randomizeSpeed = options.randomizeSpeed == true
	self.minDelay = options.minDelay or (self.charDelay * 0.4)
	self.maxDelay = options.maxDelay or (self.charDelay * 1.8)
	self.sound = options.sound
	self.soundPitchRandomization = options.soundPitchRandomization or 0
	self.skipWhitespaceSound = options.skipWhitespaceSound ~= false
	self.richText = options.richText == true

	self._baseSoundPlaybackSpeed = self.sound and self.sound.PlaybackSpeed or 1

	self._playing = false
	self._elapsedTime = 0
	self._visibleCount = 0
	self._connection = nil

	local completedEvent = Instance.new("BindableEvent")
	self._completedEvent = completedEvent
	self.Completed = completedEvent.Event

	self:_rebuildTimings(self.targetText)

	return self
end

function Typewriter._rebuildTimings(self: Typewriter, text: string)
	local visibleChars, prefixes = buildTextData(text, self.richText)

	self._chars = visibleChars
	self._prefixes = prefixes
	self._totalCharacters = #visibleChars

	local cumulativeTimes: { number } = {}
	local runningTime = 0

	for i = 1, self._totalCharacters do
		local charDuration: number
		if self.randomizeSpeed then
			charDuration = self.minDelay + math.random() * (self.maxDelay - self.minDelay)
		else
			charDuration = self.charDelay
		end

		runningTime += charDuration
		cumulativeTimes[i] = runningTime
	end

	self._cumulativeTimes = cumulativeTimes
	self._totalDuration = runningTime
end

function Typewriter._playSoundForChar(self: Typewriter, char: string)
	local sound = self.sound
	if not sound then
		return
	end

	if self.skipWhitespaceSound and isWhitespace(char) then
		return
	end

	local pitchMultiplier = 1 + (0.15 - math.random() * 0.3)
	sound.PlaybackSpeed = self._baseSoundPlaybackSpeed * pitchMultiplier

	sound:Stop()
	sound:Play()
end

function Typewriter._onHeartbeat(self: Typewriter, dt: number)
	self._elapsedTime += dt

	local totalDuration = self._totalDuration
	local totalCharacters = self._totalCharacters

	local progress = totalDuration > 0 and (self._elapsedTime / totalDuration) or 1
	if progress > 1 then
		progress = 1
	elseif progress < 0 then
		progress = 0
	end

	local newVisibleCount: number

	if self.randomizeSpeed then
		local cumulativeTimes = self._cumulativeTimes
		local count = self._visibleCount

		while count < totalCharacters and cumulativeTimes[count + 1] <= self._elapsedTime do
			count += 1
		end

		newVisibleCount = count
	else
		newVisibleCount = math.floor(progress * totalCharacters)
	end

	if newVisibleCount > totalCharacters then
		newVisibleCount = totalCharacters
	end

	local oldVisibleCount = self._visibleCount

	if newVisibleCount > oldVisibleCount then
		self.label.Text = self._prefixes[newVisibleCount]

		local lastNewChar = self._chars[newVisibleCount]
		self:_playSoundForChar(lastNewChar)

		self._visibleCount = newVisibleCount
	end

	local finished = (self._elapsedTime >= totalDuration) or (self._visibleCount >= totalCharacters)

	if finished then
		self:_finish()
	end
end

function Typewriter._finish(self: Typewriter)
	self.label.Text = self.targetText

	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end

	self._playing = false
	self._visibleCount = self._totalCharacters
	self._completedEvent:Fire()
end

function Typewriter.Play(self: Typewriter): Typewriter
	if self._playing then
		return self
	end

	self:_rebuildTimings(self.targetText)

	self._playing = true
	self._elapsedTime = 0
	self._visibleCount = 0
	self.label.Text = ""

	if self._totalCharacters == 0 then
		self:_finish()
		return self
	end

	self._connection = RunService.Heartbeat:Connect(function(dt: number)
		self:_onHeartbeat(dt)
	end)

	return self
end

function Typewriter.Skip(self: Typewriter)
	if not self._playing then
		return
	end
	self:_finish()
end

function Typewriter.Stop(self: Typewriter)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	self._playing = false
end

function Typewriter.Restart(self: Typewriter, newText: string?)
	self:Stop()

	if newText then
		self.targetText = newText
	end

	self:Play()
end

function Typewriter.IsPlaying(self: Typewriter): boolean
	return self._playing
end

function Typewriter.Destroy(self: Typewriter)
	self:Stop()
	self._completedEvent:Destroy()
end

return Typewriter