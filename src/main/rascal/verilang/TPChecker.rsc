module verilang::TPChecker

extend analysis::typepal::TypePal;

import verilang::Syntax;
import ParseTree;
import IO;
import Message;


// ── Roles ──────────────────────────────────────────────────────────────────

data IdRole
    = spaceId()
    | operatorId()
    | varId()
    ;

// ── Types ──────────────────────────────────────────────────────────────────

data AType
    = intType()
    | boolType()
    | charType()
    | stringType()
    | userType(str name)
    | arrowType(AType from, AType to)
    ;

str prettyPrintAType(intType())           = "Int";
str prettyPrintAType(boolType())          = "Bool";
str prettyPrintAType(charType())          = "Char";
str prettyPrintAType(stringType())        = "String";
str prettyPrintAType(userType(str n))     = n;
str prettyPrintAType(arrowType(AType f, AType t))
    = prettyPrintAType(f) + " -\> " + prettyPrintAType(t);

// ── Helpers ────────────────────────────────────────────────────────────────

// Traverse a Type and register any user-defined type names as space references.
// Built-in types (Int/Bool/Char/String) have no corresponding space to look up.
void collectType(Type tp, Collector c) {
    visit(tp) {
        case (Type) `<ID name>`: c.use(name, {spaceId()});
    }
}

// ── Main collect entry point ───────────────────────────────────────────────

void collect(current: (Module) `defmodule <ID _> <Import* _> <Declaration* _> end`,
             Collector c) {
    visit(current) {

        // Spaces
        case (DefSpace) `defspace <ID name> end`:
            c.define("<name>", spaceId(), name, defType(userType("<name>")));

        case (DefSpace) `defspace <ID name> \< <ID base> end`: {
            c.define("<name>", spaceId(), name, defType(userType("<name>")));
            c.use(base, {spaceId()});
        }

        // Operators (ID-named)
        case (DefOperator) `defoperator <OperatorName opN> : <Type tp> end`: {
            if ((OperatorName) `<ID opName>` := opN) {
                c.define("<opName>", operatorId(), opName, defType(userType("<opName>")));
            }
            collectType(tp, c);
        }

        case (DefOperator) `defoperator <OperatorName opN> : <Type tp> <AttributeBlock _> end`: {
            if ((OperatorName) `<ID opName>` := opN) {
                c.define("<opName>", operatorId(), opName, defType(userType("<opName>")));
            }
            collectType(tp, c);
        }

        // Variables
        case (VarDef) `<ID vname> : <Type tp>`: {
            c.define("<vname>", varId(), vname, defType(userType("<vname>")));
            collectType(tp, c);
        }

        // Quantifier domains must be defined spaces
        case (QuantifiedExpr) `forall <ID _> in <ID domain> . <Expression _>`:
            c.use(domain, {spaceId()});

        case (QuantifiedExpr) `exists <ID _> in <ID domain> . <Expression _>`:
            c.use(domain, {spaceId()});

        // Operator applications must reference defined operators
        case (OperatorApp) `( <ID opName> <Arg* _> )`:
            c.use(opName, {operatorId()});

        // Typed literals – record their types as facts
        case t:(Term) `<INT _> : Int`:
            c.fact(t, intType());

        case t:(Term) `<BoolLit _> : Bool`:
            c.fact(t, boolType());

        case t:(Term) `<CHAR _> : Char`:
            c.fact(t, charType());

        case t:(Term) `<STRING _> : String`:
            c.fact(t, stringType());
    }
}

// ── API ────────────────────────────────────────────────────────────────────

public TModel tmodelFromTree(start[Module] pt) {
    TypePalConfig cfg = tconfig();
    Collector col = newCollector("verilang", pt, cfg);
    collect(pt.top, col);
    return newSolver(pt, col.run()).run();
}

public void checkTypesFromFile(loc file) {
    start[Module] pt = parse(#start[Module], file);
    TModel tm = tmodelFromTree(pt);
    list[Message] msgs = [m | m <- getMessages(tm), !(m is info)];
    if (msgs == []) {
        println("[TypePal] OK – no type errors.");
    } else {
        println("[TypePal] Type errors:");
        for (msg <- msgs)
            println("  - <msg>");
    }
}
