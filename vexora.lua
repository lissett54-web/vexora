local player = { x = 400, y = 300, r = 10 }
local enemies = {}
local bullets = {}
local assistRadius = 140
local enemyR = 14
local bulletSpeed = 420
local assistEnabled = true
local button = { x = 20, y = 20, w = 180, h = 36 }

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
  local mx, my = love.mouse.getPosition()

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

  if assistEnabled then
    local target = nearestTarget(mx, my, assistRadius)
    love.graphics.setColor(0.1, 1.0, 0.4, 0.2)
    love.graphics.circle("fill", mx, my, assistRadius)
    love.graphics.setColor(0.1, 1.0, 0.4)
    love.graphics.circle("line", mx, my, assistRadius)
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
  love.graphics.rectangle("fill", button.x, button.y, button.w, button.h, 6, 6)
  love.graphics.setColor(0, 0, 0)
  local label = assistEnabled and "Aim Assist: ON" or "Aim Assist: OFF"
  love.graphics.print(label, button.x + 10, button.y + 10)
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
