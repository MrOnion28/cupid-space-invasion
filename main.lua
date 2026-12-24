-- Space Invader
local cupid = require("cupid")
local player = {x = 100,y=300,speed=600,w=32,h=32}
local images = {}
local lasers = {}
local width,height = 800,600
local wall_thickness = 1
local walls = {{ x = 0, y = 0, w = width, h = wall_thickness },
  { x = 0, y = height - wall_thickness, w = width, h = wall_thickness },
  { x = 0, y = 0, w = wall_thickness, h = height },
  { x = width - wall_thickness, y = 0, w = wall_thickness, h = height }}
local elapsed = 0
local enemies = {}
local tt = 0
local req_t = 2
local lives = 3
local hurt_time = 0
local state = "playing"
function love.load()
  font = love.graphics.newFont(20)
  big_font = love.graphics.newFont(60)
   cupid.input.bind("start", { "space", "return"})
  love.graphics.setDefaultFilter("nearest", "nearest")
  images.player = love.graphics.newImage("sprites/player.png")
  images.laser = love.graphics.newImage("sprites/laser.png")
  images.normal_enemy = love.graphics.newImage("sprites/normal-enemy.png")
  images.fast_enemy = love.graphics.newImage("sprites/fast-enemy.png")
  images.heart = love.graphics.newImage("sprites/heart.png")
end
function makeLaser(x,y)
  local laser = {x = x, y = y, vx = 600,w = 30,h=10}
  table.insert(lasers, laser)
end
function makeEnemy()
  local enemy_type = love.math.random()
  local speed
  if enemy_type > 0.6 then
      enemy_type = "fast"
      speed = -300
  else
    enemy_type = "normal"
    speed = -150
  end
  local num = love.math.random(0,height-32)
  local enemy = {x=width,y=num,vx=speed,w=32,h=32,type = enemy_type}
  table.insert(enemies,enemy)
end
function drawSprite(image, box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h / image:getHeight()
  love.graphics.draw(image, box.x, box.y, 0, scaleX, scaleY)
end
function checkCollision(a, b)
  local collision = false
    if a.x<b.x+b.w and a.x+a.w>b.x and a.y<b.y+b.h and a.y + a.h > b.y then
      collision = true
  end
  return collision
end
local function drawCentered(text, y, f)
  love.graphics.setFont(f)
  love.graphics.printf(text, 0, y, width, "center")
end
local function startGame()
  local elapsed = 0
  local enemies = {}
  local tt = 0
  local req_t = 2
  local lives = 3
  local hurt_time = 0
  local player = {x = 100,y=300,speed=600,w=32,h=32}
  local images = {}
  local lasers = {}
end
function love.update(dt)
  if state == "playing" then
    if elapsed >= req_t then
      makeEnemy()
      elapsed = elapsed - req_t
      req_t = math.max(0.3, req_t - 0.02)
    end
    elapsed = elapsed + dt
    tt = tt+dt
    for i = #lasers, 1, -1 do
        local laser = lasers[i]
        laser.x = laser.x + laser.vx * dt
        if laser.x > width then
            table.remove(lasers, i)
        end
    end
    for i = #enemies, 1, -1 do
        local enemy = enemies[i]
        enemy.x = enemy.x + enemy.vx * dt
        if enemy.x + enemy.w < 0 then
            table.remove(enemies, i)
            lives = lives - 1
      elseif checkCollision(player, enemy) and hurt_time <= 0 then
          table.remove(enemies, i)
          lives = lives - 1
          hurt_time = 1.5
        end
      if lives <= 0 then
        state = "dead"
      end
    end
    hurt_time = hurt_time - dt
    for i = #lasers, 1, -1 do
        local laser = lasers[i]
        for j = #enemies, 1, -1 do
            local enemy = enemies[j]
            if checkCollision(laser, enemy) then
                table.remove(lasers, i)
                table.remove(enemies, j)
                break
            end
        end
    end
    cupid.update(dt)
    local dy = cupid.input.axis("up", "down") * player.speed * dt
    cupid.move(player, 0, dy,walls)
  elseif cupid.input.pressed("start") then
    startGame()
  end
    
end
function love.keypressed(key)
      if key == "space" then
          makeLaser(player.x + player.w/2, player.y+player.h/2)
      end
  end
function love.draw()
  love.graphics.clear(0, 0, 0)
  love.graphics.setColor(1, 1, 1)
  if hurt_time <= 0 or math.floor(hurt_time * 10) % 2 == 0 then
    drawSprite(images.player, player)
  end
  love.graphics.setColor(1, 1, 1)
  for _, laser in ipairs(lasers) do
    drawSprite(images.laser, laser)
  end
  for _, enemy in ipairs(enemies) do
    if enemy.type == "normal" then
      drawSprite(images.normal_enemy,enemy)
    else
      drawSprite(images.fast_enemy,enemy)
    end
  end
  love.graphics.setFont(font)
  love.graphics.print("Time: " .. string.format("%.1f", tt), 48, 9)
  for i = 1, lives do
    drawSprite(images.heart, {x = width - 8 - 36 * i, y = 4, w = 32, h = 32})
  end
  if state == "title" then
    drawCentered("Space Invaders", 190, bigFont)
    drawCentered("Press space to shoot lasers at the enemies", 270, font)
    drawCentered("W or up arrow to move up and S or down arrow to move down", 300, font)
  elseif state == "dead" then
    drawCentered("Game over", 190, big_font)
    drawCentered("Time: " .. string.format("%.1f", tt), 270, font)
    drawCentered("Press Space to play again.", 300, font)
  end
end


