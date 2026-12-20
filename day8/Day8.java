import java.io.File;
import java.io.FileNotFoundException;
import java.security.InvalidParameterException;
import java.util.Objects;
import java.util.Scanner;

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

    public record Params(String seed, int start, int length) {}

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

            return new Params(seed, start-1, length);
        }
    }

    public static void main(String[] args) throws FileNotFoundException {
        String filename = getFileName(args);
        Params p = parseInput(filename);
        System.out.println(p);
        
        StringBuilder sb = new StringBuilder(p.seed);

        // System.out.println(sb);
        for (int N = 0; sb.length() < p.start + p.length; N++) {
            String subString = sb.substring(N, N+N+1);
            sb.append(new StringBuilder(subString).reverse());
            // System.out.println(sb);
        }

        String answer = sb.substring(p.start, p.start+p.length);
        System.out.println("Part 1 - passsword = " + answer);
    }
}
