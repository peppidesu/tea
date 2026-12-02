{-# OPTIONS -Wall #-}
{-# LANGUAGE LambdaCase #-}

module Main where
import Control.Monad.State.Lazy (StateT (..))

data Pos = Pos { posOffset, posLine, posCol :: !Int }
  deriving (Eq, Ord, Show)          -- Ord: offset first, which is what we want

startPos :: Pos
startPos = Pos 0 1 1

bump :: Pos -> Pos
bump (Pos o l c) = Pos (o + 1) l (c + 1)

bumpChar :: Char -> Pos -> Pos
bumpChar '\n' (Pos o l _) = Pos (o + 1) (l + 1) 1
bumpChar _    (Pos o l c) = Pos (o + 1) l (c + 1)

data Located a = Located
  { locStart :: !Pos
  , locEnd   :: !Pos
  , locValue :: a
  } deriving (Eq, Show)

at :: Pos -> a -> Located a
at p = Located p (bump p)

class Stream f s where
  -- | One step. Positions travel with the token, so they cannot fall out of sync.
  uncons  :: s -> Maybe (s, f s)
  endPos  :: s -> Pos          -- position just past the last token

instance Stream [Located a] where
  type Tok [Located a] = a
  uncons []       = Nothing
  uncons (t : ts) = Just (t, ts)
  endPos []       = error "lexer must supply the end position"
  endPos ts       = locEnd (last ts)


type Parser s a = StateT [Located s] (Either ()) a

match :: (a -> Maybe b) -> Parser a b
match f = undefined

satisfy :: (a -> Bool) -> Parser a a
satisfy f = match (\x -> if f x then Just x else Nothing)

symbol :: Eq s => s -> Parser s s
symbol = satisfy . (==)

word :: Eq s => [s] -> Parser s [s]
word = mapM symbol



main :: IO ()
main = return ()
