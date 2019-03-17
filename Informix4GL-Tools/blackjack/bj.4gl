# bj.4gl - Blackjack simulator
# Paul Hutton 1992 huttonp@ozemail.com.au

globals
define
  g_opened,
  g_no_players, g_end, g_ptr,
  g_burn, g_dealer_tot, g_sim        smallint,
  gpa_player                        array[4] of record
    hc                                  char(1),
    player_name                          char(10),
    curr_funds                          money(10,0)
  end record,
  g_deck                        char(312),
  ga_bet, ga_sbet, ga_lbet        array[4] of money(10,0),
  ga_cards, ga_scards                array[4] of char(7),
  ga_last                        array[4] of char(1),
  g_dealer                        char(7),
  g_spl, g_dbl, g_sdbl                char(4),
  i, j, p, a, s                        smallint
end globals

main
  call ini_bj()
  call get_options()
  call play()
end main

function ini_bj()

call seed()

let g_end = false
let g_sim = true
let g_ptr = 1
let g_burn = 1
for i = 1 to 4
  initialize gpa_player[i].* to null
end for

end function

function get_options()

define
  l_curr_funds                        money(10,0)
clear screen

let l_curr_funds = 0
while l_curr_funds < 1
  prompt "Enter starting float (ENTER = 100) " for l_curr_funds
  if l_curr_funds is null then
    let l_curr_funds = 100
  end if
end while

let g_no_players = 0
while g_no_players < 1 or g_no_players > 4
  prompt "Enter the number of players (1-4, ENTER = 1) " for char g_no_players
  if g_no_players is null then
    let g_no_players = 1
  end if
end while

for i = 1 to g_no_players
  let gpa_player[i].hc = " "
  while gpa_player[i].hc not matches "[HC]"
    prompt "Is player ", i, " (Human/Computer, ENTER = Computer) ? "
        for char gpa_player[i].hc
    if length(gpa_player[i].hc) = 0 then
      let gpa_player[i].hc = "C"
    end if

    let gpa_player[i].hc = upshift(gpa_player[i].hc)
    if gpa_player[i].hc = "H" then
      let g_sim = false
    end if
  end while

  if gpa_player[i].hc = "H" then
    prompt "Enter name of player ", i, " " for gpa_player[i].player_name
    if length(gpa_player[i].player_name) = 0 then
      let gpa_player[i].player_name = "Human", i using "&" clipped
    end if
  else
    let gpa_player[i].player_name = "Computer", i using "&" clipped
  end if

  let gpa_player[i].curr_funds = l_curr_funds
end for

end function

function play()

define
  l_dummy                        char(1)

clear screen
open window w_deal at 2,2 with 4 rows, 77 columns
    attribute(border, cyan)
display "Dealer" at 2,20 attribute(cyan)

open window w_scards at 7,2 with 4 rows, 77 columns
    attribute(border, cyan)
open window w_cards at 12,2 with 4 rows, 77 columns
    attribute(border, cyan)
open window w_stat at 17,2 with form "bj"
    attribute(border, cyan, form line 1, prompt line last - 1,
    message line last - 1)

while not g_end
  call place_bets()
  call init_deal()
  let g_dealer_tot = card_total(0, "")
  call res_hands()
  call res_funds()

  if not g_sim then
    current window is w_stat
    prompt "Press ENTER to continue " for char l_dummy
    attribute(white)
  end if

  call close_cards()
end while

close window w_deal
close window w_scards
close window w_cards
close window w_stat

end function

function place_bets()

define
  l_ok                                char(1)

current window is w_stat
clear form
for i = 1 to g_no_players
  display gpa_player[i].curr_funds, gpa_player[i].player_name
      to sa_player[i].* attribute(green)

  initialize ga_bet[i] to null
  initialize ga_sbet[i] to null

  if ga_lbet[i] is null then
    let ga_lbet[i] = 1
  end if

  if ga_last[i] is null then
    let ga_last[i] = 'S' ### If starting out, then last was a standoff
  end if

  initialize ga_cards[i] to null
  initialize ga_scards[i] to null
  let g_spl[i] = "N"
  let g_dbl[i] = "N"
  let g_sdbl[i] = "N"
end for

initialize g_dealer to null

