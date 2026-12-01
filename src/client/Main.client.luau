-- 클라이언트 진입점 (D-37). 컨트롤러 초기화만 하고, 클라이언트 로직은 Controllers 폴더의 모듈에 둔다.
--
-- 같은 위치의 Controllers 폴더에 있는 ModuleScript를 모두 불러와서 Init → Start 순서로 실행한다.
-- 컨트롤러는 Init(self), Start(self) 중 필요한 것만 만들면 된다.
--   Init  : 다른 컨트롤러가 쓸 값을 준비한다. 모두 끝날 때까지 기다리므로 오래 걸리는 작업은 하지 않는다.
--   Start : 컨트롤러마다 별도 스레드(task.spawn)에서 실행한다. 반복문이나 yield가 있어도 된다.
-- 실행 순서는 모듈 이름의 오름차순이다. Init이 실패한 컨트롤러는 Start를 건너뛴다.
-- Controllers 폴더가 아직 없으면 컨트롤러 0개로 시작한다 (M1에서 만든다).
-- 서버의 Main.server.luau와 같은 구조다. 한쪽을 고치면 다른 쪽도 같이 확인한다.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- 클라이언트는 복제가 끝나기 전에 시작할 수 있어서 WaitForChild로 기다린다.
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameInfo = require(Shared:WaitForChild("GameInfo"))

local logPrefix = "[" .. GameInfo.Name .. "]"
local localPlayer = Players.LocalPlayer

-- 오류를 컨트롤러 이름과 함께 출력 창에 빨간 오류로 남긴다.
-- Main을 멈추지 않으려고 새 스레드에서 error를 호출한다.
local function reportError(name, phase, err)
	local message = string.format("%s 컨트롤러 오류 (%s, %s): %s", logPrefix, name, phase, tostring(err))
	task.spawn(error, message, 0)
end

-- Controllers 폴더의 ModuleScript를 이름순으로 불러온다. 불러오기에 실패한 컨트롤러는 오류를 남기고 뺀다.
local function loadControllers(folder)
	local moduleScripts = {}
	for _, child in folder:GetChildren() do
		if child:IsA("ModuleScript") then
			table.insert(moduleScripts, child)
		end
	end
	table.sort(moduleScripts, function(a, b)
		return a.Name < b.Name
	end)

	local loaded = {}
	local failed = 0
	for _, moduleScript in moduleScripts do
		local ok, result = pcall(require, moduleScript)
		if not ok then
			reportError(moduleScript.Name, "require", result)
			failed += 1
		elseif type(result) ~= "table" then
			reportError(moduleScript.Name, "require", "table이 아닌 값을 반환함 (" .. type(result) .. ")")
			failed += 1
		else
			table.insert(loaded, { Name = moduleScript.Name, Module = result })
		end
	end

	return loaded, failed
end

local controllers = {}
local failedCount = 0

local controllersFolder = script.Parent:FindFirstChild("Controllers")
if controllersFolder then
	controllers, failedCount = loadControllers(controllersFolder)
end

-- Init: 하나씩 차례로 실행하고 끝날 때까지 기다린다.
local runningControllers = {}
for _, controller in controllers do
	if type(controller.Module.Init) ~= "function" then
		table.insert(runningControllers, controller)
	else
		local ok, err = xpcall(controller.Module.Init, debug.traceback, controller.Module)
		if ok then
			table.insert(runningControllers, controller)
		else
			reportError(controller.Name, "Init", err)
			failedCount += 1
		end
	end
end

-- Start: 컨트롤러마다 별도 스레드에서 실행한다.
for _, controller in runningControllers do
	if type(controller.Module.Start) == "function" then
		task.spawn(function()
			local ok, err = xpcall(controller.Module.Start, debug.traceback, controller.Module)
			if not ok then
				reportError(controller.Name, "Start", err)
			end
		end)
	end
end

local startMessage = "%s 클라이언트 시작 v%s (플레이어 %s, 컨트롤러 %d개)"
print(string.format(startMessage, logPrefix, GameInfo.Version, localPlayer.Name, #runningControllers))
if failedCount > 0 then
	warn(string.format("%s 실패한 컨트롤러 %d개 (위의 오류 확인)", logPrefix, failedCount))
end
