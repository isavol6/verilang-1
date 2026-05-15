module verilang::Generator

import IO;
import List;
import String;
import ParseTree;
import Message;

import verilang::Syntax;
import verilang::Checker;
import verilang::TPChecker;


// ── Public entry point ─────────────────────────────────────────────────────

public void generateFromFile(loc file) {
    println("Parsing: <file>");
    start[Module] cst = parse(#start[Module], file);
    println("Parsed successfully.\n");

    printSummary(cst);

    println("=== Semantic Check (Rule 6) ===");
    list[str] errs = checkVeriLang(cst);
    if (errs == []) {
        println("  No semantic errors found.");
    } else {
        for (e <- errs) println("  - <e>");
    }
    println();

    println("=== TypePal Type Check ===");
    TModel tm = tmodelFromTree(cst);
    list[Message] msgs = [m | m <- getMessages(tm), !(m is info)];
    if (msgs == []) {
        println("  No type errors found.");
    } else {
        for (msg <- msgs) println("  - <msg>");
    }
    println();
}

// ── Summary printer ────────────────────────────────────────────────────────

void printSummary(start[Module] cst) {
    println("=== VeriLang Module Summary ===");
    println("Module:      <getModuleName(cst)>");
    println("Imports:     <printImports(cst)>");
    println("Spaces:      <printSpaces(cst)>");
    println("Operators:   <printOperators(cst)>");
    println("Variables:   <printVars(cst)>");
    println("Rules:       <printRules(cst)>");
    println("Expressions: <printExpressions(cst)>");
    println("================================\n");
}

str getModuleName(start[Module] cst) {
    for (/(Module) `defmodule <ID name> <Import* _> <Declaration* _> end` := cst)
        return "<name>";
    return "unknown";
}

str printImports(start[Module] cst) {
    list[str] r = [];
    for (/(Import) `using <ID name>` := cst) r += ["<name>"];
    return isEmpty(r) ? "(none)" : intercalate(", ", r);
}

str printSpaces(start[Module] cst) {
    list[str] r = [];
    for (/(DefSpace) `defspace <ID name> end` := cst)
        r += ["<name>"];
    for (/(DefSpace) `defspace <ID name> \< <ID base> end` := cst)
        r += ["<name> \< <base>"];
    return isEmpty(r) ? "(none)" : intercalate(", ", r);
}

str printOperators(start[Module] cst) {
    list[str] r = [];
    for (/(DefOperator) op := cst)
        r += [trim("<op>")];
    return isEmpty(r) ? "(none)" : intercalate("\n             ", r);
}

str printVars(start[Module] cst) {
    list[str] r = [];
    for (/(VarDef) `<ID name> : <Type tp>` := cst) r += ["<name> : <tp>"];
    return isEmpty(r) ? "(none)" : intercalate(", ", r);
}

str printRules(start[Module] cst) {
    list[str] r = [];
    for (/(DefRule) rule := cst)
        r += [trim("<rule>")];
    return isEmpty(r) ? "(none)" : intercalate("\n             ", r);
}

str printExpressions(start[Module] cst) {
    list[str] r = [];
    for (/(DefExpression) expr := cst)
        r += [trim("<expr>")];
    return isEmpty(r) ? "(none)" : intercalate("\n             ", r);
}