message "Enter your bets" attribute(white)
while true
  for p = 1 to g_no_players
    if gpa_player[p].curr_funds > 0 then
      if gpa_player[p].hc = "C" then

        # Evaluate computer bet based on last bet
        case
          when ga_last[p] = "W" let ga_bet[p] = 1
          when ga_last[p] = "S" let ga_bet[p] = ga_lbet[p]
          when ga_last[p] = "L"
            let ga_bet[p] = ga_lbet[p] * 2
            if ga_bet[p] > 100 then
              let ga_bet[p] = 100
            end if
        end case

        if ga_bet[p] > gpa_player[p].curr_funds then
          let ga_bet[p] = gpa_player[p].curr_funds
        end if

        display ga_bet[p] to sa_bet[p].curr_bet attribute(white)
      else
        input ga_bet[p] without defaults from sa_bet[p].* attribute(white)

          before field curr_bet
            if ga_bet[p] is null then
              let ga_bet[p] = 1
            end if

            display ga_bet[p] to sa_bet[p].curr_bet attribute(white)

          after field curr_bet
            if ga_bet[p] > gpa_player[p].curr_funds then
              error " You cannot bet more than you have "
                  attribute(red, reverse)
              next field curr_bet
            end if

        end input
      end if
    end if
  end for

  if not g_sim then
    prompt "Bets correct (Yes/No, ENTER = Yes) ? " for char l_ok
    attribute(white)
    let l_ok = upshift(l_ok)
    if length(l_ok) = 0 then
      let l_ok = "Y"
    else
      if l_ok not matches "[YN]" then
        let l_ok = "N"
      end if
    end if

    if l_ok = "Y" then
      exit while
    end if
  else
    exit while
  end if
end while

for i = 1 to g_no_players
  if ga_bet[i] is null then
    let ga_bet[i] = 0
    display ga_bet[i] to sa_bet[i].curr_bet attribute(white)
  end if

  let gpa_player[i].curr_funds = gpa_player[i].curr_funds - ga_bet[i]
  display gpa_player[i].curr_funds to sa_player[i].curr_funds
      attribute(green)
end for

end function

function init_deal()

for p = 1 to g_no_players
  if ga_bet[p] <> 0 then
    call deal(p, "")
  end if
end for

call deal(0, "")

for p = 1 to g_no_players
  if ga_bet[p] <> 0 then
    call deal(p, "")
  end if
end for

end function

function deal(l_no, l_spl)

define
  l_no, l                        smallint,
  l_spl, l_card                        char(1),
  l_cards                        char(7)

if g_ptr >= g_burn then
  call shuffle()
end if

if l_no = 0 then
  let l = length(g_dealer) + 1
  let l_card = g_deck[g_ptr]
  let g_dealer = g_dealer clipped, l_card

  case
    when l = 1
      open window w_deal1 at 3,30 with 2 rows, 3 columns
          attribute(border, white)
    when l = 2
      open window w_deal2 at 3,32 with 2 rows, 3 columns
          attribute(border, white)
    when l = 3
      open window w_deal3 at 3,34 with 2 rows, 3 columns
          attribute(border, white)
    when l = 4
      open window w_deal4 at 3,36 with 2 rows, 3 columns
          attribute(border, white)
    when l = 5
      open window w_deal5 at 3,38 with 2 rows, 3 columns
          attribute(border, white)
    when l = 6
      open window w_deal6 at 3,40 with 2 rows, 3 columns
          attribute(border, white)
    when l = 7
      open window w_deal7 at 3,42 with 2 rows, 3 columns
          attribute(border, white)
  end case

  display l_card at 1,1 attribute(white)
  display l_card at 2,3 attribute(white)
