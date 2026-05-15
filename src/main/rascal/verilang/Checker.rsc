module verilang::Checker

import IO;
import ParseTree;
import List;
import Set;

import verilang::Syntax;


set[str] getDefinedSpaces(start[Module] pt) {
    set[str] spaces = {};
    for (/(DefSpace) `defspace <ID name> end` := pt)
        spaces += {"<name>"};
    for (/(DefSpace) `defspace <ID name> \< <ID _> end` := pt)
        spaces += {"<name>"};
    return spaces;
}

set[str] getDefinedOperators(start[Module] pt) {
    set[str] ops = {};
    for (/(DefOperator) `defoperator <OperatorName opN> : <Type _> end` := pt)
        if ((OperatorName) `<ID name>` := opN) ops += {"<name>"};
    for (/(DefOperator) `defoperator <OperatorName opN> : <Type _> <AttributeBlock _> end` := pt)
        if ((OperatorName) `<ID name>` := opN) ops += {"<name>"};
    return ops;
}

set[str] getDefinedVars(start[Module] pt) {
    set[str] vars = {};
    for (/(VarDef) `<ID name> : <Type _>` := pt)
        vars += {"<name>"};
    return vars;
}

// Rule 6: verify elements used in data structures all exist
public list[str] checkVeriLang(start[Module] pt) {
    list[str] errors = [];
    set[str] spaces  = getDefinedSpaces(pt);
    set[str] ops     = getDefinedOperators(pt);

    // Subspace base must be defined
    for (/(DefSpace) `defspace <ID _> \< <ID base> end` := pt)
        if ("<base>" notin spaces)
            errors += ["Error: space \"<base>\" is not defined"];

    // Quantifier domains must be defined spaces
    for (/(QuantifiedExpr) `forall <ID _> in <ID domain> . <Expression _>` := pt)
        if ("<domain>" notin spaces)
            errors += ["Error: space \"<domain>\" is not defined (used in forall)"];

    for (/(QuantifiedExpr) `exists <ID _> in <ID domain> . <Expression _>` := pt)
        if ("<domain>" notin spaces)
            errors += ["Error: space \"<domain>\" is not defined (used in exists)"];

    // Operator applications must reference defined operators
    for (/(OperatorApp) `( <ID name> <Arg* _> )` := pt)
        if ("<name>" notin ops)
            errors += ["Error: operator \"<name>\" is not defined"];

    // Infix operators must be defined
    for (/(RelExpr) `<Term _> <InfixOp infixOp> <Term _>` := pt)
        if ((InfixOp) `<ID opName>` := infixOp && "<opName>" notin ops)
            errors += ["Error: operator \"<opName>\" is not defined (used as infix)"];

    return errors;
}

public void checkFromFile(loc file) {
    start[Module] pt = parse(#start[Module], file);
    list[str] errors = checkVeriLang(pt);
    if (errors == []) {
        println("[Checker] No semantic errors found.");
    } else {
        println("[Checker] Semantic errors:");
        for (str e <- errors)
            println("  - <e>");
    }
}
