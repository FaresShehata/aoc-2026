import System.Environment (getArgs)
import Data.List
import Data.Maybe
import Data.Char
import Debug.Trace

import Data.IntMap (IntMap, (!))
import qualified Data.IntMap as M

import Data.IntSet (IntSet(..))
import qualified Data.IntSet as S

import Data.Sequence (Seq(..), (|>), (><))
import qualified Data.Sequence as Q

type Node = Int
type Graph = IntMap IntSet

type Distance = Int

type Requirements = [(Node, (Int, Int))]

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
buildGraphAndReqs input = (graph, requirements, read target :: Int) where
    ls = lines input
    [graphLines, requirementsLines] = splitByDelimeter "#" ls

    initialGraph = M.fromList [(n, S.fromList ns) | (n, ns) <- map parseLine graphLines]
    graph = foldr reverseConnections initialGraph (M.keys initialGraph)

    (points, target) = fromJust $ unsnoc requirementsLines

    requirements = [(n, (x, y)) | (n, [x,y]) <- map parseLine points]

    -- If parent -> child, we need child -> parent
    reverseConnections :: Node -> Graph -> Graph
    reverseConnections parent graph = graph' where
        children = graph ! parent
        graph' = S.foldr (M.alter addParentTo) graph children

        addParentTo :: Maybe IntSet -> Maybe IntSet
        addParentTo Nothing = Just (S.singleton parent)
        addParentTo (Just cs) = Just (S.insert parent cs)


findCorners :: Graph -> [Node]
findCorners = M.keys . M.filter ((== 2) . S.size)


findNodesAtDistance :: Graph -> Distance -> Node -> IntSet
findNodesAtDistance g distance index = bfs S.empty (S.singleton index) 0 where

    bfs :: IntSet -> IntSet -> Distance -> IntSet
    bfs visited currentLevel currentDistance
        | S.null currentLevel         = S.empty
        | currentDistance == distance = currentLevel
        | otherwise                   = bfs visited' nextLevel (currentDistance + 1)
        where
            children :: [IntSet]
            children = map (g !) $ S.toList currentLevel

            nextLevel :: IntSet
            nextLevel = S.filter (`S.notMember` visited) (S.unions children)

            visited' :: IntSet
            visited' = S.union visited currentLevel


part1 :: Graph -> Int
part1 graph = centre where
    corners = findCorners graph

    nn = M.size graph
    n = floor $ sqrt $ fromIntegral nn

    candidateCentres = map (findNodesAtDistance graph (n - 1)) corners
    [centre] = S.toList $ foldr1 S.intersection candidateCentres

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


x1 y1 d1
x2 y2 d3
x3 y3 d3
x y

dist((a,b), (c,d)) = |a-c| + |b-d)

|x-x1| + |y-y1| = d1
+ +
x - x1 + y-y1 = d1
x + y = d1+x1+y1

+ -
x - x1 + y1 - y = d1
x - y = d1 + x1 - y1

- +
x1 - x + y - y1 = d1
-x + y = d1 - x1 + y1

- -
x1 - x + y1 - y = d1
-x - y = d1 - x1 - y1

s1*x + s2*y = d1 + s1*x1 * s2*y1
s3*x + s4*y = d2 + s3*x2 * s4*y3

|x-x2| + |y-y2| = d2

all combinations of abs for first 2, check consistency with original equations

|x-x3| + |y-y3| = d3

a1 a2  x  =  b1
a3 a4  y     b2

A^-1 = 1/detA * cofactors.T

detA = (a1*a4 - a2*a3)

minors = a4 a3
         a2 a1

cof    = a4 -a3
        -a2  a1

cof.T  = a4 -a2
        -a3  a1

A^-1 b = (a4*b1 - a2*b2)/detA
        (-a3*b1 + a1*b2)/detA

-----------------------------------------------


s1*x + s2*y = d1 + s1*x1 * s2*y1
s3*x + s4*y = d2 + s3*x2 * s4*y3
s5*x + s6*y = d2 + s5*x3 * s6*y6


-}