else
  if l_spl = "S" then
    let l_cards = ga_scards[l_no]
    let l = length(l_cards) + 1
    let l = l + ((l_no - 1) * 7)
    let l_card = g_deck[g_ptr]
    let ga_scards[l_no] = ga_scards[l_no] clipped, l_card

    case
      when l = 1
        open window w_scard11 at 8,6 with 2 rows, 3 columns
            attribute(border, white)
      when l = 2
        open window w_scard12 at 8,8 with 2 rows, 3 columns
            attribute(border, white)
      when l = 3
        open window w_scard13 at 8,10 with 2 rows, 3 columns
            attribute(border, white)
      when l = 4
        open window w_scard14 at 8,12 with 2 rows, 3 columns
            attribute(border, white)
      when l = 5
        open window w_scard15 at 8,14 with 2 rows, 3 columns
            attribute(border, white)
      when l = 6
        open window w_scard16 at 8,16 with 2 rows, 3 columns
            attribute(border, white)
      when l = 7
        open window w_scard17 at 8,18 with 2 rows, 3 columns
            attribute(border, white)

      when l = 8
        open window w_scard21 at 8,25 with 2 rows, 3 columns
            attribute(border, white)
      when l = 9
        open window w_scard22 at 8,27 with 2 rows, 3 columns
            attribute(border, white)
      when l = 10
        open window w_scard23 at 8,29 with 2 rows, 3 columns
            attribute(border, white)
      when l = 11
        open window w_scard24 at 8,31 with 2 rows, 3 columns
            attribute(border, white)
      when l = 12
        open window w_scard25 at 8,33 with 2 rows, 3 columns
            attribute(border, white)
      when l = 13
        open window w_scard26 at 8,35 with 2 rows, 3 columns
            attribute(border, white)
      when l = 14
        open window w_scard27 at 8,37 with 2 rows, 3 columns
            attribute(border, white)

      when l = 15
        open window w_scard31 at 8,44 with 2 rows, 3 columns
            attribute(border, white)
      when l = 16
        open window w_scard32 at 8,46 with 2 rows, 3 columns
            attribute(border, white)
      when l = 17
        open window w_scard33 at 8,48 with 2 rows, 3 columns
            attribute(border, white)
      when l = 18
        open window w_scard34 at 8,50 with 2 rows, 3 columns
            attribute(border, white)
      when l = 19
        open window w_scard35 at 8,52 with 2 rows, 3 columns
            attribute(border, white)
      when l = 20
        open window w_scard36 at 8,54 with 2 rows, 3 columns
            attribute(border, white)
      when l = 21
        open window w_scard37 at 8,56 with 2 rows, 3 columns
            attribute(border, white)

      when l = 22
        open window w_scard41 at 8,63 with 2 rows, 3 columns
            attribute(border, white)
      when l = 23
        open window w_scard42 at 8,65 with 2 rows, 3 columns
            attribute(border, white)
      when l = 24
        open window w_scard43 at 8,67 with 2 rows, 3 columns
            attribute(border, white)
      when l = 25
        open window w_scard44 at 8,69 with 2 rows, 3 columns
            attribute(border, white)
      when l = 26
        open window w_scard45 at 8,71 with 2 rows, 3 columns
            attribute(border, white)
      when l = 27
        open window w_scard46 at 8,73 with 2 rows, 3 columns
            attribute(border, white)
      when l = 28
        open window w_scard47 at 8,75 with 2 rows, 3 columns
            attribute(border, white)
    end case

    display l_card at 1,1 attribute(white)
    display l_card at 2,3 attribute(white)
  else
    let l_cards = ga_cards[l_no]
    let l = length(l_cards) + 1
    let l = l + ((l_no - 1) * 7)
    let l_card = g_deck[g_ptr]
    let ga_cards[l_no] = ga_cards[l_no] clipped, l_card

    case
      when l = 1
        open window w_card11 at 13,6 with 2 rows, 3 columns
            attribute(border, white)
      when l = 2
        open window w_card12 at 13,8 with 2 rows, 3 columns
            attribute(border, white)
      when l = 3
        open window w_card13 at 13,10 with 2 rows, 3 columns
            attribute(border, white)
      when l = 4
        open window w_card14 at 13,12 with 2 rows, 3 columns
            attribute(border, white)
      when l = 5
        open window w_card15 at 13,14 with 2 rows, 3 columns
            attribute(border, white)
      when l = 6
        open window w_card16 at 13,16 with 2 rows, 3 columns
            attribute(border, white)
      when l = 7
        open window w_card17 at 13,18 with 2 rows, 3 columns
            attribute(border, white)

      when l = 8
        open window w_card21 at 13,25 with 2 rows, 3 columns
            attribute(border, white)
      when l = 9
        open window w_card22 at 13,27 with 2 rows, 3 columns
            attribute(border, white)
      when l = 10
        open window w_card23 at 13,29 with 2 rows, 3 columns
            attribute(border, white)
      when l = 11
        open window w_card24 at 13,31 with 2 rows, 3 columns
            attribute(border, white)
      when l = 12
        open window w_card25 at 13,33 with 2 rows, 3 columns
            attribute(border, white)
      when l = 13
        open window w_card26 at 13,35 with 2 rows, 3 columns
            attribute(border, white)
      when l = 14
        open window w_card27 at 13,37 with 2 rows, 3 columns
            attribute(border, white)

      when l = 15
        open window w_card31 at 13,44 with 2 rows, 3 columns
            attribute(border, white)
      when l = 16
        open window w_card32 at 13,46 with 2 rows, 3 columns
            attribute(border, white)
      when l = 17
        open window w_card33 at 13,48 with 2 rows, 3 columns
            attribute(border, white)
      when l = 18
        open window w_card34 at 13,50 with 2 rows, 3 columns
            attribute(border, white)
      when l = 19
        open window w_card35 at 13,52 with 2 rows, 3 columns
            attribute(border, white)
      when l = 20
        open window w_card36 at 13,54 with 2 rows, 3 columns
            attribute(border, white)
      when l = 21
        open window w_card37 at 13,56 with 2 rows, 3 columns
            attribute(border, white)

      when l = 22
        open window w_card41 at 13,63 with 2 rows, 3 columns
            attribute(border, white)
      when l = 23
        open window w_card42 at 13,65 with 2 rows, 3 columns
            attribute(border, white)
      when l = 24
        open window w_card43 at 13,67 with 2 rows, 3 columns
            attribute(border, white)
      when l = 25
        open window w_card44 at 13,69 with 2 rows, 3 columns
            attribute(border, white)
      when l = 26
        open window w_card45 at 13,71 with 2 rows, 3 columns
            attribute(border, white)
      when l = 27
        open window w_card46 at 13,73 with 2 rows, 3 columns
            attribute(border, white)
      when l = 28
        open window w_card47 at 13,75 with 2 rows, 3 columns
            attribute(border, white)
    end case

    display l_card at 1,1 attribute(white)
    display l_card at 2,3 attribute(white)
  end if
