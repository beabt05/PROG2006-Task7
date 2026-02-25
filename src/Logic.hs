module Logic
  ( turnSnake1
  , turnSnake2
  , stepWorld
  ) where

import qualified Data.Set as Set
import Multiplayer (detectMultiplayerOutcome)
import SinglePlayer (detectSingleOutcome)
import Types

-- | Turn player 1 snake if the direction is not directly opposite.
--
-- >>> direction (snake1 (turnSnake1 U World { phase = Running, mode = SinglePlayer, snake1 = initialSnake1, snake2 = Nothing, foodState = NoFood 0, highScore = 0, message = "", rngSeed = 1 }))
-- U
turnSnake1 :: Direction -> World -> World
turnSnake1 d w = w {snake1 = turnSnake d (snake1 w)}

-- | Turn player 2 snake if present and if the direction is not directly opposite.
--
-- >>> let w = World { phase = Running, mode = TwoPlayer, snake1 = initialSnake1, snake2 = Just initialSnake2, foodState = NoFood 0, highScore = 0, message = "", rngSeed = 1 }
-- >>> fmap direction (snake2 (turnSnake2 U w))
-- Just U
turnSnake2 :: Direction -> World -> World
turnSnake2 d w = w {snake2 = fmap (turnSnake d) (snake2 w)}

-- | Low-level snake direction update with opposite-turn guard.
--
-- >>> direction (turnSnake L initialSnake1)
-- R
--
-- >>> direction (turnSnake U initialSnake1)
-- U
turnSnake :: Direction -> Snake -> Snake
turnSnake d s
  | opposite d (direction s) = s
  | otherwise = s {direction = d}

-- | Opposite-direction turns are rejected to avoid immediate self-collision by reversal.
--
-- >>> opposite U D
-- True
--
-- >>> opposite U U
-- False
opposite :: Direction -> Direction -> Bool
opposite U D = True
opposite D U = True
opposite L R = True
opposite R L = True
opposite _ _ = False

-- | Advance the world by one tick, including movement, food lifecycle, and outcome.
stepWorld :: World -> World
stepWorld w
  | phase w /= Running = w
  | otherwise =
      let moved1 = moveSnake (snake1 w)
          moved2 = fmap moveSnake (snake2 w)
          (afterFood1, fs1) = consumeFood moved1 (foodState w)
          (afterFood2, fs2) =
            case moved2 of
              Nothing -> (Nothing, fs1)
              Just s2 ->
                let (s2', fs') = consumeFood s2 fs1
                 in (Just s2', fs')
          (alive1, alive2, msg) = detectOutcome afterFood1 afterFood2
          s1Final = afterFood1 {alive = alive1}
          s2Final = fmap (\s -> s {alive = alive2}) afterFood2
          occupied = occupiedCells s1Final s2Final
          (nextFood, nextSeed) = tickFood occupied fs2 (rngSeed w)
          newHigh = maximum (highScore w : score s1Final : maybe [] (pure . score) s2Final)
       in if alive1 && maybe True alive s2Final
            then
              w
                { snake1 = s1Final
                , snake2 = s2Final
                , foodState = nextFood
                , highScore = newHigh
                , rngSeed = nextSeed
                }
            else
              w
                { phase = GameOver
                , snake1 = s1Final
                , snake2 = s2Final
                , foodState = nextFood
                , highScore = newHigh
                , message = msg
                , rngSeed = nextSeed
                }

-- | Grow and score when head reaches food.
--
-- >>> let s = Snake { body = [(2,2), (2,3)], direction = U, pendingGrowth = 0, alive = True, score = 0 }
-- >>> consumeFood s (FoodPresent (2,2) 8)
-- (Snake {body = [(2,2),(2,3)], direction = U, pendingGrowth = 1, alive = True, score = 1},NoFood 20)
consumeFood :: Snake -> FoodState -> (Snake, FoodState)
consumeFood s fs =
  case fs of
    FoodPresent c ttl
      | head (body s) == c ->
          ( s
              { pendingGrowth = pendingGrowth s + 1
              , score = score s + 1
              }
          , NoFood 20
          )
      | otherwise -> (s, FoodPresent c ttl)
    NoFood n -> (s, NoFood n)

-- | Move snake one cell using toroidal wrapping.
--
-- >>> body (moveSnake Snake { body = [(39,0), (38,0)], direction = R, pendingGrowth = 0, alive = True, score = 0 })
-- [(0,0),(39,0)]
moveSnake :: Snake -> Snake
moveSnake s =
  let h = head (body s)
      newHead = wrapCoord (stepCoord (direction s) h)
      extended = newHead : body s
      trimmed = if pendingGrowth s > 0 then extended else initSafe extended
      newGrowth = max 0 (pendingGrowth s - 1)
   in s {body = trimmed, pendingGrowth = newGrowth}

