#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <string.h>
#include <ctype.h>
#include <inttypes.h>

typedef uint8_t u8;
typedef uint64_t u64;

#define NOB_IMPLEMENTATION
#include "nob.h"

#define STB_DS_IMPLEMENTATION
#include "stb_ds.h"

#define BUFFER_SIZE 128

typedef enum {
    BUTTON_NOOP,
    BUTTON_APPEND,
    BUTTON_MULTIPLY,
    BUTTON_DIVIDE,
    BUTTON_REPLACE,
    BUTTON_OCTAL,
    BUTTON_BACKSPACE,
} BUTTON_TYPE;

typedef struct {
    BUTTON_TYPE type;
    union {
        u64 value;
        struct {
            u64 from;
            u64 to;
        } replace;
    };
} Button;

typedef struct {
    Button *items;
    size_t count;
    size_t capacity;
} Buttons;

typedef struct {
    u64 key;
    u8 value;
} Set;


void get_filename(int argc, char **argv, char *file_name) {

    if (argc > 2) {
        fprintf(stderr, "bad input\n");
        exit(1);
    }

    if (argc == 1) {
        snprintf(file_name, BUFFER_SIZE, "input.txt");
    } else if (argc == 2) {
        if (argv[1][0] == '\0') {
            fprintf(stderr, "blud what\n");
            exit(67);
        }

        for (char *c = argv[1]; *c != '\0'; c++) {
            if (!isdigit(*c)) {
                fprintf(stderr, "bad test\n");
                exit(1);
            }
        }
        
        snprintf(file_name, BUFFER_SIZE, "test-input%s.txt", argv[1]);
    }
}

u64 sv_chop_integer(String_View *sv) {
    String_View number = sv_chop_while(sv, isdigit);
    const char *cstr = temp_sv_to_cstr(number);
    return atol(cstr);
}

void parse_input(String_Builder input, Buttons *buttons) {
    String_View line = sv_trim(sb_to_sv(input));

    while (line.count > 0) {
        line = sv_trim_left(line);
        assert(sv_chop_prefix(&line, sv_from_cstr("[")));
        
        if (isdigit(line.data[0])) {
            u64 number_1 = sv_chop_integer(&line);
            if (line.data[0] == ']') {
                da_append(buttons, ((Button){
                    .type = BUTTON_APPEND,
                    .value = number_1,
                }));
            } else if (sv_starts_with(line, sv_from_cstr("->"))) {
                sv_chop_prefix(&line, sv_from_cstr("->"));
                u64 number_2 = sv_chop_integer(&line);
                da_append(buttons, ((Button){
                    .type = BUTTON_REPLACE,
                    .replace.from = number_1,
                    .replace.to = number_2,
                }));
            }
        } else if (line.data[0] == '*') {
            assert(sv_chop_prefix(&line, sv_from_cstr("*")));
            u64 number = sv_chop_integer(&line);
            da_append(buttons, ((Button){
                .type = BUTTON_MULTIPLY,
                .value = number,
            }));
        } else if (line.data[0] == '/') {
            assert(sv_chop_prefix(&line, sv_from_cstr("/")));
            u64 number = sv_chop_integer(&line);
            da_append(buttons, ((Button){
                .type = BUTTON_DIVIDE,
                .value = number,
            }));
        } else if (sv_starts_with(line, sv_from_cstr("oct"))) {
            assert(sv_chop_prefix(&line, sv_from_cstr("oct")));
            da_append(buttons, ((Button){
                .type = BUTTON_OCTAL,
            }));
        } else if (sv_starts_with(line, sv_from_cstr("bksp"))) {
            assert(sv_chop_prefix(&line, sv_from_cstr("bksp")));
            da_append(buttons, ((Button){
                .type = BUTTON_BACKSPACE,
            }));
        } else {
            assert(false && "unexpected input");
        }

        assert(sv_chop_prefix(&line, sv_from_cstr("]")));
    }
}

u64 simulate(Buttons buttons, bool clamp_4_digits, u64 starting_state) {
    u64 state = starting_state;
    da_foreach(Button, b, &buttons) {
        u64 new_state = state;
        switch (b->type) {
        case BUTTON_NOOP: break;
        case BUTTON_APPEND: {
            if (state == 0) {
                new_state = b->value;
            } else {
                new_state = state*10 + b->value;
            }
        } break;
        case BUTTON_MULTIPLY: {
            new_state *= b->value;
        } break;
        case BUTTON_DIVIDE: {
            assert(b->value != 0);
            new_state /= b->value;
        } break;
        case BUTTON_REPLACE: {
            char string[BUFFER_SIZE] = {0};
            snprintf(string, BUFFER_SIZE, "%"PRIu64, state);

            assert(b->replace.from <= 9);
            assert(b->replace.to <= 9);
            char from = '0' + b->replace.from;
            char to = '0' + b->replace.to;
            size_t len = strlen(string);
            for (size_t i = 0; i < len; i++) {
                if (string[i] == from) string[i] = to;
            }

            new_state = atol(string);
        } break;
        case BUTTON_OCTAL: {
            char string[BUFFER_SIZE] = {0};
            snprintf(string, BUFFER_SIZE, "%lo", state);
            new_state = atol(string);
        } break;
        case BUTTON_BACKSPACE: {
            new_state /= 10;
        } break;
        default: assert(false && "unreachable");
        }

        if (clamp_4_digits && new_state > 9999) continue;

        state = new_state;
    }
    return state;
}

int main(int argc, char **argv) {

    char file_name[BUFFER_SIZE] = {0}; 
    get_filename(argc, argv, file_name);

    if (!file_exists(file_name)) {
        fprintf(stderr, "bad input, file does not exist\n");
        return 1;
    }

    String_Builder input = {0};
    if (!read_entire_file(file_name, &input)) return 1;

    Buttons buttons = {0};
    parse_input(input, &buttons);
    da_append(&buttons, ((Button){.type = BUTTON_NOOP}));

    Set *possible_numbers = NULL;

    Buttons combination = {0};

    for (size_t i = 0; i < buttons.count; i++) {
        for (size_t j = 0; j < buttons.count; j++) {
            for (size_t k = 0; k < buttons.count; k++) {
                combination.count = 0;
                da_append(&combination, (buttons.items[i]));
                da_append(&combination, (buttons.items[j]));
                da_append(&combination, (buttons.items[k]));

                u64 result = simulate(combination, false, 0);
                hmput(possible_numbers, result, 1);
            }
        }
    }

    u64 total = 0;
    for (size_t i = 0; i < hmlenu(possible_numbers); i++) {
        u64 num = possible_numbers[i].key;
        total += num;
    }

    printf("Part 1: sum of possible numbers = %"PRIu64"\n", total);

    while (true) {
        size_t prev_count = hmlenu(possible_numbers);

        for (size_t i = 0; i < hmlenu(possible_numbers); i++) {
            u64 starting_state = possible_numbers[i].key;

            da_foreach(Button, b, &buttons) {
                combination.count = 0;
                da_append(&combination, *b);
                
                u64 result = simulate(combination, true, starting_state);
                hmput(possible_numbers, result, 1);
            }
        }

        size_t new_count = hmlenu(possible_numbers);
        if (new_count == prev_count) break;
    }

    u64 new_total = 0;
    for (size_t i = 0; i < hmlenu(possible_numbers); i++) {
        u64 num = possible_numbers[i].key;
        new_total += num;
    }

    printf("Part 2: sum of possible numbers = %"PRIu64"\n", new_total);

    return 0;
}