end if

let g_ptr = g_ptr + 1

end function

function shuffle()

define
  l_cnt                                array[13] of smallint,
  l_val                                smallint

current window is w_stat
message "Shuffling ..... please wait" attribute(white)

for i = 1 to 13
  let l_cnt[i] = 0
end for

for i = 1 to 312
  while true
    let l_val = rnd(13)
    if l_cnt[l_val] < 24 then
      let l_cnt[l_val] = l_cnt[l_val] + 1
      case
        when l_val = 1
          let g_deck[i] = "A"
        when l_val = 10
          let g_deck[i] = "T"
        when l_val = 11
          let g_deck[i] = "J"
        when l_val = 12
          let g_deck[i] = "Q"
        when l_val = 13
          let g_deck[i] = "K"
        otherwise
          let g_deck[i] = l_val using "&" clipped
      end case
      exit while
    end if
  end while
end for

let g_burn = 312 - rnd(51)
let g_ptr = 1

current window is w_stat
message ""

end function

function special_bets(p)

define
  p, l_tot                        smallint,
  l_cards                        char(7),
  l_spl, l_dbl                        char(1)

  if gpa_player[p].curr_funds >= ga_bet[p] then   #### Check enough funds

    #### Split

    let g_spl[p] = "N"

    let l_cards = ga_cards[p]
    if l_cards[1] = l_cards[2] then
      if gpa_player[p].hc = "C" then
        if l_cards[1] matches "[8A]" then
          let g_spl[p] = "Y"
        end if
      else
        let g_spl[p] = " "
        while g_spl[p] not matches "[YN]"
          current window is w_stat
          prompt gpa_player[p].player_name clipped,
              ", do you wish to split (Yes/No, ENTER = No) ? " for char l_spl
              attribute(white)
          let l_spl = upshift(l_spl)
          if length(l_spl) = 0 then
            let l_spl = "N"
          end if

          let g_spl[p] = l_spl
        end while
      end if
    end if

    if g_spl[p] = "Y" then
      let gpa_player[p].curr_funds = gpa_player[p].curr_funds - ga_bet[p]
      let ga_sbet[p] = ga_bet[p]
      current window is w_stat
      display ga_bet[p], ga_sbet[p] to sa_bet[p].*, sa_sbet[p].*
          attribute(white)
      display gpa_player[p].curr_funds to sa_player[p].curr_funds
          attribute(green)
      let l_cards = l_cards[1]
      let ga_cards[p] = l_cards
      let ga_scards[p] = l_cards

      case
        when p = 1
          close window w_card12
          open window w_scard11 at 8,6 with 2 rows, 3 columns
              attribute(border, white)
        when p = 2
          close window w_card22
          open window w_scard21 at 8,25 with 2 rows, 3 columns
              attribute(border, white)
        when p = 3
          close window w_card32
          open window w_scard31 at 8,44 with 2 rows, 3 columns
              attribute(border, white)
        when p = 4
          close window w_card42
          open window w_scard41 at 8,63 with 2 rows, 3 columns
              attribute(border, white)
      end case

      display l_cards at 1,1 attribute(white)
      display l_cards at 2,3 attribute(white)

      call deal(p, "")
      call deal(p, "S")
    end if

    #### Double down

    let g_dbl[p] = "N"

    let l_tot = card_total(p, "")
    if l_tot > 8 and l_tot < 12 then
      if gpa_player[p].hc = "C" then
        if l_tot = 9 and g_dealer_tot < 7
            or l_tot = 10 and g_dealer_tot < 10
            or l_tot = 11 and g_dealer_tot < 11 then
          let g_dbl[p] = "Y"
        end if
      else
        let g_dbl[p] = " "
        while g_dbl[p] not matches "[YN]"
          current window is w_stat
          prompt gpa_player[p].player_name clipped,
              ", do you wish to double (Yes/No, ENTER = No) ? " for char l_dbl
              attribute(white)
          let l_dbl = upshift(l_dbl)
          if length(l_dbl) = 0 then
            let l_dbl = "N"
          end if

          let g_dbl[p] = l_dbl
        end while
      end if
    end if

    if g_dbl[p] = "Y" then
      let gpa_player[p].curr_funds = gpa_player[p].curr_funds - ga_bet[p]
      let ga_bet[p] = ga_bet[p] * 2
      current window is w_stat
      display ga_bet[p] to sa_bet[p].* attribute(white)
      display gpa_player[p].curr_funds to sa_player[p].curr_funds
          attribute(green)
    end if

    #### Double a split

    let g_sdbl[p] = "N"
    if g_spl[p] = "Y" and gpa_player[p].curr_funds >= ga_sbet[p] then
      let l_tot = card_total(p, "S")
      if l_tot > 8 and l_tot < 12 then
        if gpa_player[p].hc = "C" then
          if l_tot > g_dealer_tot then
            let g_sdbl[p] = "Y"
          end if
        else
          let g_sdbl[p] = " "
          while g_sdbl[p] not matches "[YN]"
            current window is w_stat
            prompt gpa_player[p].player_name clipped,
                " (split), do you wish to double (Yes/No, ENTER = No) ? "
                for char l_dbl attribute(white)
            let l_dbl = upshift(l_dbl)
            if length(l_dbl) = 0 then
              let l_dbl = "N"
            end if

            let g_sdbl[p] = l_dbl
          end while
        end if
      end if

      if g_sdbl[p] = "Y" then
        let gpa_player[p].curr_funds = gpa_player[p].curr_funds - ga_sbet[p]
        let ga_sbet[p] = ga_sbet[p] * 2
        current window is w_stat
        display ga_sbet[p] to sa_sbet[p].* attribute(white)
        display gpa_player[p].curr_funds to sa_player[p].curr_funds
            attribute(green)
      end if
    end if
  end if