-- | Safe variant of 'init'.
--
-- >>> initSafe ([] :: [Int])
-- []
--
-- >>> initSafe [1,2,3]
-- [1,2]
initSafe :: [a] -> [a]
initSafe [] = []
initSafe xs = init xs

-- | Compute the next coordinate from a direction.
--
-- >>> stepCoord L (2, 5)
-- (1,5)
stepCoord :: Direction -> Coord -> Coord
stepCoord U (x, y) = (x, y - 1)
stepCoord D (x, y) = (x, y + 1)
stepCoord L (x, y) = (x - 1, y)
stepCoord R (x, y) = (x + 1, y)

-- | Wrap coordinates to the board.
--
-- >>> wrapCoord (40, -1)
-- (0,39)
wrapCoord :: Coord -> Coord
wrapCoord (x, y) = (x `mod` gridWidth, y `mod` gridHeight)

-- | Set of occupied coordinates by all active snakes.
--
-- >>> Set.member (6,20) (occupiedCells initialSnake1 Nothing)
-- True
occupiedCells :: Snake -> Maybe Snake -> Set.Set Coord
occupiedCells s1 Nothing = Set.fromList (body s1)
occupiedCells s1 (Just s2) = Set.union (Set.fromList (body s1)) (Set.fromList (body s2))

-- | Food lifecycle tick:
-- countdown visible food TTL, cooldown while empty, then spawn.
--
-- >>> tickFood Set.empty (FoodPresent (1,1) 2) 9
-- (FoodPresent (1,1) 1,9)
--
-- >>> tickFood Set.empty (FoodPresent (1,1) 1) 9
-- (NoFood 20,9)
tickFood :: Set.Set Coord -> FoodState -> Int -> (FoodState, Int)
tickFood occupied fs seed =
  case fs of
    FoodPresent c ttl
      | ttl > 1 -> (FoodPresent c (ttl - 1), seed)
      | otherwise -> (NoFood 20, seed)
    NoFood cooldown
      | cooldown > 1 -> (NoFood (cooldown - 1), seed)
      | otherwise ->
          case randomEmptyCell occupied seed of
            Left seed' -> (NoFood 5, seed')
            Right (pos, seed') -> (FoodPresent pos 120, seed')

-- | Pick an empty cell with bounded retries, then deterministic scan fallback.
--
-- >>> randomEmptyCell (Set.fromList [(x,y) | x <- [0..gridWidth - 1], y <- [0..gridHeight - 1]]) 1
-- Left 1
randomEmptyCell :: Set.Set Coord -> Int -> Either Int (Coord, Int)
randomEmptyCell occupied seed
  | Set.size occupied >= gridWidth * gridHeight = Left seed
  | otherwise = tryPick 0 seed
  where
    tryPick :: Int -> Int -> Either Int (Coord, Int)
    tryPick attempts s
      | attempts >= 600 =
          case firstEmpty occupied of
            Nothing -> Left s
            Just p -> Right (p, s)
      | otherwise =
          let s1 = lcg s
              s2 = lcg s1
              p = (s1 `mod` gridWidth, s2 `mod` gridHeight)
           in if Set.member p occupied
                then tryPick (attempts + 1) s2
                else Right (p, s2)

-- | Deterministic search for the first free coordinate.
--
-- >>> firstEmpty (Set.fromList [(0,0), (0,1)])
-- Just (0,2)
firstEmpty :: Set.Set Coord -> Maybe Coord
firstEmpty occupied =
  goX 0
  where
    goX x
      | x >= gridWidth = Nothing
      | otherwise = goY x 0
    goY x y
      | y >= gridHeight = goX (x + 1)
      | Set.notMember (x, y) occupied = Just (x, y)
      | otherwise = goY x (y + 1)

-- | Linear congruential generator step.
--
-- >>> lcg 1
-- 1103527590
lcg :: Int -> Int
lcg n = (1103515245 * n + 12345) `mod` 2147483647

-- | Mode-specific round outcome resolution.
--
-- >>> detectOutcome Snake { body = [(1,1), (1,2), (1,3)], direction = U, pendingGrowth = 0, alive = True, score = 0 } Nothing
-- (True,True,"")
detectOutcome :: Snake -> Maybe Snake -> (Bool, Bool, String)
detectOutcome s1 Nothing = detectSingleOutcome s1
detectOutcome s1 (Just s2) = detectMultiplayerOutcome s1 s2
