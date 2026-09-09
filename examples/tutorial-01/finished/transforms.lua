return function(ctx)
  local front = ctx.readImage("battle/front/mew.png")
  ctx.writeImage(ctx.recolor(front, {{255,255,255},{255,170,200},{180,60,120},{40,0,20}}), "battle/front/mew.png")
end
