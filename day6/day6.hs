import System.Environment (getArgs)
import GHC.Float
import Data.List
import Data.Maybe
import Data.Char
import Debug.Trace (trace)
import Data.Function ((&))

import Data.IntMap (IntMap, (!))
import qualified Data.IntMap as IM

import Data.IntSet (IntSet)
import qualified Data.IntSet as IS

import Data.Set (Set)
import qualified Data.Set as S

import Data.Matrix (Matrix)
import qualified Data.Matrix as Mat

type Node  = Int
type Graph = IntMap IntSet

type Distance = Int

type Requirements = [(Node, (Int, Int))]

(|>) = (&)


t :: Show a => String -> a -> a
t name x = trace (name ++ " =\n" ++ show x ++ "\n") x


splitByDelimeter :: Eq a => a -> [a] -> [[a]]
splitByDelimeter _ [] = [[]]
splitByDelimeter d (x:xs)
    | d == x    = [] : rest
    | otherwise = (x:chunk) : chunks
    where
        rest@(chunk:chunks) = splitByDelimeter d xs


parseLine :: String -> (Int, [Int])
parseLine s = (idNumber, connectedIds) where
    [idStr, rest] = splitByDelimeter '-' s
    idNumber      = read idStr :: Int
    connectedIds  = map read $ splitByDelimeter ',' rest


buildGraphAndReqs :: String -> (Graph, Requirements, Node)
buildGraphAndReqs input = (graph, requirements, read targetStr :: Int) where
    [graphLines, requirementsLines] = splitByDelimeter "#" $ lines input

    initialGraph = IM.fromList [ (n, IS.fromList ns) | (n, ns) <- map parseLine graphLines ]
    graph = foldr reverseConnections initialGraph (IM.keys initialGraph)

    (pointsLines, targetStr) = fromJust $ unsnoc requirementsLines

    requirements = [ (n, (x, y)) | (n, [x,y]) <- map parseLine pointsLines ]

    -- If parent -> child, we need child -> parent
    reverseConnections :: Node -> Graph -> Graph
    reverseConnections parent graph = graph' where
        children = graph ! parent

        graph' = IS.foldr (IM.alter addParentTo) graph children

        addParentTo :: Maybe IntSet -> Maybe IntSet
        addParentTo Nothing   = Just (IS.singleton parent)
        addParentTo (Just cs) = Just (IS.insert parent cs)


findCorners :: Graph -> [Node]
findCorners = IM.keys . IM.filter ((== 2) . IS.size)


findNodesAtDistance :: Graph -> Distance -> Node -> IntSet
findNodesAtDistance g distance node = bfs IS.empty (IS.singleton node) 0 where

    bfs :: IntSet -> IntSet -> Distance -> IntSet
    bfs visited currentLevel currentDistance
        | IS.null currentLevel        = IS.empty
        | currentDistance == distance = currentLevel
        | otherwise                   = bfs visited' nextLevel (currentDistance + 1)
        where
            children :: [IntSet]
            children = map (g !) $ IS.toList currentLevel

            nextLevel :: IntSet
            nextLevel = IS.unions children `IS.difference` visited

            visited' :: IntSet
            visited' = IS.union visited currentLevel


part1 :: Graph -> [Node] -> Int
part1 graph corners = centre where
    n = graph |> IM.size |> int2Double |> sqrt |> floor

    candidateCentres = map (findNodesAtDistance graph (n - 1)) corners
    [centre] = IS.toList $ foldr1 IS.intersection candidateCentres

{-

4--9--2      4--1--3
|  |  |      |  |  |
1--6--5      9--6--8
|  |  |      |  |  |
3--8--7      2--5--7

1 - 11,20
2 - 10,22
3 - 12,20
=>
7 - 12,22

original is square centred at 0,0 - assign corners so that makes sense

1,2,3 - distances from all 4 corners, you can determine their coordinates

affine transformation, abcdef are the unkowns

x1,y1 -> x1',y1'
x2,y2 -> x2',y2'
x3,y3 -> x3',y3'

ax1 + by1 + c = x1'
dx1 + ey1 + f = y1'

ax2 + by2 + c = x2'
dx2 + ey2 + f = y2'

ax3 + by3 + c = x3'
dx3 + ey3 + f = y3'

x1 y1  1  0  0  0   a  =  x1'
 0  0  0 x1 y1  1   b     y1'
x2 y2  1  0  0  0   c     x2'
 0  0  0 x2 y2  1   d     y2'
x3 y3  1  0  0  0   e     x3'
 0  0  0 x3 y3  1   f     y3'

then use it as matrix to transform coordinates of target

a b c  x  =  x'
d e f  y     y'

:)

could split into 2 3x3 equations

x1 y1 1  a  =  x1'
x2 y2 1  b     x2'
x3 y3 1  c     x3'

x1 y1 1  d  =  y1'
x2 y2 1  e     y2'
x3 y3 1  f     y3'

but like... whatever :P

-}

findDistanceToNodes :: Graph -> Node -> [Node] -> IntMap Int
findDistanceToNodes g start ends = bfs IS.empty (IS.singleton start) 0 where

    bfs :: IntSet -> IntSet -> Distance -> IntMap Int
    bfs visited currentLevel currentDistance
        | IS.null currentLevel = IM.empty
        | otherwise            = distanceMap'
        where
            children :: [IntSet]
            children = map (g !) $ IS.toList currentLevel

            nextLevel :: IntSet
            nextLevel = IS.unions children `IS.difference` visited

            visited' :: IntSet
            visited' = IS.union visited currentLevel

            distanceMap :: IntMap Int
            distanceMap = bfs visited' nextLevel (currentDistance + 1)

            found :: [Node]
            found = filter (`IS.member` currentLevel) ends

            distanceMap' :: IntMap Int
            distanceMap' = foldr (\node m -> IM.insert node currentDistance m) distanceMap found