end function

function res_hands()

define
  hs                                char(1),
  l_tot                                smallint

for p = 1 to g_no_players
  if ga_bet[p] > 0 then
    call special_bets(p)

    while true
      let l_tot = card_total(p, "")
      if l_tot >= 21 then
        if l_tot > 21 then
          current window is w_stat
          display "Bust" to sa_pstat[p].p_stat attribute(white)
        else
          if l_tot = 21 and bj(p, "") then
            current window is w_stat
            display "BJ" to sa_pstat[p].p_stat attribute(white)
          end if
        end if

        exit while
      else
        if gpa_player[p].hc = "C" then
          let hs = sim_hs(p, "")
        else
          if g_dbl[p] = "Y" or card_total(p, "") < 12 then
            let hs = "H"
          else
            let hs = " "
            while hs not matches "[HS]" and g_dbl[p] <> "D"
                current window is w_stat
                prompt gpa_player[p].player_name clipped, ", you have ",
                    l_tot, ".  (Hit/Stick, ENTER = Hit) ? " for char hs
                    attribute(white)
                if length(hs) = 0 then
                  let hs = "H"
                end if
                let hs = upshift(hs)
            end while
          end if
        end if

        if hs = "H" then
          call deal(p, "")

          #### Set double flag

          if g_dbl[p] = "Y" then
            let g_dbl[p] = "D"
          end if
        else
          exit while
        end if
      end if
    end while
  end if

  #### Handle splits

  if g_spl[p] = "Y" then
    while true
      let l_tot = card_total(p, "S")
      if l_tot >= 21 then
        if l_tot > 21 then
          current window is w_stat
          display "Bust" to sa_sstat[p].s_stat attribute(white)
        else
          if l_tot = 21 and bj(p, "S") then
            current window is w_stat
            display "BJ" to sa_sstat[p].s_stat attribute(white)
          end if
        end if

        exit while
      else
        if gpa_player[p].hc = "C" then
          let hs = sim_hs(p, "S")
        else
          if g_sdbl[p] = "Y" or card_total(p, "S") < 12 then
            let hs = "H"
          else
            let hs = " "
            while hs not matches "[HS]" and g_sdbl[p] <> "D"
                current window is w_stat
                prompt gpa_player[p].player_name clipped, " (split), you have ",
                    l_tot, ".  (Hit/Stick, ENTER = Hit) ? " for char hs
                    attribute(white)
                if length(hs) = 0 then
                  let hs = "H"
                end if
                let hs = upshift(hs)
            end while
          end if
        end if

        if hs = "H" then
          call deal(p, "S")

          #### Set double flag

          if g_sdbl[p] = "Y" then
            let g_sdbl[p] = "D"
          end if
        else
          exit while
        end if
      end if
    end while
  end if

