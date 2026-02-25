module SinglePlayer
  ( detectSingleOutcome
  , selfCollision
  ) where

import Types

-- | Check whether snake head overlaps any body segment.
--
-- >>> selfCollision Snake { body = [(2,2), (2,3), (2,2)], direction = U, pendingGrowth = 0, alive = True, score = 0 }
-- True
--
-- >>> selfCollision Snake { body = [(1,1), (1,2), (1,3)], direction = U, pendingGrowth = 0, alive = True, score = 0 }
-- False
selfCollision :: Snake -> Bool
selfCollision s =
  case body s of
    [] -> False
    h : rest -> h `elem` rest

-- | Decide if the single-player round should continue.
--
-- >>> detectSingleOutcome Snake { body = [(1,1), (1,2), (1,3)], direction = U, pendingGrowth = 0, alive = True, score = 0 }
-- (True,True,"")
--
-- >>> detectSingleOutcome Snake { body = [(1,1), (1,2), (1,1)], direction = U, pendingGrowth = 0, alive = True, score = 0 }
-- (False,False,"Game Over! You collided with yourself. Press r to restart or m for menu.")
detectSingleOutcome :: Snake -> (Bool, Bool, String)
detectSingleOutcome s1 =
  if selfCollision s1
    then (False, False, "Game Over! You collided with yourself. Press r to restart or m for menu.")
    else (True, True, "")