coordinatesDistanceAway :: (Int, Int) -> Distance -> Set (Int, Int)
coordinatesDistanceAway (x, y) d =
    S.fromList [ (x + s1*n, y + s2*(d - n))
                 | n <- [0..d], s1 <- [-1, 1], s2 <- [-1, 1] ]


assignCornersAtOrigin :: Graph -> [Node] -> IntMap (Int, Int)
assignCornersAtOrigin g corners = IM.fromList coordinates where
    n = g |> IM.size |> int2Double |> sqrt |> floor

    (origin:rest) = corners

    -- [(c1, d1), (c2, d2), (c3, d3)] = IM.toList $ findDistanceToNodes g origin rest
    [(c1, d1), (c2, d2), (c3, d3)] = findDistanceToNodes g origin rest |> IM.toList

    coordinates = (origin, (0, 0)) : if d1 == d2 then
                                        [(c1, (0, n-1)), (c2, (n-1, 0)), (c3, (n-1, n-1))]
                                     else if d1 == d3 then
                                        [(c1, (0, n-1)), (c3, (n-1, 0)), (c3, (n-1, n-1))]
                                     else if d2 == d3 then
                                        [(c2, (0, n-1)), (c3, (n-1, 0)), (c1, (n-1, n-1))]
                                     else error "oh dear"


coordinatesGivenCorners :: Graph -> IntMap (Int, Int) -> Node -> (Int, Int)
coordinatesGivenCorners g cornerCoordinates node = xy where
    -- {corner -> dist(node, corner)} 
    distances :: [(Int, Distance)]
    distances = IM.toList $ findDistanceToNodes g node (IM.keys cornerCoordinates)

    -- [xy] = S.toList $ foldr1 S.intersection $ [ coordinatesDistanceAway xy d | (c, d) <- distances,
    --                                             let xy = cornerCoordinates ! c ]

    [xy] = [ coordinatesDistanceAway xy d | (c, d) <- distances, let xy = cornerCoordinates ! c ]
           |> foldr1 S.intersection
           |> S.toList



--              [(Node, (Int, Int))]
part2 :: Graph -> [Node] -> Requirements -> Node -> (Int, Int)
part2 graph corners requirements target = (round tx, round ty) where
    -- Untransformed coordinates of corners, they form a square
    -- {corner -> coordinate of corner}
    cornerCoordinates :: IntMap (Int, Int)
    cornerCoordinates = assignCornersAtOrigin graph corners

    -- sort so nodes are in same order
    reqOriginalCoordinates :: [(Node, (Int, Int))]
    reqOriginalCoordinates = sort [( r, coordinatesGivenCorners graph cornerCoordinates r)
                                                              | (r, _) <- requirements ]

    reqTransformedCoordinates :: [(Node, (Int, Int))]
    reqTransformedCoordinates = sort requirements

    [(x1, y1, x1', y1'),
     (x2, y2, x2', y2'),
     (x3, y3, x3', y3')] = [(x, y, x', y') | ((_, (x,y)) , (_, (x',y'))) <- zip reqOriginalCoordinates reqTransformedCoordinates]

    matA = Mat.fromLists $ map (map int2Double) [
        [x1, y1, 1,  0,  0, 0],
        [ 0,  0, 0, x1, y1, 1],
        [x2, y2, 1,  0,  0, 0],
        [ 0,  0, 0, x2, y2, 1],
        [x3, y3, 1,  0,  0, 0],
        [ 0,  0, 0, x3, y3, 1]
     ]
    
    vecB = Mat.fromList 6 1 $ map int2Double [x1', y1', x2', y2', x3', y3']

    (Right matA_inv) = Mat.inverse matA

    vecA = matA_inv * vecB

    [a, b, c, d, e, f] = Mat.toList vecA

    transformationMatrix = Mat.fromLists [
        [a, b, c],
        [d, e, f]
     ]

    (ox, oy) = coordinatesGivenCorners graph cornerCoordinates target

    targetOriginalVec = Mat.fromList 3 1 $ map int2Double [ox, oy, 1]

    targetTransformedVec = transformationMatrix * targetOriginalVec

    ![tx, ty] = Mat.toList targetTransformedVec
    

getFileName :: [String] -> String
getFileName []                       = "input.txt"
getFileName [""]                     = "input.txt"
getFileName [input]
    | isJust maybeRest && all isDigit rest = "test-input" ++ rest ++ ".txt"
    where
        maybeRest = stripPrefix "test" input
        rest = fromJust maybeRest
getFileName _ = error "bad test input, must be `test<N>`"


imain :: String -> IO ()
imain = mainWithArgs . words


main :: IO ()
main = getArgs >>= mainWithArgs


mainWithArgs :: [String] -> IO ()
mainWithArgs args = do
    let fileName = getFileName args
    input <- readFile fileName
    let (graph, requirements, target) = buildGraphAndReqs input
    let corners = findCorners graph

    let !centre = part1 graph corners
    putStrLn $ "Part 1 - ID of centre = " ++ show centre

    let !(x, y) = part2 graph corners requirements target
    putStrLn $ "Part 2 - coordinates of " ++ show target ++ " = " ++ show x ++ "," ++ show y

    return ()
