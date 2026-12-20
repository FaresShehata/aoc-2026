#!/usr/bin/perl -w
use strict;
use warnings;
use DDP;
use Data::Dump qw(dd);
use List::MoreUtils qw(first_index);

my $test = 0;

if (scalar @ARGV == 1 && $ARGV[0] eq 'test') {
    open( FILE, '<', 'test-input.txt' ) or die $!;
    $test = 1;
} elsif (scalar @ARGV == 0) {
    open( FILE, '<', 'input.txt' ) or die $!;
} else {
    die "either provide 'test' or no input";
}

# It's a system of equations :/

my @matrix = ();

while (my $line = <FILE>) {
    my ($name, $rest) = $line =~ /^([A-Z]+) is (.*)$/
        or die "bad line: $line";

    if (my ($x, $y) = $rest =~ /^at (\d+),(\d+)$/) {
        # 1*name_x = x
        push @matrix, {
            "${name}_x" => 1,
            rhs         => $x,
        };

        push @matrix, {
            "${name}_y" => 1,
            rhs         => $y,
        };
    } elsif (my ($dx, $dy, $from) = $rest =~ /^([+-]\d+),([+-]\d+) from ([A-Z]+)$/) {
        # name_x = from_x + dx
        # 1*name_x -1*from_x = dx
        push @matrix, {
            "${name}_x" => 1,
            "${from}_x" => -1,
            rhs         => $dx,
        };

        push @matrix, {
            "${name}_y" => 1,
            "${from}_y" => -1,
            rhs         => $dy,
        }
    } elsif (my ($a, $b) = $rest =~ /^between ([A-Z]+) and ([A-Z]+)$/) {
        # name_x = 0.5*a_x + 0.5*b_x
        # 1*name_x - 0.5*a_x - 0.5*b_x = 0
        push @matrix, {
            "${name}_x" => 1,
            "${a}_x"    => -0.5,
            "${b}_x"    => -0.5,
            rhs         => 0,
        };

        push @matrix, {
            "${name}_y" => 1,
            "${a}_y"    => -0.5,
            "${b}_y"    => -0.5,
            rhs         => 0,
        }
    } else {
        die "unexpected input: `$line`\n";
    }
}

# dd \@matrix;

for my $row (0 .. $#matrix) {
    my $eqn = $matrix[$row];

    my $pivot_col = undef;
    my $pivot = undef;
    foreach my $col (keys %$eqn) {
        next if $col eq 'rhs';
        my $coeff = $eqn->{$col};

        if ($coeff != 0) {
            $pivot = $coeff;
            $pivot_col = $col;
            last;
        }
    }
    defined $pivot && defined $pivot_col or die "oh dear";

    # make pivot 1
    foreach my $col (keys %$eqn) {
        $eqn->{$col} /= $pivot;
    }

    # make other values in pivot column 0
    for my $other_row (0 .. $#matrix) {
        next if $other_row == $row;
        my $other_eqn = $matrix[$other_row];
        my $val_to_make_0 = $other_eqn->{$pivot_col} // 0;
        next if $val_to_make_0 == 0;

        foreach my $col (keys %$eqn) {
            $other_eqn->{$col} //= 0;
            $other_eqn->{$col} -= $eqn->{$col} * $val_to_make_0;
            delete $other_eqn->{$col} if $other_eqn->{$col} == 0 && $col ne 'rhs';
        }

    }

    # dd \@matrix;
}

# dd \@matrix;

sub value_of {
    my $col = shift;

    foreach my $row (@matrix) {
        next unless (
            scalar keys %$row == 2
            && defined $row->{$col}
            && $row->{$col} == 1
            && defined $row->{rhs}
        );
        return $row->{rhs};
    }

    return undef;
}

my $shovel_x = value_of("SHOVEL_x");
my $shovel_y = value_of("SHOVEL_y");

print "part 1 - shovel coordinates = $shovel_x,$shovel_y\n";

exit 0 if $test;

my $X_x = value_of("X_x");
my $X_y = value_of("X_y");

print "part 2 - X coordinates      = $X_x,$X_y\n";
