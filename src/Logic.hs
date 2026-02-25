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
-- >>> direction (snake1 (turnSnake1 U World { phase = Running, mode = SinglePlayer, snake1 = initialSnake1, snake2 = Nothing, foodState = FoodItems [], highScore = 0, message = "", rngSeed = 1 }))
-- U
turnSnake1 :: Direction -> World -> World
turnSnake1 d w = w {snake1 = turnSnake d (snake1 w)}

-- | Turn player 2 snake if present and if the direction is not directly opposite.
--
-- >>> let w = World { phase = Running, mode = TwoPlayer, snake1 = initialSnake1, snake2 = Just initialSnake2, foodState = FoodItems [], highScore = 0, message = "", rngSeed = 1 }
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
          FoodItems foods = foodState w
          head1 = head (body moved1)
          head2 = fmap (head . body) moved2
          ate1 = head1 `elem` foods
          ate2 = maybe False (`elem` foods) head2
          afterFood1 = applyFoodReward ate1 moved1
          afterFood2 = fmap (applyFoodReward ate2) moved2
          eatenThisTick =
            Set.fromList $
              [head1 | ate1] ++ maybe [] (\h -> [h | ate2]) head2
          remainingFoods = filter (`Set.notMember` eatenThisTick) foods
          (alive1, alive2, msg) = detectOutcome afterFood1 afterFood2
          s1Final = afterFood1 {alive = alive1}
          s2Final = fmap (\s -> s {alive = alive2}) afterFood2
          occupied = occupiedCells s1Final s2Final
          (nextFoods, nextSeed) = tickFood occupied remainingFoods (rngSeed w)
          newHigh = maximum (highScore w : score s1Final : maybe [] (pure . score) s2Final)
       in if alive1 && maybe True alive s2Final
            then
              w
                { snake1 = s1Final
                , snake2 = s2Final
                , foodState = FoodItems nextFoods
                , highScore = newHigh
                , rngSeed = nextSeed
                }
            else
              w
                { phase = GameOver
                , snake1 = s1Final
                , snake2 = s2Final
                , foodState = FoodItems nextFoods
                , highScore = newHigh
                , message = msg
                , rngSeed = nextSeed
                }

-- | Grow and score if food was eaten this tick.
--
-- >>> let s = Snake { body = [(2,2), (2,3)], direction = U, pendingGrowth = 0, alive = True, score = 0 }
-- >>> applyFoodReward True s
-- Snake {body = [(2,2),(2,3)], direction = U, pendingGrowth = 1, alive = True, score = 1}
applyFoodReward :: Bool -> Snake -> Snake
applyFoodReward ate s
  | ate =
      s
        { pendingGrowth = pendingGrowth s + 1
        , score = score s + 1
        }
  | otherwise = s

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

-- | Keep up to five food items on the board, constrained by empty cells.
--
-- >>> fst (tickFood Set.empty [] 9)
-- [(27,9),(29,11),(4,10),(35,7),(6,16)]
--
-- >>> fst (tickFood (Set.fromList [(x, y) | x <- [0 .. gridWidth - 1], y <- [0 .. gridHeight - 1]]) [] 9)
-- []
tickFood :: Set.Set Coord -> [Coord] -> Int -> ([Coord], Int)
tickFood occupied foods seed =
  refillFoods occupied sanitizedFoods seed
  where
    sanitizedFoods = uniquePreservingOrder (filter (`Set.notMember` occupied) foods)

-- | Keep adding food until the target is met or no empty cell exists.
refillFoods :: Set.Set Coord -> [Coord] -> Int -> ([Coord], Int)
refillFoods occupied foods seed =
  go foods (Set.union occupied (Set.fromList foods)) seed
  where
    maxFood = min 5 (gridWidth * gridHeight - Set.size occupied)

    go :: [Coord] -> Set.Set Coord -> Int -> ([Coord], Int)
    go current blocked s
      | length current >= maxFood = (current, s)
      | otherwise =
          case randomEmptyCell blocked s of
            Left s' -> (current, s')
            Right (pos, s') -> go (current ++ [pos]) (Set.insert pos blocked) s'

-- | Remove duplicates from left to right while preserving order.
uniquePreservingOrder :: [Coord] -> [Coord]
uniquePreservingOrder = go Set.empty
  where
    go _ [] = []
    go seen (x:xs)
      | Set.member x seen = go seen xs
      | otherwise = x : go (Set.insert x seen) xs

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
