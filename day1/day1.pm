#!/usr/bin/perl -w
use strict;
use warnings;
use Data::Dumper qw(Dumper);

# print Dumper \@ARGV;

if (scalar @ARGV == 1 && $ARGV[0] eq 'test') {
    open( FILE, '<', 'test-input.txt' ) or die $!;
} elsif (scalar @ARGV == 0) {
    open( FILE, '<', 'input.txt' ) or die $!;
} else {
    die "either provide 'test' or no input";
}

my %counts = ();

while (my $line = <FILE>) {
    my $id = int($line);
    if (!exists $counts{$id}) {
        $counts{$id} = 0;
    }

    $counts{$id}++;
}

my @sorted_counts = sort { $a->[1] <=> $b->[1] } (map { [$_ , $counts{$_} ] } keys %counts);

my @top3 = @sorted_counts[-3..-1];
my @bottom3 = @sorted_counts[0..2];

my $top_product = 1;
foreach my $pair (@top3) {
    $top_product *= $pair->[0];
}

my $bottom_product = 1;
foreach my $pair (@bottom3) {
    $bottom_product *= $pair->[0];
}

print "Part 1, top 3 product:    $top_product\n";
print "Part 2, bottom 3 product: $bottom_product\n";
