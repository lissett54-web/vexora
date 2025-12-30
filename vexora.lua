local player = { x = 400, y = 300, r = 10 }
local enemies = {}
local bullets = {}
local assistRadius = 140
local enemyR = 14
local bulletSpeed = 420
local assistEnabled = true
local button = { x = 20, y = 20, w = 220, h = 54 }
local pointer = { x = 0, y = 0, active = false }
local primaryTouchId = nil
local shootCandidate = false

local function dist(ax, ay, bx, by)
  local dx, dy = ax - bx, ay - by
  return math.sqrt(dx * dx + dy * dy)
end

local function normalize(dx, dy)
  local m = math.sqrt(dx * dx + dy * dy)
  if m == 0 then return 0, 0 end
  return dx / m, dy / m
end

local function nearestTarget(mx, my, radius)
  local best, bestD = nil, radius
  for _, e in ipairs(enemies) do
    if e.alive then
      local d = dist(mx, my, e.x, e.y)
      if d <= radius and d < bestD then
        best, bestD = e, d
      end
    end
  end
  return best
end

function love.load()
  love.window.setMode(800, 600)
  math.randomseed(os.time())
  for i = 1, 10 do
    table.insert(enemies, { x = math.random(60, 740), y = math.random(60, 540), alive = true })
  end
end

function love.update(dt)
  for i = #bullets, 1, -1 do
    local b = bullets[i]
    b.x = b.x + b.vx * dt
    b.y = b.y + b.vy * dt
    if b.x < -20 or b.x > 820 or b.y < -20 or b.y > 620 then
      table.remove(bullets, i)
    else
      for _, e in ipairs(enemies) do
        if e.alive and dist(b.x, b.y, e.x, e.y) <= enemyR then
          e.alive = false
        end
      end
    end
  end
end

function love.draw()
  love.graphics.setColor(0.2, 0.6, 1.0)
  love.graphics.circle("fill", player.x, player.y, player.r)

  love.graphics.setColor(0.9, 0.2, 0.2)
  for _, e in ipairs(enemies) do
    if e.alive then
      love.graphics.circle("fill", e.x, e.y, enemyR)
    else
      love.graphics.setColor(0.5, 0.5, 0.5)
      love.graphics.circle("fill", e.x, e.y, enemyR)
      love.graphics.setColor(0.9, 0.2, 0.2)
    end
  end

  if assistEnabled and pointer.active then
    local target = nearestTarget(pointer.x, pointer.y, assistRadius)
    love.graphics.setColor(0.1, 1.0, 0.4, 0.2)
    love.graphics.circle("fill", pointer.x, pointer.y, assistRadius)
    love.graphics.setColor(0.1, 1.0, 0.4)
    love.graphics.circle("line", pointer.x, pointer.y, assistRadius)
    if target then
      love.graphics.setColor(1.0, 0.9, 0.1)
      love.graphics.circle("line", target.x, target.y, enemyR + 4)
    end
  end

  love.graphics.setColor(1.0, 0.85, 0.1)
  for _, b in ipairs(bullets) do
    love.graphics.circle("fill", b.x, b.y, 4)
  end

  love.graphics.setColor(assistEnabled and 0.1 or 0.5, assistEnabled and 1.0 or 0.5, 0.4)
  love.graphics.rectangle("fill", button.x, button.y, button.w, button.h, 8, 8)
  love.graphics.setColor(0, 0, 0)
  local label = assistEnabled and "Aim Assist: ON" or "Aim Assist: OFF"
  love.graphics.print(label, button.x + 12, button.y + 16)
end

function love.touchpressed(id, x, y)
  pointer.active = true
  pointer.x, pointer.y = x, y
  if x >= button.x and x <= button.x + button.w and y >= button.y and y <= button.y + button.h then
    assistEnabled = not assistEnabled
    shootCandidate = false
    primaryTouchId = nil
    return
  end
  primaryTouchId = id
  shootCandidate = true
end

function love.touchmoved(id, x, y)
  if id == primaryTouchId then
    pointer.x, pointer.y = x, y
  end
end

function love.touchreleased(id, x, y)
  if id == primaryTouchId and shootCandidate then
    local tx, ty = x, y
    if assistEnabled then
      local target = nearestTarget(x, y, assistRadius)
      if target then
        tx, ty = target.x, target.y
      end
    end
    local dx, dy = normalize(tx - player.x, ty - player.y)
    table.insert(bullets, { x = player.x, y = player.y, vx = dx * bulletSpeed, vy = dy * bulletSpeed })
  end
  if id == primaryTouchId then
    primaryTouchId = nil
    shootCandidate = false
    pointer.active = false
  end
end

function love.mousepressed(x, y, buttonMouse)
  if buttonMouse == 1 then
    if x >= button.x and x <= button.x + button.w and y >= button.y and y <= button.y + button.h then
      assistEnabled = not assistEnabled
      return
    end
    local tx, ty = x, y
    if assistEnabled then
      local target = nearestTarget(x, y, assistRadius)
      if target then
        tx, ty = target.x, target.y
      end
    end
    local dx, dy = normalize(tx - player.x, ty - player.y)
    table.insert(bullets, { x = player.x, y = player.y, vx = dx * bulletSpeed, vy = dy * bulletSpeed })
  end
end
