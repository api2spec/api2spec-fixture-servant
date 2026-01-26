module Main (main) where

import Test.Hspec
import qualified ApiSpec

main :: IO ()
main = hspec ApiSpec.spec