solve2x2 :: (Int, Int, Int, Int) -> (Int, Int) -> Maybe (Double, Double)
solve2x2 (a1, a2, a3, a4) (b1, b2)
    | detA == 0 = Nothing
    | otherwise = Just ((fromIntegral c1) / detA_f, (fromIntegral c2) / detA_f)
    where
        detA = a1*a4 - a2*a3
        detA_f = fromIntegral detA

        c1 = a4*b1 - a2*b2
        c2 = -a3*b1 + a1*b2


findDistanceToNodes :: Graph -> Node -> [Node] -> IntMap Int
findDistanceToNodes g start ends = bfs S.empty (S.singleton start) 0 where

    bfs :: IntSet -> IntSet -> Distance -> IntMap Int
    bfs visited currentLevel currentDistance
        | S.null currentLevel = M.empty
        | otherwise           = distanceMap'
        where
            children :: [IntSet]
            children = map (g !) $ S.toList currentLevel

            nextLevel :: IntSet
            nextLevel = S.filter (`S.notMember` visited) (S.unions children)

            visited' :: IntSet
            visited' = S.union visited currentLevel

            distanceMap :: IntMap Int
            distanceMap = bfs visited' nextLevel (currentDistance + 1)

            found :: [Node]
            found = filter (`S.member` currentLevel) ends

            distanceMap' :: IntMap Int
            distanceMap' = foldr (\index m -> M.insert index currentDistance m) distanceMap found


--              [(Node, (Int, Int))]
part2 :: Graph -> Requirements -> Node -> (Int, Int)
part2 graph requirements target = xy where
    distances :: IntMap Int
    distances = findDistanceToNodes graph target $ map fst requirements

    [(x1,y1,d1), (x2,y2,d2), (x3,y3,d3)]
        = [(x, y, d) | (n, (x, y)) <- requirements, let d = distances ! n]
    
    {-
    s1*x + s2*y = d1 + s1*x1 * s2*y1
    s3*x + s4*y = d2 + s3*x2 * s4*y3

    A = s1 s2   b = d1 + s1*x1 * s2*y1
        s3 s4       d2 + s3*x2 * s4*y2
    -}

    combinations = [((s1, s2, s3, s4), (d1 + s1*x1 + s2*y1, d2 + s3*x2 + s4*y2)) 
                    | s1 <- [-1, 1], s2 <- [-1, 1], s3 <- [-1, 1], s4 <- [-1, 1]]
    
    solutions :: [(Int, Int)]
    solutions = map (\(a,b) -> (round a, round b)) $ mapMaybe (uncurry solve2x2) combinations

    {-
    |x-x1| + |y-y1| = d1
    |x-x2| + |y-y2| = d2
    |x-x3| + |y-y3| = d3
    -}

    isConsistent (x, y) = 
        abs (x - x1) + abs (y - y1) == d1 &&
        abs (x - x2) + abs (y - y2) == d2 &&
        abs (x - x3) + abs (y - y3) == d3

    [xy] = filter isConsistent $ trace ("solutions = " ++ show solutions) solutions


determineFileName :: [String] -> String
determineFileName []                       = "input.txt"
determineFileName [""]                     = "input.txt"
determineFileName [input]
    | isJust maybeRest && all isDigit rest = "test-input" ++ rest ++ ".txt"
    where
        maybeRest = stripPrefix "test" input
        rest = fromJust maybeRest
determineFileName _ = error "bad test input, must be `test<N>`"


imain :: String -> IO ()
imain = mainWithArgs . words


main :: IO ()
main = getArgs >>= mainWithArgs


mainWithArgs :: [String] -> IO ()
mainWithArgs args = do
    let fileName = determineFileName args
    input <- readFile fileName
    let (graph, requirements, target) = buildGraphAndReqs input

    let !centre = part1 graph
    putStrLn $ "Part 1 - ID of centre = " ++ show centre

    let !xy = part2 graph requirements target
    putStrLn $ "Part 2 - coordinates of " ++ show target ++ " = " ++ show xy

    return ()
