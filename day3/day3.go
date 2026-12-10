package main

import (
	"bytes"
	"errors"
	"fmt"
	"log"
	"os"
	"regexp"
)

func main() {
    re := regexp.MustCompile(`test(\d+)`)

    var file_name string
    testing := false

    if len(os.Args) == 1 {
        file_name = "input.txt"
    } else if len(os.Args) == 2 {
        matches := re.FindStringSubmatch(os.Args[1])
        if (len(matches) == 0) { log.Fatal("bad test") }

        file_name = "test-input" + matches[1] + ".txt"
        testing = true

        if _, error := os.Stat(file_name); errors.Is(error, os.ErrNotExist) {
            log.Fatal("bad test number")
        }
    } else {
        log.Fatal("bad input")
    }

    input, err := os.ReadFile(file_name)
    if err != nil { log.Fatal(err) }

    forest := bytes.Split(input, []byte("\n"))
    forest = forest[:len(forest) - 1]
    N := len(forest)

    fmt.Println("N =", N)
    if testing {
        for _, line := range forest {
            fmt.Println(string(line))
        }
        fmt.Println("")
    }

    // let's be dumb
    count := 0

    for square_size := 1; square_size <= N; square_size++ {
        for top := range N-square_size {
            for left := range N-square_size {
                bottom := top + square_size
                right := left + square_size
                if forest[top][left]     == '#' &&
                   forest[top][right]    == '#' && 
                   forest[bottom][left]  == '#' &&
                   forest[bottom][right] == '#' {
                    count++
                }
            }
        }
    }

    fmt.Println("Part 1: count =", count)

    // let's be reeeeaaaallly dumb
    slanted_count := 0

    for top_r := range N {
        for top_c := range N {
            for right_r := top_r+1; right_r < N; right_r++ {
                for right_c := top_c+1; right_c < N; right_c++ {
                    bottom_r := right_r + (right_c - top_c)
                    bottom_c := right_c - (right_r - top_r)

                    left_r := top_r + (right_c - top_c)
                    left_c := top_c - (right_r - top_r)

                    bad := false
                    for _, i := range [4]int{bottom_r, bottom_c, left_r, left_c} {
                        if i < 0 || i >= N { bad = true }
                    }

                    if bad { break }

                    if forest[top_r][top_c]       == '#' &&
                       forest[right_r][right_c]   == '#' && 
                       forest[bottom_r][bottom_c] == '#' &&
                       forest[left_r][left_c]     == '#' {
                        slanted_count++
                    }
                }
            }
        }
    }

    fmt.Println("Part 2: count + slanted_count =", count + slanted_count)
}

/*

There's an optimisation in here somewhere to not overcount

N=7

x######    #x#####    ##x####    ###x###    ####x##
#######    ##xxxxx    ###xxxx    ####xxx    #####xx
#######    #######    ###xxxx    ####xxx    #####xx
#######    #######    #######    ####xxx    #####xx
#######    #######    #######    #######    #####xx
#######    #######    #######    #######    #######
#######    #######    #######    #######    #######
0,0  0     0,1  5     0,2  8     0,3  9     0,4  8
    
#######    #######    #######    #######    #######    
x######    #x#####    ##x####    ###x###    ####x##
#######    ##xxxx#    ###xxxx    ####xxx    #####xx
#######    #######    ###xxx#    ####xxx    #####xx
#######    #######    #######    ####xx#    #####xx
#######    #######    #######    #######    #####x#
#######    #######    #######    #######    #######
1,0  0     1,1  4     1,2  7     1,3  8     1,4  7

#######    #######    #######    #######    #######    
#######    #######    #######    #######    #######    
x######    #x#####    ##x####    ###x###    ####x##
#######    ##xxx##    ###xxx#    ####xxx    #####xx
#######    #######    ###xx##    ####xx#    #####xx
#######    #######    #######    ####x##    #####x#
#######    #######    #######    #######    #######
1,0  0     2,1  3     1,3  5     2,3  6     2,4  5


*/
