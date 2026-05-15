module verilang::Generator

import IO;
import List;
import String;
import ParseTree;
import Message;
import util::FileSystem;

import verilang::Syntax;
import verilang::Checker;
import verilang::TPChecker;


// ── Public entry point ─────────────────────────────────────────────────────

public void generateFromFile(loc file) {
    loc outFile = |project://verilang-1/instance/output/summary.txt|;

    println("Parsing: <file>");
    start[Module] cst = parse(#start[Module], file);
    println("Parsed successfully.\n");

    str summary = buildSummary(cst);
    str semanticSection = buildSemanticSection(cst);
    str typepalSection  = buildTypepalSection(cst);

    // Print to console
    print(summary);
    print(semanticSection);
    print(typepalSection);

    // Save to file
    str fullOutput = summary + semanticSection + typepalSection;
    writeFile(outFile, fullOutput);
    println("Output saved to: <outFile>");
}

str buildSummary(start[Module] cst) {
    str out = "=== VeriLang Module Summary ===\n";
    out += "Module:      <getModuleName(cst)>\n";
    out += "Imports:     <printImports(cst)>\n";
    out += "Spaces:      <printSpaces(cst)>\n";
    out += "Operators:   <printOperators(cst)>\n";
    out += "Variables:   <printVars(cst)>\n";
    out += "Rules:       <printRules(cst)>\n";
    out += "Expressions: <printExpressions(cst)>\n";
    out += "================================\n\n";
    return out;
}

str buildSemanticSection(start[Module] cst) {
    str out = "=== Semantic Check (Rule 6) ===\n";
    list[str] errs = checkVeriLang(cst);
    if (errs == []) {
        out += "  No semantic errors found.\n";
    } else {
        for (e <- errs) out += "  - <e>\n";
    }
    out += "\n";
    return out;
}

str buildTypepalSection(start[Module] cst) {
    str out = "=== TypePal Type Check ===\n";
    TModel tm = tmodelFromTree(cst);
    list[Message] msgs = [m | m <- getMessages(tm), !(m is info)];
    if (msgs == []) {
        out += "  No type errors found.\n";
    } else {
        for (msg <- msgs) out += "  - <msg>\n";
    }
    out += "\n";
    return out;
}

// ── Helpers ────────────────────────────────────────────────────────────────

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
