module Multiplayer
  ( detectMultiplayerOutcome
  , headHits
  ) where

import SinglePlayer (selfCollision)
import Types

-- | Check whether snake @a@ head overlaps any segment of snake @b@.
--
-- >>> headHits Snake { body = [(4,4)], direction = U, pendingGrowth = 0, alive = True, score = 0 } Snake { body = [(1,1), (4,4)], direction = D, pendingGrowth = 0, alive = True, score = 0 }
-- True
--
-- >>> headHits Snake { body = [(4,5)], direction = U, pendingGrowth = 0, alive = True, score = 0 } Snake { body = [(1,1), (4,4)], direction = D, pendingGrowth = 0, alive = True, score = 0 }
-- False
headHits :: Snake -> Snake -> Bool
headHits a b =
  case body a of
    [] -> False
    h : _ -> h `elem` body b

-- | Resolve multiplayer win/draw/loss outcomes for the current tick.
--
-- >>> detectMultiplayerOutcome Snake { body = [(1,1), (1,2), (1,3)], direction = U, pendingGrowth = 0, alive = True, score = 0 } Snake { body = [(2,2), (2,3), (2,4)], direction = D, pendingGrowth = 0, alive = True, score = 0 }
-- (True,True,"")
--
-- >>> detectMultiplayerOutcome Snake { body = [(3,3), (3,4), (3,3)], direction = U, pendingGrowth = 0, alive = True, score = 0 } Snake { body = [(2,2), (2,3), (2,4)], direction = D, pendingGrowth = 0, alive = True, score = 0 }
-- (False,True,"Player 2 wins! Press r to restart or m for menu.")
detectMultiplayerOutcome :: Snake -> Snake -> (Bool, Bool, String)
detectMultiplayerOutcome s1 s2 =
  let dead1 = selfCollision s1 || headHits s1 s2
      dead2 = selfCollision s2 || headHits s2 s1
      msg
        | dead1 && dead2 = "Draw! Both players lost. Press r to restart or m for menu."
        | dead1 = "Player 2 wins! Press r to restart or m for menu."
        | dead2 = "Player 1 wins! Press r to restart or m for menu."
        | otherwise = ""
   in (not dead1, not dead2, msg)
