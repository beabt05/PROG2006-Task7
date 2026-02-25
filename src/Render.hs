module Render
  ( renderWorld
  ) where

import qualified Data.Map.Strict as Map
import System.IO (hFlush, stdout)
import Types

renderWorld :: World -> IO ()
renderWorld w = do
  putStr "\ESC[2J\ESC[H"
  case phase w of
    Menu -> renderMenu w
    Running -> renderRunning w
    GameOver -> renderGameOver w
  hFlush stdout

renderMenu :: World -> IO ()
renderMenu w = do
  putStrLn "================ SNAKE ================"
  putStrLn ""
  putStrLn "Controls"
  putStrLn "Single player: WASD or Arrow keys"
  putStrLn "Two player: P1 WASD, P2 Arrow keys"
  putStrLn ""
  putStrLn "Press 1 for Single Player"
  putStrLn "Press 2 for Two Player"
  putStrLn "Press q to quit"
  putStrLn ""
  putStrLn ("High score: " ++ show (highScore w))

renderRunning :: World -> IO ()
renderRunning w = do
  putStrLn $ statusLine w
  putStrLn $ borderLine
  mapM_ putStrLn (renderRows w)
  putStrLn $ borderLine

renderGameOver :: World -> IO ()
renderGameOver w = do
  renderRunning w
  putStrLn ""
  putStrLn (message w)
  putStrLn "Press r to restart, m for menu, q to quit"

-- | HUD text for current mode.
--
-- >>> take 19 (statusLine World { phase = Running, mode = SinglePlayer, snake1 = initialSnake1, snake2 = Nothing, foodState = FoodItems [], highScore = 3, message = "", rngSeed = 0 })
-- "Mode: Single Player"
statusLine :: World -> String
statusLine w =
  case snake2 w of
    Nothing ->
      "Mode: Single Player  Score: " ++ show (score (snake1 w))
        ++ "  High score: " ++ show (highScore w)
    Just s2 ->
      "Mode: Two Player  P1: " ++ show (score (snake1 w))
        ++ "  P2: " ++ show (score s2)
        ++ "  High score: " ++ show (highScore w)

-- | Horizontal border matching current grid width.
--
-- >>> length borderLine
-- 42
borderLine :: String
borderLine = '+' : replicate gridWidth '-' ++ "+"

renderRows :: World -> [String]
--
-- >>> length (renderRows World { phase = Running, mode = SinglePlayer, snake1 = initialSnake1, snake2 = Nothing, foodState = FoodItems [], highScore = 0, message = "", rngSeed = 0 })
-- 40
renderRows w =
  let cells = cellMap w
   in [ '|' : [drawCell (x, y) cells | x <- [0 .. gridWidth - 1]] ++ "|"
      | y <- [0 .. gridHeight - 1]
      ]

-- | Build a layer map where player 2 body/head can overwrite player 1 on conflicts.
--
-- >>> Map.lookup (6,20) (cellMap World { phase = Running, mode = SinglePlayer, snake1 = initialSnake1, snake2 = Nothing, foodState = FoodItems [], highScore = 0, message = "", rngSeed = 0 })
-- Just 'O'
cellMap :: World -> Map.Map Coord Char
cellMap w =
  let base = Map.empty
      withFood =
        case foodState w of
          FoodItems coords -> foldr (\c acc -> Map.insert c '*' acc) base coords
      s1c = body (snake1 w)
      withS1 = placeSnake 'o' 'O' s1c withFood
   in case snake2 w of
        Nothing -> withS1
        Just s2 -> placeSnake 'x' 'X' (body s2) withS1

-- | Place head glyph first, then body glyphs.
--
-- >>> placeSnake 'o' 'O' [] Map.empty
-- fromList []
--
-- >>> Map.lookup (1,1) (placeSnake 'o' 'O' [(1,1),(1,2)] Map.empty)
-- Just 'O'
placeSnake :: Char -> Char -> [Coord] -> Map.Map Coord Char -> Map.Map Coord Char
placeSnake _ _ [] m = m
placeSnake bodyC headC (h:rest) m =
  let withHead = Map.insert h headC m
   in foldr (\c acc -> Map.insert c bodyC acc) withHead rest

-- | Read one cell glyph with blank fallback.
--
-- >>> drawCell (0,0) Map.empty
-- ' '
drawCell :: Coord -> Map.Map Coord Char -> Char
drawCell c m = Map.findWithDefault ' ' c m
