{-# OPTIONS -Wall #-}

module Main where

import Control.Monad.State.Lazy (MonadState (get, put), StateT (..))

data Pos = Pos {posOffset, posLine, posCol :: !Int}
  deriving (Eq, Ord, Show) -- Ord: offset first, which is what we want

bump :: Pos -> Pos
bump (Pos o l c) = Pos (o + 1) l (c + 1)

bumpChar :: Char -> Pos -> Pos
bumpChar '\n' (Pos o l _) = Pos (o + 1) (l + 1) 1
bumpChar _ (Pos o l c) = Pos (o + 1) l (c + 1)

data Spanned a = Spanned
  { locStart :: !Pos,
    locEnd :: !Pos,
    locValue :: a
  }
  deriving (Eq, Show)

at :: Pos -> a -> Spanned a
at p = Spanned p (bump p)

data ParseError = ParseError
  deriving (Show)

type Parser a = StateT (Pos, String) (Either ParseError) (Spanned a)

peek :: Parser Char
peek = do
  (p, x : _) <- get
  return $ at p x

take :: Parser Char
take = do
  (p, x : xs) <- get
  put (bumpChar x p, xs)
  return $ at p x

match :: (Char -> Maybe a) -> Parser a
match f = do
  (p, x) <- peek
  f x

satisfy :: (Char -> Bool) -> Parser Char
satisfy f = match (\x -> if f x then Just x else Nothing)

symbol :: Char -> Parser Char
symbol = satisfy . (==)

word :: String -> Parser String
word =  

main :: IO ()
main = return ()
