import java.io.File;
import java.io.FileNotFoundException;
import java.security.InvalidParameterException;
import java.util.Objects;
import java.util.Scanner;
import java.util.stream.Collectors;
import java.util.stream.LongStream;

public class Day8 {
    private static String getFileName(String[] args) {
        if (args.length == 0) {
            return "input.txt";
        } else if (args.length == 1 && Objects.equals("test", args[0])) {
            return "test-input.txt";
        } else {
            throw new InvalidParameterException("naughty");
        }
    } 

    public record Params(String seed, long start, long length) {}

    public static Params parseInput(String filename) throws FileNotFoundException {
        File file = new File(filename);
        try (Scanner scanner = new Scanner(file)) {
            scanner.skip("Seed: ");
            String seed = scanner.nextLine();
            scanner.skip("Password start: ");
            int start = scanner.nextInt();
            scanner.nextLine();
            scanner.skip("Password length: ");
            int length = scanner.nextInt();

            //                    1-indexed :|
            return new Params(seed, start-1, length);
        }
    }

    public static long nth_term(long l, long n) {
        // u_n = let (n<-n+1) in l - 0.5*n + 0.5*n*n
        n += 1;
        return l + (n*(n - 1)) / 2;
    }

    public static long get_n_floor(long l, long u_n) {
        // n = -1/2 + sqrt{ 1/4 - 2*(l-u_n)}
        return (long)Math.floor(-0.5 + Math.sqrt(0.25 - 2*(l - u_n)));
    }

    public static String solveChar(Params p, long index) {
        if (index < p.seed.length()) {
            return p.seed.substring((int)index, (int)index+1);
        }

        long n = get_n_floor(p.seed.length(), index);
        long upper = nth_term(p.seed.length(), n+1);

        return solveChar(p, (upper - 1) - index + n);
    }

    public static String solve(Params p) {
        return LongStream.range(p.start, p.start + p.length)
            .mapToObj(n -> solveChar(p, n))
            .collect(Collectors.joining());
    }

    public static void main(String[] args) throws FileNotFoundException {
        String filename = getFileName(args);
        final Params p = parseInput(filename);
        System.out.println(p);
        
        String part1 = solve(p);
        System.out.println("Part 1 - passsword = " + part1);

        long HUNDRED_TRILLION = 100_000_000_000_000L;
        Params newParams = new Params(p.seed, p.start + HUNDRED_TRILLION, p.length);
        String part2 = solve(newParams);
        System.out.println("Part 2 - passsword = " + part2);
    }
}

/*
      0 1  2   3    4     5      6       7        8         9          10
             1 1111 11111 222222 2222333 33333334 444444444 5555555555 66666666667 7
01234|5|67|890|1234|56789|012345|6789012|34567890|123456789|0123456789|01234567890|1
abcde|a|cb|edc|caed|ebcae|cdebca|accdebc|deaccdeb|bedeaccde|acbedeaccd|ceacbedeacc|e
     |0|21|432|6543|87654|098765|2109876|43210987|654321098|8765432109|09876543210
                          1      111     11111    1111111   111111111  21111111111

eg

64 -> 16 -> 7 -> 1

starting index for each recursive bit

length of seed = l
\/
5  6  8  11  15

## 1-indexed ##
    u_n = l + n(n-1)/2
        = l -(1/2)*n + (1/2)*n*n

    (1/2)n*n -(1/2)n + (l-u_n) = 0
    n = 1/2 + sqrt{ 1/4 - 2*(l-u_n)
###############

## 0-indexed ##
u_n = let (n<-n+1) in l - 0.5*n + 0.5*n*n

n = -1/2 + sqrt{ 1/4 - 2*(l-u_n)}
###############

64   go backwards

get_n(64) = 10.37
nth(10) = 60
nth(11) = 71

10 means this is the 10th step, if next recursive step is x:
x - 10 = (71-1) - 64
x = (71-1) - 64 + 10
x = 16 :D


16

get_n(16) = 4.2
nth(4) = 15
nth(5) = 20

4 means this is the 4th step
x - 4 = (20-1) - 16
x = (20-1) - 16 + 4
x = 7 :D


7

get_n(7) = 1.56
nth(1) = 6
nth(2) = 8

x = (8-1) - 7 + 1
x = 1


1 < length of seed
seed[1] = b :DDDDD
*/
