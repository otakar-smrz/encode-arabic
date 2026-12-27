-- |
--
-- Module      :  CLI
-- Copyright   :  Otakar Smrz 2005-2016
-- License     :  GPL
--
-- Maintainer  :  otakar-smrz users.sf.net
-- Stability   :  provisional
-- Portability :  portable
--
-- "Encode.Arabic" "Encode.Mapper" "Encode.Unicode"


-- | The programs @encode@ and @decode@. Encode.cabal selects their entry points
--   with @-main-is CLI.encodeMain@ and @-main-is CLI.decodeMain@.

module CLI (encodeMain, decodeMain) where


import Encode
import Encode.Arabic
import Encode.Unicode

import System.Environment
import System.Console.GetOpt
import System.IO

import Data.Char
import Data.List

import Encode.Version


data Opts = DisplayUsage | PrintVersion | LineOriented |

            Prefix String | Suffix String

    deriving (Eq, Ord)


options :: [OptDescr Opts]

options = [ Option ['h'] ["help"]       (NoArg  DisplayUsage)
                                                "show usage information",

            Option ['l'] ["lines"]      (NoArg  LineOriented)
                                                "use line-oriented mode",

            Option ['p'] ["prefix"]     (ReqArg Prefix "text")
                                                "prefix input with text",

            Option ['s'] ["suffix"]     (ReqArg Suffix "text")
                                                "suffix input with text",

            Option ['v'] ["version"]    (NoArg  PrintVersion)
                                                "show program's version" ]


copyleft = unlines ["Encode Arabic (C) 2016-2005 Otakar Smrz",
                    "GNU General Public License http://www.gnu.org/licenses/"]

synopsis program =

           unlines [copyleft,
                    "           http://github.com/otakar-smrz/encode-arabic/",
                    "                           http://encode-arabic.sf.net/",
                    "                             <otakar-smrz users.sf.net>",
                    "",
                    program ++ " [--OPTIONS] [ENCODING]"]


encodeMain, decodeMain :: IO ()

encodeMain = program "encode" (\ c -> encoder c . decode UTF)

decodeMain = program "decode" (\ c -> encode UTF . decoder c)


program :: String -> (Codec -> String -> String) -> IO ()

program name convert = do

            args <- getArgs

            hSetBinaryMode stdin  True
            hSetBinaryMode stdout True

            hSetBuffering stdin  LineBuffering
            hSetBuffering stdout LineBuffering

            let (opts, nons, errs) = getOpt Permute options args

                usage = usageInfo (synopsis name) options

                run whole opts = interact (whole (convert (codec (concat (take 1 nons))) . affix opts))

            if null errs then case (sort . nub) opts of

                DisplayUsage : _    ->  hPutStr stdout usage
                PrintVersion : _    ->  hPutStr stdout (unlines [copyleft,
                                                        unwords ["Encode Arabic",
                                                                 showPretty version]])
                LineOriented : opts ->  run (\ f -> unlines . map f . lines) opts
                opts                ->  run id opts

                         else           hPutStr stderr usage


affix :: [Opts] -> String -> String

affix opts = case opts of   [Prefix p]              ->  (p ++)
                            [Prefix p, Suffix s]    ->  (p ++) . (++ s)
                            [Suffix s]              ->  (++ s)
                            _                       ->  id


-- | How to write and read one encoding, given as a string of its characters or bytes.

data Codec = Codec { encoder :: [UPoint] -> String,
                     decoder :: String -> [UPoint] }


-- | Notations are texts of their own, and are therefore stored in UTF-8.

notation :: Encoding e => e -> Codec

notation e = Codec (encode UTF . decode UCS . encode e) (decode e . encode UCS . decode UTF)


-- | The other encodings map characters to bytes directly.

bytes :: Encoding e => e -> Codec

bytes e = Codec (encode e) (decode e)


-- | Finds an encoding by its name in any letter case. Unknown names mean UTF-8.

codec :: String -> Codec

codec name = maybe (bytes UTF) id (lookup (map toLower name) codecs)


codecs :: [(String, Codec)]

codecs = [  ("arabtex",         notation ArabTeX),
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
