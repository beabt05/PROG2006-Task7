module Main where

import Control.Concurrent (threadDelay)
import Control.Monad (foldM)
import Input
import Logic
import Render
import State
import System.Exit (exitSuccess)
import System.IO
  ( BufferMode (NoBuffering)
  , hSetBuffering
  , hSetEcho
  , stdin
  )
import Types

-- | Top-level game setup and loop orchestration.
main :: IO ()
main = do
  hSetBuffering stdin NoBuffering
  hSetEcho stdin False
  loop (newWorld 1337)

loop :: World -> IO ()
loop world = do
  renderWorld world
  actions <- readActions
  if Quit `elem` actions
    then do
      putStrLn "Bye!"
      exitSuccess
    else do
      worldAfterInput <- foldM applyAction world actions
      let worldNext = if phase worldAfterInput == Running then stepWorld worldAfterInput else worldAfterInput
      threadDelay tickMicros
      loop worldNext

applyAction :: World -> Action -> IO World
applyAction w a =
  case a of
    MoveP1 d ->
      pure $ case phase w of
        Running -> turnSnake1 d w
        _ -> w
    MoveP2 d ->
      pure $ case (phase w, mode w) of
        (Running, TwoPlayer) -> turnSnake2 d w
        _ -> w
    StartSingle ->
      pure $ if phase w == Menu then setMode SinglePlayer w else w
    StartTwo ->
      pure $ if phase w == Menu then setMode TwoPlayer w else w
    Restart ->
      pure $ if phase w == GameOver then restartWithMode w else w
    GoMenu ->
      pure $ w {phase = Menu, message = menuMessage}
    Quit -> pure w
