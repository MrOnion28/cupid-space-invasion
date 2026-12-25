-- Space Invader
local cupid = require("cupid")
local player = {x = 100,y=300,speed=600,w=32,h=32}
local music
local images = {}
local sounds = {}
local lasers = {}
local width,height = 800,600
local wall_thickness = 1
local boss = nil
local next_boss_time = 30
local walls = {{ x = 0, y = 0, w = width, h = wall_thickness },
  { x = 0, y = height - wall_thickness, w = width, h = wall_thickness }}
local elapsed = 0
local enemies = {}
local tt = 0
local req_t = 3
local lives = 3
local hurt_time = 0
local state = "title"
local font,big_font
local high_score = 0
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
  images.big_enemy = love.graphics.newImage("sprites/big-enemy.png")
  images.boss = love.graphics.newImage("sprites/boss.png")
  images.bouncy_enemy = love.graphics.newImage("sprites/bouncy-enemy.png")
  sounds.laser = love.audio.newSource("sfx/laser.wav", "static")
  sounds.life_lost = love.audio.newSource("sfx/life-lost.wav", "static")
  sounds.enemy_ded = love.audio.newSource("sfx/enemy-ded.wav", "static")
  music = love.audio.newSource("music/theme.wav", "stream")
  music:setLooping(true)
  music:setVolume(0.5)
  music:play()
end
function makeLaser(x,y)
  local laser = {x = x, y = y, vx = 600,w = 30,h=5}
  table.insert(lasers, laser)
end
function makeEnemy()
  local enemy_type = love.math.random()
  local vx,vy,hp,w,h
  if enemy_type <= 0.25 then
    enemy_type = "fast"
    vx = -350
    vy = 0
    hp = 1
    w = 32
    h = 32
  elseif enemy_type <= 0.55 then
    enemy_type = "normal"
    vx = -250
    vy = 0
    hp = 1
    w = 32
    h = 32
  elseif enemy_type <= 0.8 then
    enemy_type = "big"
    vx = -150
    vy = 0
    hp = 3
    w = 48
    h = 48
  elseif enemy_type <= 1 then
    enemy_type = "bouncy"
    vx = -110
    vy = 110
    hp = 0
    w = 32
    h = 32
  end
  local num = love.math.random(0,height-h)
  local enemy = {x=width,y=num,vx=vx,vy = vy,w=w,h=h,enemy_type = enemy_type,hp = hp}
  table.insert(enemies,enemy)
end
function drawSprite(image, box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h / image:getHeight()
  love.graphics.draw(image, box.x, box.y, 0, scaleX, scaleY)
end
function play(sound)
  sound:stop()
  sound:play()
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
  elapsed = 0
  enemies = {}
  tt = 0
  req_t = 2
  lives = 3
  hurt_time = 0
  player = {x = 100,y=300,speed=600,w=32,h=32}
  lasers = {}
  state = "playing"
  boss = nil
  next_boss_time = 30
end
function love.update(dt)
  cupid.update(dt)
  if state == "playing" then
    elapsed = elapsed + dt
    tt = tt + dt
    req_t = math.max(0.3, 2 - tt * 0.01)
    if tt >= next_boss_time then
        if not boss then
            boss = {x = width,y = height / 2 - 48,vx = -50,vy = 0,w = 96,h = 96,hp = 36}
        end
        next_boss_time = next_boss_time + 30
    end
    if not boss and elapsed >= req_t then
        makeEnemy()
        elapsed = elapsed - req_t
    end
    if tt > high_score then
      high_score = tt
    end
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
        enemy.y = enemy.y + enemy.vy * dt
        if enemy.y <= wall_thickness then
          enemy.y = wall_thickness
          enemy.vy = math.abs(enemy.vy)
        elseif enemy.y + enemy.h >= height - wall_thickness then
          enemy.y = height - wall_thickness - enemy.h
          enemy.vy = -math.abs(enemy.vy)
        end
        if enemy.x + enemy.w < 0 then
            table.remove(enemies, i)
            play(sounds.life_lost)
            lives = lives - 1
        elseif checkCollision(player, enemy) then
            table.remove(enemies, i)
            play(sounds.life_lost)
            if hurt_time <= 0 then
                lives = lives - 1
                hurt_time = 1.5
            end
        end
    end
    hurt_time = hurt_time - dt
    if lives <= 0 then
        state = "dead"
    end
    for i = #lasers, 1, -1 do
        local laser = lasers[i]
        for j = #enemies, 1, -1 do
            local enemy = enemies[j]
            if checkCollision(laser, enemy) then
              table.remove(lasers, i)
              enemy.hp = enemy.hp - 1
              if enemy.hp <= 0 then
                  table.remove(enemies, j)
                  play(sounds.enemy_ded)
              end
            end
        end
    end
    if boss then
      boss.x = boss.x + boss.vx * dt
      boss.y = boss.y + boss.vy * dt
      for i = #lasers, 1, -1 do
        local laser = lasers[i]
        if checkCollision(laser, boss) then
          table.remove(lasers, i)
          boss.hp = boss.hp - 1
        end
      end
      if boss.x + boss.w < 0 or checkCollision(boss,player) then
        boss = nil
        play(sounds.life_lost)
        lives = 0
      elseif boss.hp <= 0 then
        boss = nil
        elapsed = 0
        play(sounds.enemy_ded)
      end
    end
    local dy = cupid.input.axis("up", "down") * player.speed * dt
    cupid.move(player, 0, dy,walls)
  elseif cupid.input.pressed("start") then
    startGame()
  end

end
function love.keypressed(key)
  if key == "space" and state == "playing" then
    makeLaser(player.x + player.w/2, player.y+player.h/2)
    play(sounds.laser)
  end
end
function love.draw()
  if state == "playing" then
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
      if enemy.enemy_type == "normal" then
        drawSprite(images.normal_enemy,enemy)
      elseif enemy.enemy_type == "fast" then
        drawSprite(images.fast_enemy,enemy)
      elseif enemy.enemy_type == "big" then
        drawSprite(images.big_enemy,enemy)
      elseif enemy.enemy_type == "bouncy" then
        drawSprite(images.bouncy_enemy,enemy)
      end
    end
    if boss then
      drawSprite(images.boss, boss)
    end
    love.graphics.setFont(font)
    love.graphics.print("Time: " .. string.format("%.1f", tt), 48, 9)
    love.graphics.print("Best time: " .. string.format("%.1f", high_score), 192, 9)
    for i = 1, lives do
      drawSprite(images.heart, {x = width - 8 - 36 * i, y = 4, w = 32, h = 32})
    end
  elseif state == "title" then
    drawCentered("Space Invaders", 190, big_font)
    drawCentered("Press space to shoot lasers at the enemies", 270, font)
    drawCentered("W or up arrow to move up and S or down arrow to move down", 300, font)
    drawCentered("Press space to start", 300, font)
  elseif state == "dead" then
    drawCentered("Game over", 190, big_font)
    drawCentered("Time: " .. string.format("%.1f", tt), 270, font)
    drawCentered("Best time: " .. string.format("%.1f", high_score), 300, font)
    drawCentered("Press Space to play again.", 330, font)
  end
end