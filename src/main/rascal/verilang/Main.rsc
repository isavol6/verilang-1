module verilang::Main

import IO;
import ParseTree;
import verilang::Syntax;
import verilang::Generator;

// Run this in a Rascal REPL: import verilang::Main; main();
void main(list[str] _args = []) {
    loc file = |project://verilang-1/instance/spec1.vl|;
    generateFromFile(file);
}

// Run with a specific file: mainFile(|project://verilang-1/instance/spec1.vl|);
void mainFile(loc file) {
    generateFromFile(file);
}
