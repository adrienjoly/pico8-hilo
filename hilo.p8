pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- hilo
-- by adrien joly
-- github.com/adrienjoly/pico8-hilo

hex="0123456789abcdef"
colors={10,11,3,13,9,8,14,2}
numbers={-1,0,1,2,3,4,5,6,7,8,9,10,11}

function _init()
 deck=generate_random_deck()
 grids={generate_grid(),generate_grid()}
 state="title"
 hint=""
 last_card=nil
 new_card=nil
 sel_x=-1 -- set by select_card()
 sel_y=-1 -- set by select_card()
 last_turn=false
 scores=nil
end

function _draw()
 cls(0)
 if state=="title" then
  print("hilo",55,10,6)
  print("eilif svensson & knut stromfors",2,20,5)
  print("pico-8 version by adrien joly",5,30,5)
  print("rules",54,45,6)
  print("* player with lowest sum wins",2,55,5)
  print("* line of same color vanishes",2,65,5)
  print("* next player can use last card,",2,75,5)
  print("  draw new card, or reveal card",2,85,5)
  print("press ❎ to start",30,110,6)
  return
 end
	render_grid(1, sel_x, sel_y, state!="player2")
	render_grid(2, -1, -1, state=="player2")
	if scores then
  print(scores,0,84,5)
 elseif last_card then
	 print("last card: ",0,84,5)
	 print("\#"..hex[last_card.color+1]..last_card.number,44,84,0)
 end
	if state=="player1" then
	elseif state=="drewnewcard" then
  print("put new card: ",0,92,6)
  print("\#"..hex[new_card.color+1]..new_card.number,55,92,0)
	elseif state=="selectedlastcard" then
  print("put last card",0,92,6)
	elseif state=="discardednewcard" then
  print("select a card to reveal",0,92,6)
	end
 print(hint,0,110,6)
end

function _update()
 state=update_state()
 check_hilos()
 last_turn=is_fully_revealed(grids[1]) or is_fully_revealed(grids[2])
end

function update_state()
 if state=="title" then
  if btnp(❎) then
   state="player1"
  elseif btnp(🅾️) then
   stop("bye bye!")
  end
 elseif state=="endofgame" then
  local score1 = count_score(grids[1])
  local score2 = count_score(grids[2])
  scores="player 1: "..score1.." player 2: "..score2
  if score1<score2 then
   hint="you win! new: ❎, quit: 🅾️"
  elseif score1>score2 then
   hint="you lose! new: ❎, quit: 🅾️"
  else
   hint="tie! new: ❎, quit: 🅾️"
  end
  if btnp(❎) then
   _init()
   return "player1"
  elseif btnp(🅾️) then
   stop("bye bye!")
  end
  return "endofgame"
 elseif state=="player1" then
  sel_x=-1
  sel_y=-1
  -- pick new card or last card
  if last_card then
   hint="draw new card: ❎, use last: 🅾️"
  else
   hint="draw new card: ❎"
  end
  if btnp(❎) then
   new_card=draw_from_deck()
   return "drewnewcard"
  elseif btnp(🅾️) and last_card then
   return "selectedlastcard"
  end
 elseif state=="drewnewcard" then
	 assert(new_card)
  hint="select: ⬅️➡️⬆️⬇️❎, discard: 🅾️"
	 -- select card in grid, to replace
	 select_card() -- updates sel_x, sel_y
	 if btnp(❎) then
	  set_card_in(grids[1],new_card,sel_x,sel_y)
	  new_card=nil
   return unless_last_turn("player2")
	 elseif btnp(🅾️) then
	  set_last_card(new_card)
	  new_card=nil
	  return "discardednewcard"
	 end
	elseif state=="discardednewcard" then
	 assert(not new_card)
  hint="select: ⬅️➡️⬆️⬇️❎"
	 -- select card in grid, to reveal
	 local selected_card=select_card() -- updates sel_x, sel_y
	 if btnp(❎) and not selected_card.visible then
	  selected_card.visible=true
   return unless_last_turn("player2")
	 end	
 elseif state=="selectedlastcard" then
	 assert(last_card)
  hint="select: ⬅️➡️⬆️⬇️❎, cancel: 🅾️"
	 -- select card in grid, to replace
	 select_card() -- updates sel_x, sel_y
	 if btnp(🅾️) then
	  return "player1"
	 elseif btnp(❎) then
	  set_card_in(grids[1],last_card,sel_x,sel_y)
	  return unless_last_turn("player2")
	 end
	elseif state=="player2" then
	 -- computer/ai's turn
	 -- dumb implem:
	 local new_card=draw_from_deck()
	 local grid_card=pick_first_hidden(grids[2])
  if not grid_card then
   return "endofgame"
  else
   set_card_in(grids[2],new_card,grid_card.x,grid_card.y)
   return unless_last_turn("player1")
  end
	end
 return state
end

function unless_last_turn(new_state)
 if last_turn then
  return "endofgame"
 else
  return new_state
 end
end

function is_fully_revealed(grid)
 local hidden=0
 for row in all(grid) do
  for card in all(row) do
   if not card.visible then
    hidden=hidden+1
   end
  end
 end
 return hidden==0
end
 
function count_score(grid)
 local score=0
 for row in all(grid) do
  for card in all(row) do
   card.visible=true
   score=score+card.number
  end
 end
 return score
end
 
function check_hilos()
 for player=1,2 do
  local grid=grids[player]
  empty=check_hilos_for(grid)
  if empty then
   return
  end
 end
end
 
