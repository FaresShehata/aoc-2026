#!/usr/bin/perl -w
use strict;
use warnings;
use DDP;

my $test = 0;

if (scalar @ARGV == 1 && $ARGV[0] eq 'test') {
    open( FILE, '<', 'test-input.txt' ) or die $!;
    $test = 1;
} elsif (scalar @ARGV == 0) {
    open( FILE, '<', 'input.txt' ) or die $!;
} else {
    die "either provide 'test' or no input";
}

my %locations = ();

while (my $line = <FILE>) {
    my ($name, $rest) = $line =~ /^([A-Z]+) is (.*)$/
        or die "bad line: $line";

    if (my ($x, $y) = $rest =~ /^at (\d+),(\d+)$/) {
        $locations{$name}{coords} = [$x, $y];
        next;
    }

    if (my ($dx, $dy, $from) = $rest =~ /^([+-]\d+),([+-]\d+) from ([A-Z]+)$/) {
        push @{$locations{$name}{neighbours}}, {
            type  => 'relative',
            from  => $from,
            delta => [$dx, $dy],
        };

        push @{$locations{$from}{neighbours}}, {
            type  => 'relative',
            from  => $name,
            delta => [-$dx, -$dy],
        };
    } elsif (my ($a, $b) = $rest =~ /^between ([A-Z]+) and ([A-Z]+)$/) {
        push @{$locations{$name}{neighbours}}, {
            type => 'between',
            a    => $a,
            b    => $b,
        };

        # a - name - b
        push @{$locations{$b}{neighbours}}, {
            type   => 'beyond',
            start  => $a,
            middle => $name,
        };

        push @{$locations{$a}{neighbours}}, {
            type   => 'beyond',
            start  => $b,
            middle => $name,
        };
    } else {
        die "unexpected input: `$line`\n";
    }
}

# p %locations if $test;
# die;

while (1) {
    my $changed = 0;

    while (my ($name, $loc) = each %locations) {
        next if defined $loc->{coords};

        foreach my $n (@{$loc->{neighbours}}) {
            my $type = $n->{type};
            if ($type eq 'relative') {
                my $from_coords = $locations{$n->{from}}{coords};
                next unless defined $from_coords;

                my ($from_x, $from_y) = @$from_coords;
                my ($dx, $dy) = @{$n->{delta}};

                my $x = $from_x + $dx;
                my $y = $from_y + $dy;
                my $coords = [$x, $y];

                $locations{$name}{coords} = $coords;
                $changed = 1;
            } elsif ($type eq 'between') {
                my $a_coords = $locations{$n->{a}}{coords};
                my $b_coords = $locations{$n->{b}}{coords};
                next unless defined $a_coords && defined $b_coords;

                my ($a_x, $a_y) = @$a_coords;
                my ($b_x, $b_y) = @$b_coords;

                my $x = int(($a_x + $b_x) / 2);
                my $y = int(($a_y + $b_y) / 2);
                my $coords = [$x, $y];

                $locations{$name}{coords} = $coords;
                $changed = 1;
            } elsif ($type eq 'beyond') {
                my $start_coords = $locations{$n->{start}}{coords};
                my $middle_coords = $locations{$n->{middle}}{coords};
                next unless defined $start_coords && defined $middle_coords;

                my ($start_x, $start_y) = @$start_coords;
                my ($middle_x, $middle_y) = @$middle_coords;

                my $x = $middle_x + ($middle_x - $start_x);
                my $y = $middle_y + ($middle_y - $start_y);
                my $coords = [$x, $y];

                $locations{$name}{coords} = $coords;
                $changed = 1;
            }
        }
    }

    last if !$changed;
}

my ($shovel_x, $shovel_y) = @{$locations{'SHOVEL'}{coords}};
print "Part 1 - location of SHOVEL = $shovel_x,$shovel_y\n";

exit 0 if $test;

my $MAX_LEVEL = 7;
my %visited = ();
sub print_levels {
    my ($name, $level) = @_;
    $level //= 0;
    return if $level == $MAX_LEVEL;

    my $spaces = "    " x $level;

    my $loc = $locations{$name};

    if (defined $loc->{coords}) {
        my ($x, $y) = @{$loc->{coords}};
        print $spaces . "$name: ($x,$y)\n";
        return;
    }

    $visited{$name} = 1;

    foreach my $n (@{$loc->{neighbours}}) {
        my $type = $n->{type};
        if ($type eq 'relative') {
            my $from = $n->{from};
            my ($dx, $dy) = @{$n->{delta}};
            print $spaces . "$name: relative $dx,$dy from $from\n";
            print_levels($from, $level+1) unless exists $visited{$from};
        } elsif ($type eq 'between') {
            my $a = $n->{a};
            my $b = $n->{b};
            print $spaces . "$name: between $a and $b\n";
            print_levels($a, $level+1) unless exists $visited{$a};
            print_levels($b, $level+1) unless exists $visited{$b};;
        } elsif ($type eq 'beyond') {
            my $start = $n->{start};
            my $middle = $n->{middle};
            print $spaces . "$name: beyond $start and $middle\n";
            print_levels($start, $level+1) unless exists $visited{$start};
            print_levels($middle, $level+1) unless exists $visited{$middle};
        }
    }

    delete $visited{$name}
}

print_levels('X');
die;

my ($X_x, $X_y) = @{$locations{'X'}{coords}};
print "Part 2 - location of X = $X_x,$X_y\n";
