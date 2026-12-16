function love.load()
  -- Runs once when the game starts.
  love.window.setTitle("Heartstack")
  love.window.setMode(750, 450)

  palette = {
    {1.00, 0.71, 0.76},
    {0.85, 0.75, 0.95},
    {1.00, 0.84, 0.73},
    {0.98, 0.62, 0.96},
  }

  blockHeight = 36
  stack = { { x = 265, y = 380, w = 220, color = palette[1] } }
  moving = { x = 0, y = 380 - blockHeight, w = 220, dir = 1, color = palette[2] }
  gameOver = false
end

function love.draw()
  love.graphics.clear(0.99, 0.94, 0.96)
  for _, b in ipairs(stack) do
    love.graphics.setColor(b.color)
    love.graphics.rectangle("fill", b.x, b.y, b.w, blockHeight - 2, 6, 6)
  end
  love.graphics.setColor(moving.color)
  love.graphics.rectangle("fill", moving.x, moving.y, moving.w, blockHeight - 2, 6, 6)
end

function love.update(dt)
  if gameOver then return end
  moving.x = moving.x + moving.dir * 250 * dt
  if moving.x + moving.w > 750 then moving.dir = -1 end
  if moving.x < 0 then moving.dir = 1 end
end

function love.mousepressed()
  local top = stack[#stack]
  local left = math.max(moving.x, top.x)
  local w = math.min(moving.x + moving.w, top.x + top.w) - left
  if w <= 0 then gameOver = true return end

  table.insert(stack, { x = left, y = moving.y, w = w, color = moving.color })
  moving = {
    x = 0, y = moving.y - blockHeight, w = w, dir = 1,
    color = palette[(#stack % #palette) + 1]
  }
end

  function love.keypressed(k)
    if k == "space" then love.mousepressed() end
end

