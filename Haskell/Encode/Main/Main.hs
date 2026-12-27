-- |
--
-- Module      :  Main
-- Copyright   :  Otakar Smrz 2005-2026
-- License     :  GPL
--
-- Maintainer  :  https://github.com/otakar-smrz
-- Stability   :  provisional
-- Portability :  portable
--
-- The program @encode-arabic@, which only selects the sub-command to run, and its aliases.


module Main where


import CLI

import Encode.Version

import Options.Applicative

import Control.Monad

import System.Environment


main :: IO ()

main = join (customExecParser (prefs (disambiguate <> showHelpOnEmpty)) (describe (commands <**> helper) copyleft))


-- | Aliases are entry points with some arguments given in advance. Each is an executable
--   in Encode.cabal, which selects its entry point by @-main-is@.

encode, decode :: IO ()

encode = alias ["encode"]

decode = alias ["decode"]


alias :: [String] -> IO ()

alias given = do

    args <- getArgs

    withProgName "encode-arabic" (withArgs (given ++ args) main)


commands :: Parser (IO ())

commands = hsubparser $

    add "encode"    encodeCommand       "Write UTF-8 text in the given encoding"       <>

    add "decode"    decodeCommand       "Read the given encoding and write UTF-8 text" <>

    add "recode"    recodeCommand       "Read the first encoding and write the second" <>

    add "encodings" encodingsCommand    "List the names of the encodings"

    where add name parser text = command name (describe parser text)


describe :: Parser a -> String -> ParserInfo a

describe parser text = info (parser <**> versionOption) (progDesc text)


versionOption :: Parser (a -> a)

versionOption = infoOption ("Encode Arabic " ++ showPretty version ++ "\n" ++ copyleft)

                           (long "version" <> short 'v' <> help "Show the version")


copyleft :: String

copyleft = "Encode Arabic (C) 2026-2005 Otakar Smrz, GNU General Public License, "

           ++ "https://github.com/otakar-smrz/encode-arabic"
