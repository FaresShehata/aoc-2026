import { existsSync, readFileSync } from "node:fs"
import { exit } from "node:process"
import { parse } from 'ts-command-line-args'

type Args = {
    test?: number,
    input?: string,
    help?: boolean,
}

const args = parse<Args>(
    {
        test: { type: Number, alias: 't', optional: true, description: 'Test input number to run program with.' },
        input: { type: String, alias: 'i', optional: true, description: 'Input to run directly' },
        help: { type: Boolean, optional: true, alias: 'h', description: 'Prints this usage guide' },
    },
    {
        helpArg: 'help',
        headerContentSections: [{ header: 'AOC Day 4', content: 'I really installed a library for command line args' }],
    }
)

if (args.test !== undefined && args.input !== undefined) {
    console.error("You can only provide one of `--test` or `--input`")
    exit(1)
}

let input: string
let test = false

if (args.input !== undefined) {
    input = args.input
    test = true
} else if (args.test !== undefined) {
    const filename = `test-input${args.test}.txt`
    test = true

    if (!existsSync(filename)) {
        console.error("bad test number")
        exit(1)
    }

    input = readFileSync(filename, 'utf-8')
} else {
    input = readFileSync("input.txt", 'utf-8')
}

const lines = input.split("\n").filter(s => s.length > 0)

if (test) {
    console.log("input:")
    console.log("================================================")
    for (const line of lines) {
        console.log(line)
    }
    console.log("================================================")
    console.log("")
}


function calculate_instruction_count(input: string): number {
    for (let number_of_buckets = 1; number_of_buckets < input.length; number_of_buckets++) {
        const buckets = new Array<string | undefined>(number_of_buckets)

        let fail = false
        for (let i = 0; i < input.length; i++) {
            const char = input[i]
            const bucket = i % number_of_buckets

            if (char === "?") continue
            
            if (buckets[bucket] === undefined) {
                buckets[bucket] = char
            } else if (buckets[bucket] !== char) {
                fail = true
                break
            }
        }

        if (!fail) return number_of_buckets
    }

    return input.length
}

const total = lines.reduce((sum, line) => sum + calculate_instruction_count(line), 0)

console.log("Part 1: instructions required =", total)

const combined = lines.join("")
const new_total = calculate_instruction_count(combined)

console.log("Part 2: instructions required =", new_total)

