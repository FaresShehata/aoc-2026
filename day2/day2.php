#!/usr/bin/php
<?php

// var_dump($argv);
$instructions = '';
$test = true;

// $matches = [];
if (count($argv) === 2 && preg_match("/test(\d+)/", $argv[1], $matches)) {
    $num = $matches[1];
    $file_name = "test-input$num.txt";

    if (!file_exists($file_name)) die("bad test\n");

    $instructions = file_get_contents("test-input$num.txt");
} elseif (count($argv) == 1) {
    $test = false;
    $instructions = file_get_contents('input.txt');
} else {
    die("bad input\n");
}

$instructions = preg_replace('/\s+/', '', $instructions);

if ($test) {
    print "$instructions\n";
}

$pattern = 'roygbv';
$pattern_length = strlen($pattern);

// $index_of_colour = [];
// for ($i = 0; $i < $pattern_length; $i++) {
//     $index_of_colour[$pattern[$i]] = $i;
// }
$index_of_colour = array_flip(str_split($pattern)); // cool

$instructions_indices = [];
for ($i = 0; $i < strlen($instructions); $i++) {
    $instructions_indices[$i] = $index_of_colour[$instructions[$i]];
}
// $instructions_indices = array_map(
//     function ($c) use ($index_of_colour) {
//         return $index_of_colour[$c];
//     },
//     str_split($instructions)
// );
// stinky

$distance = 0;
$prev_index = 0;

foreach ($instructions_indices as $index) {
    $diff = $index - $prev_index;
    if ($diff <= 0) $diff += $pattern_length;

    $distance += $diff;
    $prev_index = $index;
}

print "Part 1 - distance = $distance\n";

$index_counts = [];
foreach ($instructions_indices as $index) {
    if (!key_exists($index, $index_counts)) $index_counts[$index] = 0;
    $index_counts[$index]++;
}

// print "index_counts =\n";
// print_r($index_counts);

$total = 0;
$penalty = 0;

for ($i = $pattern_length; $i > 0; $i--) {
    $index = $i % $pattern_length;
    if (!key_exists($index, $index_counts)) {
        $penalty += 1;
        continue;
    }

    $count = $index_counts[$index];
    $total += $count * $pattern_length - $penalty;
    
    $penalty = 1;
}

print "Part 2 - max distance = $total\n";
