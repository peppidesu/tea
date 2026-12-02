{-# OPTIONS -Wall #-}

module ParserCombinators where

import Control.Monad.State.Lazy (MonadState (get, put), StateT (..))
import Control.Monad.Error.Class
import Control.Exception
import Control.Applicative ((<|>), Alternative (..))
import Control.Monad (MonadPlus)

data Pos = Pos {posOffset, posLine, posCol :: !Int}
  deriving (Eq, Ord, Show) -- Ord: offset first, which is what we want


bump :: Pos -> Pos
bump (Pos o l c) = Pos (o + 1) l (c + 1)

bumpChar :: Char -> Pos -> Pos
bumpChar '\n' (Pos o l _) = Pos (o + 1) (l + 1) 1
bumpChar _ (Pos o l c) = Pos (o + 1) l (c + 1)

newPos :: Pos
newPos = Pos 0 1 1

data Spanned a = Spanned
  { locStart :: !Pos,
    locEnd :: !Pos,
    locValue :: a
  }
  deriving (Eq, Show)

at :: Pos -> a -> Spanned a
at p = Spanned p (bump p)

data ParseError = ParseError
  deriving (Show, Eq)

instance MonadFail (Either ParseError) where
  fail :: String -> Either ParseError a
  fail = const $ Left ParseError

instance Alternative (Either ParseError) where
  empty :: Either ParseError a
  empty = Left ParseError
  (<|>) :: Either ParseError a -> Either ParseError a -> Either ParseError a
  Left _ <|> b = b
  a <|> _ = a

instance MonadPlus (Either ParseError) where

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
  x <- peek
  let w = locValue x
  case f w of
    (Just y) -> do
      _ <- ParserCombinators.take
      return $ Spanned (locStart x) (locEnd x) y
    Nothing -> throwError ParseError

satisfy :: (Char -> Bool) -> Parser Char
satisfy f = match (\x -> if f x then Just x else Nothing)

symbol :: Char -> Parser Char
symbol = satisfy . (==)

word :: String -> Parser String
word [] = do
  undefined
word [x] = do
  Spanned ts te tv <- symbol x
  return $ Spanned ts te [tv]
word (x:xs) = do
  Spanned ts te tv <- symbol x
  Spanned rs re rv <- word xs
  assert (te == rs) $ return $ Spanned ts re (tv:rv)