end for

let l_tot = card_total(0, "")
while l_tot < 17
  call deal(0, "")
  let l_tot = card_total(0, "")
end while

let g_dealer_tot = l_tot
if g_dealer_tot > 21 then
  open window w_dstat at 3,50 with 1 rows, 5 columns
  display "Bust" at 1,1 attribute(white)
else
  if g_dealer_tot = 21 and bj(0, "") then
    open window w_dstat at 3,50 with 1 rows, 5 columns
    display "BJ" at 1,1 attribute(white)
  end if
end if

end function

function sim_hs(p, l_spl)

define
  p, l_tot                        smallint,
  l_spl                                char(1)

let l_tot = card_total(p, l_spl)

case
  when l_tot > 16
    return "S"
  when l_tot < 12
    return "H"
  when l_tot - 10 > g_dealer_tot
    return "S"
  otherwise
    return "H"
end case

end function

function card_total(l_no, l_spl)

define
  l_no, l_tot, l_no_aces, l,
  l_num                                smallint,
  l_spl, l_ch                        char(1),
  l_str                                char(7)

let l_tot = 0
let l_no_aces = 0

if l_no = 0 then
  let l_str = g_dealer
else
  if l_spl = "S" then
    let l_str = ga_scards[l_no]
  else
    let l_str = ga_cards[l_no]
  end if
end if

for l = 1 to length(l_str)
  let l_ch = l_str[l]
  case
    when l_ch = "A"
      let l_tot = l_tot + 11
      let l_no_aces = l_no_aces + 1
    when l_ch matches "[TJQK]"
      let l_tot = l_tot + 10
    otherwise
      let l_num = l_ch
      let l_tot = l_tot + l_num
  end case
end for

while l_no_aces > 0 and l_tot > 21
  let l_tot = l_tot - 10
  let l_no_aces = l_no_aces - 1
end while

return l_tot

end function

function res_funds()

