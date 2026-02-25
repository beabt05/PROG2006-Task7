module Input
  ( Action(..)
  , readActions
  ) where

import System.IO (hReady, stdin)
import System.IO.Error (catchIOError)
import Types (Direction (..))

data Action
  = MoveP1 Direction
  | MoveP2 Direction
  | StartSingle
  | StartTwo
  | Restart
  | GoMenu
  | Quit
  deriving (Eq, Show)

readActions :: IO [Action]
readActions = catchIOError (go []) (const (pure [Quit]))
  where
    go acc = do
      ready <- hReady stdin
      if not ready
        then pure (reverse acc)
        else do
          c <- getChar
          case c of
            '\ESC' -> do
              arrow <- readArrow
              case arrow of
                Just d -> go (MoveP2 d : MoveP1 d : acc)
                Nothing -> go acc
            'w' -> go (MoveP1 U : acc)
            'W' -> go (MoveP1 U : acc)
            's' -> go (MoveP1 D : acc)
            'S' -> go (MoveP1 D : acc)
            'a' -> go (MoveP1 L : acc)
            'A' -> go (MoveP1 L : acc)
            'd' -> go (MoveP1 R : acc)
            'D' -> go (MoveP1 R : acc)
            '1' -> go (StartSingle : acc)
            '2' -> go (StartTwo : acc)
            'r' -> go (Restart : acc)
            'R' -> go (Restart : acc)
            'm' -> go (GoMenu : acc)
            'M' -> go (GoMenu : acc)
            'q' -> go (Quit : acc)
            'Q' -> go (Quit : acc)
            _ -> go acc

    readArrow = catchIOError readArrow' (const (pure Nothing))

    readArrow' = do
      hasBracket <- hReady stdin
      if not hasBracket
        then pure Nothing
        else do
          b <- getChar
          if b /= '['
            then pure Nothing
            else do
              hasDir <- hReady stdin
              if not hasDir
                then pure Nothing
                else do
                  d <- getChar
                  pure $ case d of
                    'A' -> Just U
                    'B' -> Just D
                    'C' -> Just R
                    'D' -> Just L
                    _ -> Nothing
