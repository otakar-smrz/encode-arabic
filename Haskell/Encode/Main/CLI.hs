-- |
--
-- Module      :  CLI
-- Copyright   :  Otakar Smrz 2005-2026
-- License     :  GPL
--
-- Maintainer  :  https://github.com/otakar-smrz
-- Stability   :  provisional
-- Portability :  portable
--
-- The sub-commands that recode standard input to standard output.
--
-- "Encode.Arabic" "Encode.Mapper" "Encode.Unicode"


module CLI (

        encodeCommand, decodeCommand, recodeCommand, encodingsCommand,

        -- * Also used by "API"

        Codec (..), codecs, findCodec, apply

    ) where


import Encode
import Encode.Arabic
import Encode.Unicode

import Options.Applicative

import System.IO

import Data.Char


-- | Each command is a parser of its arguments, which results in the action to run.

encodeCommand, decodeCommand, recodeCommand, encodingsCommand :: Parser (IO ())

encodeCommand = filterInput <*> (from <$> encoding)

    where from c = encoder c . decode UTF


decodeCommand = filterInput <*> (into <$> encoding)

    where into c = encode UTF . decoder c


recodeCommand = filterInput <*> (both <$> encoding <*> encoding)

    where both c d = encoder d . decoder c


encodingsCommand = pure (mapM_ (putStrLn . fst) codecs)


encoding :: Parser Codec

encoding = argument (eitherReader findCodec) (metavar "ENCODING" <> value unicode <> completeWith (map fst codecs))


findCodec :: String -> Either String Codec

findCodec name = maybe (Left unknown) Right (lookup (map toLower name) codecs)

    where unknown = "unknown encoding '" ++ name ++ "', see: encode-arabic encodings"


-- | The options shared by the conversions, and what they do with the conversion function.

filterInput :: Parser ((String -> String) -> IO ())

filterInput = run

    <$> switch    (long "lines"  <> short 'l' <> help "use line-oriented mode")

    <*> strOption (long "prefix" <> short 'p' <> help "prefix input with text" <> metavar "text" <> value "")

    <*> strOption (long "suffix" <> short 's' <> help "suffix input with text" <> metavar "text" <> value "")

    where run byLines prefix suffix recode = do

            hSetBinaryMode stdin  True
            hSetBinaryMode stdout True

            hSetBuffering stdin  LineBuffering
            hSetBuffering stdout LineBuffering

            interact (apply byLines prefix suffix recode)


-- | Convert the text as a whole or line by line, with the prefix and the suffix around it.

apply :: Bool -> String -> String -> (String -> String) -> String -> String

apply byLines prefix suffix recode

    | byLines   = unlines . map whole . lines
    | otherwise = whole

    where whole = recode . (prefix ++) . (++ suffix)


-- | How to write and read one encoding, given as a string of its characters or bytes.

data Codec = Codec { encoder :: [UPoint] -> String,
                     decoder :: String -> [UPoint],
                     binary  :: Bool }                  -- ^ whether the string is other than UTF-8


-- | Notations are texts of their own, and are therefore stored in UTF-8.

notation :: Encoding e => e -> Codec

notation e = Codec (encode UTF . decode UCS . encode e) (decode e . encode UCS . decode UTF) False


-- | The other encodings map characters to bytes directly.

bytes :: Encoding e => e -> Codec

bytes e = Codec (encode e) (decode e) True


unicode :: Codec

unicode = (bytes UTF) { binary = False }


-- | The encodings by their names, which are accepted in any letter case.

codecs :: [(String, Codec)]

codecs = [  ("utf-8",           unicode),
            ("utf8",            unicode),
            ("utf",             unicode),

            ("arabtex",         notation ArabTeX),
            ("lagally",         notation Lagally),
            ("tex",             notation TeX),

            ("zdmg",            notation ZDMG),
            ("arabtex_zdmg",    notation ArabTeX_ZDMG),
            ("arabtex-zdmg",    notation ArabTeX_ZDMG),

            ("buckwalter",      notation Buckwalter),
            ("tim",             notation Tim),

            ("parkinson",       notation Parkinson),
            ("dil",             notation Dil),

            ("habash",          notation Habash),
            ("soudi",           notation Soudi),
            ("hsb",             notation HSB),

            ("winarabic",       bytes WinArabic),
            ("cp1256",          bytes CP1256),
            ("windows_1256",    bytes Windows_1256),
            ("windows-1256",    bytes Windows_1256),

            ("isoarabic",       bytes ISOArabic),
            ("iso_8859_6",      bytes ISO_8859_6),
            ("iso-8859-6",      bytes ISO_8859_6),

            ("macarabic",       bytes MacArabic),

            ("macfarsi",        bytes MacFarsi),

            ("dosarabic",       bytes DOSArabic),
            ("cp864",           bytes CP864),

            ("dosfarsi",        bytes DOSFarsi),
            ("cp1006",          bytes CP1006),

            ("asmo449",         bytes ASMO449),

            ("isiri3342",       bytes ISIRI3342) ]
