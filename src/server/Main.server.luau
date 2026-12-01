-- 서버 진입점 (D-37). 서비스 초기화만 하고, 게임 로직은 Services 폴더의 모듈에 둔다.
--
-- 같은 위치의 Services 폴더에 있는 ModuleScript를 모두 불러와서 Init → Start 순서로 실행한다.
-- 서비스는 Init(self), Start(self) 중 필요한 것만 만들면 된다.
--   Init  : 다른 서비스가 쓸 값을 준비한다. 모두 끝날 때까지 기다리므로 오래 걸리는 작업은 하지 않는다.
--   Start : 서비스마다 별도 스레드(task.spawn)에서 실행한다. 반복문이나 yield가 있어도 된다.
-- 실행 순서는 모듈 이름의 오름차순이다. Init이 실패한 서비스는 Start를 건너뛴다.
-- Services 폴더가 아직 없으면 서비스 0개로 시작한다 (M1에서 만든다).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameInfo = require(ReplicatedStorage.Shared.GameInfo)

local logPrefix = "[" .. GameInfo.Name .. "]"

-- 오류를 서비스 이름과 함께 출력 창에 빨간 오류로 남긴다.
-- Main을 멈추지 않으려고 새 스레드에서 error를 호출한다.
local function reportError(name, phase, err)
	local message = string.format("%s 서비스 오류 (%s, %s): %s", logPrefix, name, phase, tostring(err))
	task.spawn(error, message, 0)
end

-- Services 폴더의 ModuleScript를 이름순으로 불러온다. 불러오기에 실패한 서비스는 오류를 남기고 뺀다.
local function loadServices(folder)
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

local services = {}
local failedCount = 0

local servicesFolder = script.Parent:FindFirstChild("Services")
if servicesFolder then
	services, failedCount = loadServices(servicesFolder)
end

-- Init: 하나씩 차례로 실행하고 끝날 때까지 기다린다.
local runningServices = {}
for _, service in services do
	if type(service.Module.Init) ~= "function" then
		table.insert(runningServices, service)
	else
		local ok, err = xpcall(service.Module.Init, debug.traceback, service.Module)
		if ok then
			table.insert(runningServices, service)
		else
			reportError(service.Name, "Init", err)
			failedCount += 1
		end
	end
end

-- Start: 서비스마다 별도 스레드에서 실행한다.
for _, service in runningServices do
	if type(service.Module.Start) == "function" then
		task.spawn(function()
			local ok, err = xpcall(service.Module.Start, debug.traceback, service.Module)
			if not ok then
				reportError(service.Name, "Start", err)
			end
		end)
	end
end

print(string.format("%s 서버 시작 v%s (서비스 %d개)", logPrefix, GameInfo.Version, #runningServices))
if failedCount > 0 then
	warn(string.format("%s 실패한 서비스 %d개 (위의 오류 확인)", logPrefix, failedCount))
end
