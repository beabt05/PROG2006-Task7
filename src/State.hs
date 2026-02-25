module State
  ( menuMessage
  , newWorld
  , restartWithMode
  , setMode
  ) where

import Types

menuMessage :: String
menuMessage = "Press 1 for Single Player, 2 for Two Player, q to quit"

-- | Construct the initial menu world.
--
-- >>> phase (newWorld 7)
-- Menu
--
-- >>> mode (newWorld 7)
-- SinglePlayer
newWorld :: Int -> World
newWorld seed =
  World
    { phase = Menu
    , mode = SinglePlayer
    , snake1 = initialSnake1
    , snake2 = Nothing
    , foodState = FoodItems []
    , highScore = 0
    , message = menuMessage
    , rngSeed = seed
    }

-- | Start a fresh round using the currently selected mode.
--
-- >>> phase (restartWithMode (newWorld 99))
-- Running
--
-- >>> snake2 (restartWithMode ((newWorld 99) {mode = TwoPlayer})) == Just initialSnake2
-- True
restartWithMode :: World -> World
restartWithMode w =
  case mode w of
    SinglePlayer ->
      w
        { phase = Running
        , snake1 = initialSnake1
        , snake2 = Nothing
        , foodState = FoodItems []
        , message = ""
        }
    TwoPlayer ->
      w
        { phase = Running
        , snake1 = initialSnake1
        , snake2 = Just initialSnake2
        , foodState = FoodItems []
        , message = ""
        }

-- | Switch mode and immediately restart into that mode.
--
-- >>> mode (setMode TwoPlayer (newWorld 1))
-- TwoPlayer
--
-- >>> phase (setMode TwoPlayer (newWorld 1))
-- Running
setMode :: Mode -> World -> World
setMode m w = restartWithMode (w {mode = m})
