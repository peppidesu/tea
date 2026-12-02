import Test.Tasty
import Test.Tasty.HUnit
import Control.Monad.State (StateT(runStateT))

import ParserCombinators
import Control.Applicative


main :: IO ()
main = defaultMain tests

tests :: TestTree
tests = testGroup "Tests" [combinators]

combinators :: TestTree
combinators = testGroup "Parser Combinators" [symbolProps, wordProps, altProps]

symbolProps :: TestTree
symbolProps = testGroup "Symbol" [
  ptest "Parse if symbol correct" (symbol 'h') "hi" (Right (Spanned (Pos 0 1 1) (Pos 1 1 2) 'h',(Pos 1 1 2,"i"))),
  ptest "Don't parse if symbol wrong" (symbol 'h') "bye" (Left ParseError),
  ptest "Don't parse if string empty" (symbol 'h') "" (Left ParseError),
  ptest "Don't parse if symbol later in string" (symbol 'h') " hi" (Left ParseError),
  ptest "Parse emoji correctly" (symbol '🎉') "🎉 🎉" (Right (Spanned (Pos 0 1 1) (Pos 1 1 2) '🎉',(Pos 1 1 2," 🎉"))),
  ptest "Parse at end of string" (symbol 'h') "h" (Right (Spanned (Pos 0 1 1) (Pos 1 1 2) 'h',(Pos 1 1 2,"")))
  ]

wordProps :: TestTree
wordProps = testGroup "Word" [
  ptest "Parse if starts with word" (word "hi") "hiya" (Right (Spanned (Pos 0 1 1) (Pos 2 1 3) "hi",(Pos 2 1 3, "ya"))),
  ptest "Don't parse if not starts with word" (word "hi") "hawowa" (Left ParseError),
  ptest "Parse at end of input" (word "hi") "hi" (Right (Spanned (Pos 0 1 1) (Pos 2 1 3) "hi",(Pos 2 1 3, "")))
  ]

altProps :: TestTree
altProps = testGroup "Alternative" [
  ptest "Parse left if possible" (word "hi" <|> word "h") "hiya" (Right (Spanned (Pos 0 1 1) (Pos 2 1 3) "hi", (Pos 2 1 3, "ya"))),
  ptest "Parse right if left not possible" (word "hi" <|> word "h") "hello" (Right (Spanned (Pos 0 1 1) (Pos 1 1 2) "h", (Pos 1 1 2, "ello"))),
  ptest "Parse neither if not possible" (word "hi" <|> word "h") "bye" (Left ParseError)
  ]

ptest :: (Eq (m (a, (Pos, b))), Show (m (a, (Pos, b)))) => TestName -> StateT (Pos, b) m a -> b -> m (a, (Pos, b)) -> TestTree
ptest name parser input correct = testCase name $ runStateT parser (newPos, input) @?= correct