function check_hilos_for(grid)
 if #grid==0 or #grid[1]==0 then
  return true -- grid is empty
 end
 -- check horizontal hilos
 if #grid[1]==3 then
  for row in all(grid) do
   if are_same_color(row) then
    printh("found horizontal hilo: "..row[1].color)
    dispose_cards(row)
    del(grid,row)
    return check_hilos_for(grid)
   end
  end
 end
 -- check vertical hilos
 if #grid==3 then
  for x=1,#grid[1] do
   local col={grid[1][x],grid[2][x],grid[3][x]}
   if are_same_color(col) then
    printh("found vertical hilo: "..col[1].color)
    dispose_cards(col)
    del(grid[1],col[1])
    del(grid[2],col[2])
    del(grid[3],col[3])
    return check_hilos_for(grid)
   end
  end
 end
 -- check diagonal hilos
 if #grid==3 and #grid[1]==3 then
  -- 1. top-left to bottom-right
  local diag={grid[1][1],grid[2][2],grid[3][3]}
  if are_same_color(diag) then
   printh("found diagonal hilo: "..diag[1].color)
   dispose_cards(diag)
   del(grid[1],diag[1])
   del(grid[2],diag[2])
   del(grid[3],diag[3])
   -- todo: allow vertical merge instead of horizontal
   return check_hilos_for(grid)
  end
  -- 2. bottom-left to top-right
  diag={grid[3][1],grid[2][2],grid[1][3]}
  if are_same_color(diag) then
   printh("found diagonal hilo: "..diag[1].color)
   dispose_cards(diag)
   del(grid[3],diag[1])
   del(grid[2],diag[2])
   del(grid[1],diag[3])
   -- todo: allow vertical merge instead of horizontal
   return check_hilos_for(grid)
  end
 end
end

function dispose_cards(cards)
 assert(#cards==3)
 local sorted_cards=sort_asc(cards)
 set_last_card(sorted_cards[1])
 add(deck,sorted_cards[2])
 add(deck,sorted_cards[3])
end

function sort_asc(cards)
 assert(#cards==3)
 local a,b,c=cards[1],cards[2],cards[3]
 if a.number>b.number then a,b=b,a end
 if b.number>c.number then b,c=c,b end
 if a.number>b.number then a,b=b,a end
 return {a,b,c}
end

function are_same_color(row)
 assert(#row==3)
 return row[1].visible and row[2].visible and row[3].visible and row[1].color == row[2].color and row[2].color == row[3].color
end

function set_card_in(grid,card,x,y)
	local target=grid[y][x]
 card.visible=true
 grid[y][x]=card
 set_last_card(target)
end

function set_last_card(card)
	if last_card then
	 add(deck,last_card)
	end
	last_card=card
end

function pick_first_hidden(grid)
 for y=1,#grid do
  for x=1,#grid[1] do
   local candidate=grid[y][x]
   if not candidate.visible then
    return {x=x,y=y,color=candidate.color,number=candidate.number}
   end
  end
 end
 return nil
end

function select_card()
 if sel_x==-1 or sel_y==-1 then
  sel_x=1
  sel_y=1
 end
 local last_row = #grids[1]
 local last_col = #grids[1][1]
 if btnp(0) then sel_x=max(sel_x - 1, 1) end        -- left
 if btnp(1) then sel_x=min(sel_x + 1, last_col) end -- right
 if btnp(2) then sel_y=max(sel_y - 1, 1) end        -- up
 if btnp(3) then sel_y=min(sel_y + 1, last_row) end -- down
 return grids[1][sel_y][sel_x]
end

function generate_random_deck()
 local all_cards={}
 local nb_cards=#colors*#numbers --104
 for c in all(colors) do
  for n in all(numbers) do
   local card={color=c,number=n}
   add(all_cards,card)
  end
 end
 assert(#all_cards==nb_cards)
 local randomized={}
 for i=1,nb_cards do
  local rnd_index=ceil(rnd(#all_cards))
  local card=all_cards[rnd_index]
  add(randomized,card)
  del(all_cards,card)
 end
 assert(#randomized==nb_cards)
 assert(#all_cards==0)
 return randomized
end

function draw_from_deck()
 local card=deck[1]
 del(deck,card)
 return card
end

function generate_grid()
 local grid={}
 for y=1,3 do
  grid[y]={}
  for x=1,3 do
   local card=draw_from_deck()
   local cell={
    visible=false,
    number=card.number,
    color=card.color
   }
   -- todo: let the player pick which cards to reveal
   if (x==1 and y==1) or (x==3 and y==3) then
    cell.visible=true
   end
   grid[y][x]=cell
  end
 end
 return grid
end

function render_grid(player, sel_x, sel_y, is_active)
 player_color = 6
 if not is_active then
  player_color = 5
 end
 local grid=grids[player]
 local start_x=(player-1)*127/2
 print("player "..player,start_x+2,(127/2)+4,player_color)
 local card_width=10
 local card_height=15
 local margin=5
 rect(start_x,0,start_x+(127-margin*6)/2-1,127/2-1,player_color)
 for y=1,#grid do
  for x=1,#grid[1] do
   local gx=start_x+margin+(x-1)*(card_width+margin)
   local gy=margin+(y-1)*(card_height+5)
   local card=grid[y][x]
   local number=card.number
   local color=card.color
   local selected=x==sel_x and y==sel_y
   if card.visible==false then
    color=5 -- dark
    number="x"
   end

   -- highlight selection
   if not selected then
    rectfill(gx-2,gy-2,gx+card_width-1,gy+card_height-1,color)
   else
    rect(gx-2,gy-2,gx+card_width-1,gy+card_height-1,color)
   end

   -- draw number
   local text_color=color
   if not selected then
    text_color=0 -- black text on color background
   end
   print(number,gx,gy,text_color)
  end
 end
end
