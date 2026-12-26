local cupid = require("cupid")
function love.load()
  -- Runs once when the game starts.
  love.window.setTitle("Heartstack")
  love.window.setMode(750, 450)
  cameraY = 0
  bigFont = love.graphics.newFont("Cherrybomb.ttf", 56)
  mediumFont = love.graphics.newFont("Cherrybomb.ttf", 26)
  smallFont = love.graphics.newFont("Cherrybomb.ttf", 18)
  titleFont = love.graphics.newFont("Cherrybomb.ttf", 72)
  bestScore = cupid.load("best", 0)
  placeSound = love.audio.newSource("pop.mp3", "static")
  bubbles = {}
  local bubbleColors = {
    {1, 0.72, 0.82},
    {0.82, 0.72, 1},
    {1, 0.82, 0.65},
    {0.70, 0.88, 1},
    {1, 0.96, 0.70},
  }
  for i = 1, 15 do
    table.insert(bubbles, {
        x = math.random(0, 750),
        y = math.random(0,450),
        r = math.random(32, 55),
        speed = math.random(15,35),
        color = bubbleColors[math.random(#bubbleColors)]
    })
  end
  palette = {
    {1.00, 0.71, 0.76},
    {0.85, 0.75, 0.95},
    {1.00, 0.84, 0.73},
    {0.98, 0.62, 0.96},
  }

  blockHeight = 36
  stack = { { x = 265, y = 380, w = 260, color = palette[1], jiggle = 0 } }
  moving = { x = 0, y = 380 - blockHeight, w = 260, dir = 1, color = palette[2], jiggle = 0 }
    gameOver = false
  cameraY = 0
end

function drawJellyBlock(x, y, w, h, color, jiggle)
  local squish = (jiggle or 0) * 6
  local bx = x - squish / 2
  local by = y + squish
  local bw = w + squish
  local bh = (h - 2) - squish

  love.graphics.setColor(color[1], color[2], color[3], 0.82)
  love.graphics.rectangle("fill", bx, by, bw, bh, 10, 10)

  love.graphics.setColor(color[1], color[2], color[3], 1)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", bx, by, bw, bh, 10, 10)

  if bw > 18 then
    love.graphics.setColor(1, 1, 1, 0.45)
    love.graphics.rectangle("fill", bx + 6, by + 4, bw - 12, 6, 3, 3)
  end
end

local function drawBubbles(alpha)
  for _, b in ipairs(bubbles) do
    love.graphics.setColor(b.color[1], b.color[2], b.color[3], alpha)
    love.graphics.circle("fill", b.x, b.y, b.r)

    love.graphics.setColor(1, 1, 1, alpha * 1.1)
    love.graphics.setLineWidth(1.5)
    love.graphics.circle("line", b.x, b.y, b.r)

    love.graphics.setColor(1, 1, 1, alpha * 1.6)
    love.graphics.arc("line", "open", b.x, b.y, b.r * 0.72, math.pi * 1.1, math.pi * 1.45)
    love.graphics.circle("fill", b.x + b.r * 0.42, b.y + b.r * 0.42, b.r * 0.12)
  end
end


function love.draw()
  local score = (#stack - 1) * 3
  local r, g, b = 0.98, 0.87, 0.90 -- Pastel Pink (0-10)

  if score > 10 and score <= 25 then
    local t = (score - 10) / 15
    r, g, b = 0.98, 0.87 - t * 0.04, 0.90 - t * 0.14
  elseif score > 25 and score <= 50 then
    local t = math.min((score - 25) / 15, 1)
    r, g, b = 0.98, 0.83 - t * 0.07, 0.76 - t * 0.14
  elseif score > 50 then
    local t = math.min((score - 50) / 30, 1)
    r, g, b = 0.98 - t * 0.06, 0.76 - t * 0.18, 0.62 - t * 0.02
  end

  love.graphics.clear(r, g, b)
  drawBubbles(0.50)
  love.graphics.setColor(1, 0.85, 0.9, 0.08)
  love.graphics.setFont(titleFont)
  love.graphics.setColor(1, 1, 1, 0.75)

  love.graphics.printf("HEARTSTACK", 0, 185, 750, "center")
  love.graphics.push()
  love.graphics.translate(0, cameraY)

  for _, b in ipairs(stack) do
    drawJellyBlock(b.x, b.y, b.w, blockHeight, b.color, 0)
  end

  love.graphics.setColor(1, 1, 1, 0.4)
  local top = stack[#stack]
  love.graphics.rectangle("fill", top.x, -cameraY, 2, 450)
  love.graphics.rectangle("fill", top.x + top.w - 2, -cameraY, 2, 450)

  drawJellyBlock(moving.x, moving.y, moving.w, blockHeight, moving.color, 0)
  love.graphics.pop()
  love.graphics.setColor(0.35,0.25, 0.45)
  love.graphics.setFont(bigFont)
  love.graphics.printf(tostring(#stack - 1), 0, 20, 750, "center")
    if gameOver then
    love.graphics.setColor(0.85, 0.25, 0.45, 0.78)
    love.graphics.rectangle("fill", 0, 0, 750, 450)

    love.graphics.setColor(1, 0.92, 0.96, 0.95)
    love.graphics.setFont(bigFont)
    love.graphics.printf("GAME OVER", 0, 135, 750, "center")
    love.graphics.setFont(mediumFont)
    love.graphics.printf("Score: " .. (#stack - 1), 0, 220, 750, "center")
    love.graphics.printf("Best Score: " .. bestScore, 0, 260, 750, "center")
    love.graphics.setFont(smallFont)
    love.graphics.printf("Tap or press Space to restart", 0, 300, 750, "center")
  end

end


function love.update(dt)
  for _, b in ipairs(bubbles) do
    b.y = b.y - b.speed * dt
    if b.y < -b.r then
      b.y = 450 + b.r
      b.x = math.random(0, 750)
    end
  end
  if gameOver then return end
  moving.x = moving.x + moving.dir * 200 * dt
  if moving.x + moving.w > 750 then moving.dir = -1 end
  if moving.x < 0 then moving.dir = 1 end
  local targetY = math.max(0, 220 - moving.y)
  cameraY = cameraY + (targetY - cameraY) * 5 * dt
end

function love.mousepressed()
  if gameOver then love.load() return end
  local top = stack[#stack]
  local snap = 18
  if math.abs(moving.x - top.x) <= snap then
    moving.x = top.x
  end
  local left = math.max(moving.x, top.x)
  local w = math.min(moving.x + moving.w, top.x + top.w) - left
  if w <= 0 then
  if (#stack - 1) > bestScore then
      bestScore = #stack - 1
      cupid.save("best", bestScore)
    end
    gameOver = true
    return
  end

  table.insert(stack, { x = left, y = moving.y, w = w, color = moving.color, jiggle = 1 })
  placeSound:stop()
  placeSound:play()
  moving = {
    x = 0, y = moving.y - blockHeight, w = w, dir = 1,
    color = palette[(#stack % #palette) + 1],
    jiggle = 0
  }
  end

  function love.keypressed(k)
    if k == "space" then love.mousepressed() end
end

