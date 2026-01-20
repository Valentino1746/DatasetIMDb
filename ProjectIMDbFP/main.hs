{-# LANGUAGE OverloadedStrings #-}

import qualified Data.ByteString.Lazy as BL
import Data.Csv (FromNamedRecord(..), decodeByName, (.:)) 
import qualified Data.Text as T
import Data.Maybe (isJust, fromJust)
import Data.List (sort)
import qualified Data.Vector as V
import Statistics.Sample (stdDev)
import Data.Aeson (encode, object, (.=))
import Text.Read (readMaybe)
import Data.Aeson.Encode.Pretty (encodePretty)

-- Tipos

-- 1. Definir el tipo Movie para representar una película con los campos title (T.Text), year (Maybe Double) y rating (Maybe Double).
data Movie = Movie
  { title  :: T.Text
  , year   :: Maybe Double
  , rating :: Maybe Double
  } deriving Show

-- 2. Definir el tipo Stats para representar las estadísticas con los campos sum, mean, std, median, min y max (todos de tipo Double).
data Stats = Stats
  { sumS    :: Double
  , meanS   :: Double
  , stdS    :: Double
  , medianS :: Double
  , minS    :: Double
  , maxS    :: Double
  } deriving Show


-- CSV instance

-- 3. Implementar la instancia FromNamedRecord para el tipo Movie.
instance FromNamedRecord Movie where
  parseNamedRecord r = do
    title  <- r .: "Series_Title"
    yearStr <- r .: "Released_Year"
    ratingStr <- r .: "IMDB_Rating"
    let yearVal   = readMaybe (T.unpack yearStr) :: Maybe Double
        ratingVal = readMaybe (T.unpack ratingStr) :: Maybe Double
    return $ Movie title yearVal ratingVal


-- FP1

-- 4. Implementar la función computeStats que recibe una lista de Double y devuelve un valor de tipo Stats con las estadísticas calculadas.
computeStats :: [Double] -> Stats
computeStats xs =
  let s      = foldl (+) 0 xs 
      n      = fromIntegral (length xs)
      avg    = s / n
      sorted = sort xs
      mid    = length xs `div` 2
      med    = if odd (length xs)
                then sorted !! mid
                else (sorted !! (mid - 1) + sorted !! mid) / 2
      mn     = foldl min (head xs) xs
      mx     = foldl max (head xs) xs
      sd     = stdDev (V.fromList xs)
  in Stats s avg sd med mn mx



-- FP2

-- 5. Implementar la función transformText que recibe un T.Text, un entero l y un carácter pad, y devuelve un T.Text transformado según las especificaciones.
transformText :: T.Text -> Int -> Char -> T.Text
transformText txt l pad =
  let t1 = T.toUpper txt
      t2 = T.strip t1
      t3 = T.unwords (T.words t2)
  in if T.length t3 > l
      then T.take l t3
      else T.justifyLeft l pad t3


-- MAIN

-- 6. Implementar la función main que realiza las operaciones descritas en el enunciado.
main :: IO ()
main = do
  csvData <- BL.readFile "imdb.csv"
-- 7. Leer y decodificar el archivo CSV utilizando decodeByName.
  case decodeByName csvData of
    Left err -> putStrLn err
    Right (_, movies) -> do
-- 8. Filtrar las filas válidas y calcular las estadísticas.
      let records = V.toList movies

      let validRecords =
            filter
              (\m -> isJust (year m)
                  && isJust (rating m)
                  && not (T.null (T.strip (title m)))
              )
              records
-- 9. Imprimir en consola el total de filas, filas válidas y filas descartadas.
      putStrLn $ "Total de filas: " ++ show (length records)
      putStrLn $ "Filas válidas: " ++ show (length validRecords)
      putStrLn $ "Filas descartadas: " ++ show (length records - length validRecords)
-- 10. Calcular las estadísticas para los campos year y rating.
      let years   = map (fromJust . year) validRecords
      let ratings = map (fromJust . rating) validRecords
      let titles  = map title validRecords

      let statsYears   = computeStats years
      let statsRatings = computeStats ratings

      let l = 25
      let padChar = '_'
      let titlesTransformed = map (\t -> transformText t l padChar) titles

-- 11. Crear un objeto JSON con los resultados y escribirlo en results.json.
      let examples =
            take 7 $
              zipWith
                (\o t -> object ["original" .= o, "transformed" .= t])
                titles
                titlesTransformed

      let result =
            object
              [ "NUM1" .= show statsYears
              , "NUM2" .= show statsRatings
              , "L" .= l
              , "PAD_CHAR" .= [padChar]
              , "examples" .= examples
              ]

      BL.writeFile "results.json" (encodePretty result)
