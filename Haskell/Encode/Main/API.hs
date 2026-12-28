{-# LANGUAGE DataKinds, TypeOperators, OverloadedStrings #-}

-- |
--
-- Module      :  API
-- Copyright   :  Otakar Smrz 2005-2026
-- License     :  GPL
--
-- Maintainer  :  https://github.com/otakar-smrz
-- Stability   :  provisional
-- Portability :  portable
--
-- The commands of "CLI" as a web service, written twice for comparison: with Servant and with Scotty.
--
-- > encode-arabic-server --port 3000
--
-- > curl 'http://127.0.0.1:3000/servant/api/v1/recode/tex/tim?text=kitAbuN'
-- > curl 'http://127.0.0.1:3000/scotty/api/v1/recode/tex/tim?text=kitAbuN'


module API (main) where


import CLI

import qualified Options.Applicative as Options

import Servant
import qualified Web.Scotty as Scotty

import Network.HTTP.Types
import Network.Wai
import Network.Wai.Handler.Warp

import Data.Aeson

import Data.Text (Text, pack, unpack)
import Data.Text.Encoding
import Data.Text.Encoding.Error

import qualified Data.ByteString.Char8 as Bytes

import Control.Exception
import Control.Monad
import Control.Monad.IO.Class

import Data.Bifunctor
import Data.Maybe
import Data.String

import System.Timeout


-- | Both variants run in one server, each under its own prefix.

main :: IO ()

main = join (Options.execParser (Options.info (Options.helper <*> (serve' <$> host <*> port)) mempty))

    where serve' h p = scotty >>= runSettings (setHost (fromString h) (setPort p defaultSettings)) . variants

          host = Options.strOption          (Options.long "host" <> Options.value "127.0.0.1" <> Options.showDefault)

          port = Options.option Options.auto (Options.long "port" <> Options.value 3000        <> Options.showDefault)


variants :: Application -> Application

variants scottish request respond = case pathInfo request of

    "servant" : path    ->  servant request { pathInfo = path } respond

    "scotty"  : path    ->  scottish request { pathInfo = path } respond

    _                   ->  respond (failure status404 "Not found")


-- * The part independent of the framework


-- | The text to convert and the options, which are those of the command line.

data Input = Input { text :: Text, byLines :: Bool, prefix, suffix :: Maybe Text }


-- | Convert the text, or explain why it is not possible. The errors of the library are caught, and so
--   is a conversion that would take too long.

convert :: Codec -> Codec -> Input -> IO (Either Text Text)

convert c d input = case mapM (load c) [fromMaybe "" (prefix input), fromMaybe "" (suffix input), text input] of

    Just [before, after, given] -> do

        result <- try (timeout 10000000 (evaluate (store d (apply (byLines input) before after recode given))))

        return (case result of

                    Right (Just output) ->  Right output
                    Right Nothing       ->  Left "The conversion takes too long"
                    Left problem        ->  Left (pack (reason problem)))

    _                           -> return (Left "Characters above U+00FF do not stand for bytes")

    where recode = encoder d . decoder c

          reason problem = unwords (take 1 (lines (displayException (problem :: SomeException))))


-- | JSON contains characters only. If an encoding is 'binary', like @cp1256@, each character from
--   U+0000 to U+00FF stands for one byte.

load :: Codec -> Text -> Maybe String

load c x | not (binary c)                   = Just (Bytes.unpack (encodeUtf8 x))
         | all (<= '\255') (unpack x)       = Just (unpack x)
         | otherwise                        = Nothing


store :: Codec -> String -> Text

store c x | binary c    = pack x
          | otherwise   = decodeUtf8With lenientDecode (Bytes.pack x)


utf8 :: Codec

utf8 = either error id (findCodec "utf-8")


-- | Every response repeats its status and has either a result or a reason.

success :: ToJSON a => a -> Value

success x = object ["status" .= (200 :: Int), "result" .= x]


problem :: Status -> Text -> Value

problem s x = object ["status" .= statusCode s, "reason" .= x]


failure :: Status -> Text -> Response

failure s = responseLBS s [(hContentType, "application/json;charset=utf-8")] . Data.Aeson.encode . problem s


overview :: Value

overview = object ["api/v1" .= object [

    "encodings"             .= ("List the names of the encodings"                               :: Text),
    "encode/:to?text="      .= ("Write text in the given encoding"                              :: Text),
    "decode/:from?text="    .= ("Read the given encoding"                                       :: Text),
    "recode/:from/:to?text=".= ("Read the first encoding and write the second"                  :: Text),
    "options"               .= ("&lines to convert line by line, &prefix= and &suffix= of text" :: Text) ]]


-- * Servant: the interface is a type, and the handlers are functions that must agree with it


type Routes = "api" :> "v1" :> (    Get '[JSON] Value

                            :<|>    "encodings" :> Get '[JSON] Value

                            :<|>    "encode" :> Capture "to" Codec                             :> Convert

                            :<|>    "decode" :> Capture "from" Codec                           :> Convert

                            :<|>    "recode" :> Capture "from" Codec :> Capture "to" Codec     :> Convert )


type Convert = QueryParam' '[Required, Strict] "text" Text

            :> QueryFlag "lines" :> QueryParam "prefix" Text :> QueryParam "suffix" Text

            :> Get '[JSON] Value


instance FromHttpApiData Codec where

    parseUrlPiece = first pack . findCodec . unpack


servant :: Application

servant = serveWithContext (Proxy :: Proxy Routes) (errors :. EmptyContext) handlers

    where handlers = return overview

                :<|> return (success (map fst codecs))

                :<|> answer utf8

                :<|> (`answer` utf8)

                :<|> answer

          answer c d x l p s = liftIO (convert c d (Input x l p s)) >>= either (throwError . bad) (return . success)

          bad = respond status400

          respond s x = ServerError (statusCode s) "" (Data.Aeson.encode (problem s x))
                                    [(hContentType, "application/json;charset=utf-8")]

          errors = defaultErrorFormatters { urlParseErrorFormatter = \ _ _ -> bad . pack,
                                            notFoundErrorFormatter = \ _ -> respond status404 "Not found" }


-- * Scotty: the interface is a sequence of routes with their actions, as in Express or Flask


scotty :: IO Application

scotty = Scotty.scottyApp $ do

    Scotty.get "/api/v1" $ Scotty.json overview

    Scotty.get "/api/v1/encodings" $ Scotty.json (success (map fst codecs))

    Scotty.get "/api/v1/encode/:to" $ do

        to <- codec "to"
        answer utf8 to

    Scotty.get "/api/v1/decode/:from" $ do

        from <- codec "from"
        answer from utf8

    Scotty.get "/api/v1/recode/:from/:to" $ do

        from <- codec "from"
        to <- codec "to"
        answer from to

    Scotty.notFound $ Scotty.json (problem status404 "Not found")

    where codec name = Scotty.param name >>= either (bad . pack) return . findCodec

          answer c d = do

            given <- query "text" >>= maybe (bad "Query parameter text is required") return

            input <- Input given <$> (isJust <$> query "lines") <*> query "prefix" <*> query "suffix"

            liftIO (convert c d input) >>= either bad (Scotty.json . success)

          query name = fmap (fromMaybe "") . lookup name . queryToQueryText . queryString <$> Scotty.request

          bad reason = Scotty.status status400 >> Scotty.json (problem status400 reason) >> Scotty.finish