for p = 1 to g_no_players
  if ga_bet[p] > 0 then
    case who_won(p, "")
      when "S"        #### Stand
        let gpa_player[p].curr_funds = gpa_player[p].curr_funds + ga_bet[p]
        let ga_last[p] = "S"
        current window is w_stat
        display "Stand" to sa_pstat[p].p_stat attribute(white)

      when "P"         #### Player win
        let gpa_player[p].curr_funds = gpa_player[p].curr_funds +
            (ga_bet[p] * 2)
        let ga_last[p] = "W"
        current window is w_stat
        display "Win" to sa_pstat[p].p_stat attribute(white)

      when "B"        #### BJ
        let gpa_player[p].curr_funds = gpa_player[p].curr_funds +
            (ga_bet[p] * 3)
        let ga_last[p] = "W"
        current window is w_stat
        display "BJ" to sa_pstat[p].p_stat attribute(white)

      otherwise #### Lose
        let ga_last[p] = "L"
        current window is w_stat
        display "Lose" to sa_pstat[p].p_stat attribute(white)

    end case

    display gpa_player[p].curr_funds to sa_player[p].curr_funds
        attribute(green)

    if g_spl[p] = "Y" then
      case who_won(p, "S")
        when "S"        #### Stand
          let gpa_player[p].curr_funds = gpa_player[p].curr_funds + ga_sbet[p]
          current window is w_stat
          display "Stand" to sa_sstat[p].s_stat attribute(white)

        when "P"         #### Player win
          let gpa_player[p].curr_funds = gpa_player[p].curr_funds +
              (ga_sbet[p] * 2)

          case
            when ga_last[p] = "L" let ga_last[p] = "S"
            when ga_last[p] = "S" let ga_last[p] = "W"
          end case

          current window is w_stat
          display "Win" to sa_sstat[p].s_stat attribute(white)

        when "B"        #### BJ
          let gpa_player[p].curr_funds = gpa_player[p].curr_funds +
              (ga_sbet[p] * 3)

          case
            when ga_last[p] = "L" or ga_last[p] = "S" let ga_last[p] = "W"
          end case

          current window is w_stat
          display "BJ" to sa_sstat[p].s_stat attribute(white)

        otherwise #### Lose

          case
            when ga_last[p] = "W" let ga_last[p] = "S"
            when ga_last[p] = "S" let ga_last[p] = "L"
          end case

          current window is w_stat
          display "Lose" to sa_sstat[p].s_stat attribute(white)

      end case

      display gpa_player[p].curr_funds to sa_player[p].curr_funds
          attribute(green)
    end if
  end if
end for

for p = 1 to g_no_players
  if gpa_player[p].curr_funds > 0 then
    exit for
  end if
end for

if p > g_no_players then
  let g_end = true
end if

end function

function who_won(l_no, l_spl)

define
  l_player_tot,
  l_no                                smallint,
  l_spl                                char(1)

let l_player_tot = card_total(l_no, l_spl)

if l_player_tot > 21 then
  return "L"
else
  if l_player_tot = 21 and bj(l_no, l_spl) then
    if g_dealer_tot = 21 and bj(0, "") then
      return "S"
    else
      return "B"
    end if
  else
    if g_dealer_tot > 21 then
      return "P"
    else
      if g_dealer_tot = 21 and bj(0, "") then
        return "L"
      else
        case
          when l_player_tot > g_dealer_tot
            return "P"
          when l_player_tot < g_dealer_tot
            return "L"
          otherwise
            return "S"
        end case
      end if
    end if
  end if
end if

end function

function bj(l_no, l_spl)

define
  l_no                                smallint,
  l_spl                                char(1)

if l_no = 0 then
  if length(g_dealer) = 2 then
    return true
  end if
else
  if l_spl = "S" then
    if length(ga_scards[l_no]) = 2 then
      return true
    end if
  else
    if length(ga_cards[l_no]) = 2 then
      return true
    end if
  end if
end if

return false

end function

function close_cards()

whenever error continue

#### Close dealer display window

close window w_dstat

#### Close dealer cards

close window w_deal1
close window w_deal2
close window w_deal3
close window w_deal4
close window w_deal5
close window w_deal6
close window w_deal7

#### Close cards

close window w_card11
close window w_card12
close window w_card13
close window w_card14
close window w_card15
close window w_card16
close window w_card17

close window w_card21
close window w_card22
close window w_card23
close window w_card24
close window w_card25
close window w_card26
close window w_card27

close window w_card31
close window w_card32
close window w_card33
close window w_card34
close window w_card35
close window w_card36
close window w_card37

close window w_card41
close window w_card42
close window w_card43
close window w_card44
close window w_card45
close window w_card46
close window w_card47

#### Close splits if any

close window w_scard11
close window w_scard12
close window w_scard13
close window w_scard14
close window w_scard15
close window w_scard16
close window w_scard17

close window w_scard21
close window w_scard22
close window w_scard23
close window w_scard24
close window w_scard25
close window w_scard26
close window w_scard27

close window w_scard31
close window w_scard32
close window w_scard33
close window w_scard34
close window w_scard35
close window w_scard36
close window w_scard37

close window w_scard41
close window w_scard42
close window w_scard43
close window w_scard44
close window w_scard45
close window w_scard46
close window w_scard47

whenever error stop

end function
