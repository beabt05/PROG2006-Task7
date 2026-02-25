module Types
  ( Coord
  , Direction(..)
  , Snake(..)
  , Mode(..)
  , Phase(..)
  , FoodState(..)
  , World(..)
  , gridWidth
  , gridHeight
  , tickMicros
  , initialSnake1
  , initialSnake2
  ) where

type Coord = (Int, Int)

data Direction = U | D | L | R
  deriving (Eq, Show)

data Snake = Snake
  { body :: [Coord]
  , direction :: Direction
  , pendingGrowth :: Int
  , alive :: Bool
  , score :: Int
  }
  deriving (Show)

data Mode = SinglePlayer | TwoPlayer
  deriving (Eq, Show)

data Phase
  = Menu
  | Running
  | GameOver
  deriving (Eq, Show)

data FoodState
  = NoFood Int
  | FoodPresent Coord Int
  deriving (Eq, Show)

data World = World
  { phase :: Phase
  , mode :: Mode
  , snake1 :: Snake
  , snake2 :: Maybe Snake
  , foodState :: FoodState
  , highScore :: Int
  , message :: String
  , rngSeed :: Int
  }
  deriving (Show)

-- | Board width in cells.
--
-- >>> gridWidth
-- 40
gridWidth :: Int
gridWidth = 40

-- | Board height in cells.
--
-- >>> gridHeight
-- 40
gridHeight :: Int
gridHeight = 40

-- | Fixed simulation tick duration in microseconds.
--
-- >>> tickMicros
-- 120000
tickMicros :: Int
tickMicros = 120000

-- | Default spawn for player 1 in both modes.
--
-- >>> body initialSnake1
-- [(6,20),(5,20),(4,20)]
initialSnake1 :: Snake
initialSnake1 = Snake
  { body = [(6, 20), (5, 20), (4, 20)]
  , direction = R
  , pendingGrowth = 0
  , alive = True
  , score = 0
  }

-- | Default spawn for player 2 in two-player mode.
--
-- >>> direction initialSnake2
-- L
initialSnake2 :: Snake
initialSnake2 = Snake
  { body = [(33, 20), (34, 20), (35, 20)]
  , direction = L
  , pendingGrowth = 0
  , alive = True
  , score = 0
  }
