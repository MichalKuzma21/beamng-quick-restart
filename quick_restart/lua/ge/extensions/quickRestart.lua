-- Quick Restart: restart the current BeamNG mission/challenge with one key.
--
-- Bind "Quick Restart: restart challenge" in Options -> Controls. Pressing it:
--   1. uses the game's own "Restart Mission" action (the same as in the challenge
--      radial menu): vehicles and opponents go back to the start in under a second,
--      without reloading the mission;
--   2. if the mission does not support that (no start screen within 3 s), restarts the
--      mission with the same settings and a short fade;
--   3. presses "Start" on the start screen for you.
--
-- Other mods can call: quickRestart.restart([mode]) with mode "quick" (default) or "fast".

local M = {}
local logTag = 'quickRestart'
local VERSION = '1.0.0'

local QUICK_FALLBACK = 3      -- s without a start screen before quick falls back to fast
local AUTO_START_WINDOW = 12  -- s to wait for the start screen after a restart
local FAST_FADE = 0.15        -- s; the game's default fade is 0.75
-- The mission fades in from black while its start screen appears. Pressing Start in
-- the same frame races that fade (every other restart stayed black), so wait a bit and
-- afterwards make sure the screen is not left black.
local START_DELAY = 0.5
local UNBLACK_AFTER = 1.0
local UNBLACK_FADE = 0.3

local clock = 0
local autoStartUntil, restartStartedAt, restartMode = nil, nil, nil
local savedFade, restoreFadeAt = nil, nil
local lastMission = nil -- { id = ..., settings = { key = value } }
local startSeenAt, quickFallbackAt, unblackAt = nil, nil, nil

local function now() return socket.gettime() end -- wall clock (game dt pauses while loading)

local function fadeIsBlack()
  return ui_fadeScreen and ui_fadeScreen.isBlack and ui_fadeScreen.isBlack() or false
end

local function flatToList(flat)
  local list = {}
  for k, v in pairs(flat or {}) do table.insert(list, { key = k, value = v }) end
  return list
end

-- The flowgraph UI module of a running mission holds the start screen layout; its main
-- button is the same one the UI sends when you click "Start".
local function findStartButton()
  if not core_flowgraphManager then return nil end
  for _, mgr in pairs(core_flowgraphManager.getAllManagers() or {}) do
    local ui = mgr.modules and mgr.modules.ui
    local layout = ui and ui.uiLayout
    if layout and layout.mode == 'startScreen' and not ui.isBuilding then
      for _, button in ipairs(layout.buttons or {}) do
        if button.main then return button end
      end
    end
  end
  return nil
end

local function pressStart()
  local button = findStartButton()
  if not button then return false end
  if restartStartedAt then
    log('I', logTag, string.format('pressing Start (%s restart took %.2f s)', tostring(restartMode), now() - restartStartedAt))
    restartStartedAt = nil
  end
  extensions.hook('onMissionScreenButtonClicked', button)
  unblackAt = now() + UNBLACK_AFTER
  return true
end

local function tryAutoStart()
  if not findStartButton() then startSeenAt = nil return false end
  startSeenAt = startSeenAt or now()
  if now() - startSeenAt < START_DELAY then return false end
  startSeenAt = nil
  return pressStart()
end

local function setFade(seconds)
  local manager = gameplay_missions_missionManager
  if not manager then return end
  if savedFade == nil then savedFade = manager.fadeDuration end
  manager.fadeDuration = seconds
  restoreFadeAt = clock + 6
end

local function restoreFade()
  local manager = gameplay_missions_missionManager
  if manager and savedFade ~= nil then manager.fadeDuration = savedFade end
  savedFade, restoreFadeAt = nil, nil
end

-- mode: 'quick' (default) | 'fast'
local function restart(mode)
  mode = (mode == 'fast') and 'fast' or 'quick'
  local manager = gameplay_missions_missionManager
  local id = manager and manager.getForegroundMissionId()

  if mode == 'quick' then
    if id and core_recoveryPrompt and core_recoveryPrompt.buttonPressed then
      if core_quickAccess and core_quickAccess.setEnabled then core_quickAccess.setEnabled(false) end
      restartMode, restartStartedAt = mode, now()
      log('I', logTag, 'quick restart of ' .. tostring(id))
      core_recoveryPrompt.buttonPressed('restartMission', { type = 'none' })
      quickFallbackAt = now() + QUICK_FALLBACK
      autoStartUntil = clock + AUTO_START_WINDOW
      return
    end
    mode = 'fast'
  end

  restartMode, restartStartedAt = mode, now()
  if id then
    local mission = gameplay_missions_missions.getMissionById(id)
    if not mission then return end
    local settings = (lastMission and lastMission.id == id and lastMission.settings) or mission.lastUserSettings or {}
    log('I', logTag, 'restarting mission ' .. tostring(id) .. ' (' .. mode .. ')')
    setFade(FAST_FADE)
    manager.startFromWithinMission(mission, settings)
  elseif lastMission then
    log('I', logTag, 'starting last mission again ' .. tostring(lastMission.id))
    setFade(FAST_FADE)
    gameplay_missions_missionScreen.startMissionById(lastMission.id, flatToList(lastMission.settings))
  else
    log('W', logTag, 'no mission to restart')
    restartStartedAt = nil
    return
  end
  autoStartUntil = clock + AUTO_START_WINDOW
end

-- ------------------------------------------------------------ hooks

local function onExtensionLoaded()
  log('I', logTag, 'Quick Restart v' .. VERSION .. ' loaded')
end

local function onExtensionUnloaded()
  restoreFade()
end

local function onUpdate(dtReal)
  clock = clock + (dtReal or 0)

  if autoStartUntil then
    if clock > autoStartUntil then
      autoStartUntil, restartStartedAt, startSeenAt = nil, nil, nil
    elseif tryAutoStart() then
      autoStartUntil = nil
    end
  end

  -- quick restart that produced no start screen: the mission does not support it
  if quickFallbackAt then
    if findStartButton() or not autoStartUntil then
      quickFallbackAt = nil
    elseif now() > quickFallbackAt then
      quickFallbackAt = nil
      log('I', logTag, 'no start screen after quick restart, falling back to fast')
      restart('fast')
    end
  end

  -- safety net: never leave the screen black after an automatic Start
  if unblackAt and now() > unblackAt then
    unblackAt = nil
    if fadeIsBlack() and ui_fadeScreen then
      log('I', logTag, 'screen still black after Start, fading in')
      ui_fadeScreen.stop(UNBLACK_FADE)
    end
  end

  if restoreFadeAt and clock > restoreFadeAt then restoreFade() end
end

-- remember what was started and with which settings, so restart can repeat it
local function onMissionStartWithFade(mission, userSettings)
  if mission then lastMission = { id = mission.id, settings = userSettings or {} } end
end

local function onMissionReconfigured(data)
  if data and data.mission then lastMission = { id = data.mission.id, settings = data.newUserSettings or {} } end
end

M.onExtensionLoaded = onExtensionLoaded
M.onExtensionUnloaded = onExtensionUnloaded
M.onUpdate = onUpdate
M.onMissionStartWithFade = onMissionStartWithFade
M.onMissionReconfigured = onMissionReconfigured
M.restart = restart
M.pressStart = pressStart
M.version = VERSION

return M
