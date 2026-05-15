module verilang::Generator

import verilang::AST;
import IO;
import List;
import String;

public str generate(Module m) {
    switch(m) {
        case verilangModule(str name, list[Import] imports, list[Declaration] decls): {
            str out = "";
            out += "=== VeriLang Program ===\n";
            out += "Module: " + name + "\n\n";

            out += "Imports:\n";
            if (isEmpty(imports)) {
                out += "  none\n";
            } else {
                for (imp <- imports) {
                    out += "  - " + generateImport(imp) + "\n";
                }
            }

            out += "\nDeclarations:\n";
            if (isEmpty(decls)) {
                out += "  none\n";
            } else {
                for (d <- decls) {
                    out += generateDeclaration(d);
                }
            }

            return out;
        }
    }
}

public str generateImport(Import i) {
    switch(i) {
        case using(str name):
            return name;
    }
}

public str generateDeclaration(Declaration d) {
    switch(d) {
        case declSpace(DefSpace s):
            return generateSpace(s);

        case declOperator(DefOperator op):
            return generateOperator(op);

        case declVar(DefVar v):
            return generateVarDecl(v);

        case declRule(DefRule r):
            return generateRule(r);

        case declExpression(DefExpression e):
            return generateExpressionDecl(e);
    }
}

public str generateSpace(DefSpace s) {
    switch(s) {
        case defspaceSimple(str name):
            return "  - Space: " + name + "\n";

        case defspaceSub(str name, str base):
            return "  - Space: " + name + " subspace-of " + base + "\n";
    }
}

public str generateOperator(DefOperator op) {
    switch(op) {
        case defoperatorSimple(OperatorName name, Type tp):
            return "  - Operator: " + generateOperatorName(name) + " : " + generateType(tp) + "\n";

        case defoperatorAttrs(OperatorName name, Type tp, AttributeBlock attrs):
            return "  - Operator: " + generateOperatorName(name) + " : " + generateType(tp) + " " + generateAttributeBlock(attrs) + "\n";
    }
}

public str generateOperatorName(OperatorName op) {
    switch(op) {
        case opNameId(str name):
            return name;

        case opNameSym(OpSymbol sym):
            return generateOpSymbol(sym);
    }
}

public str generateOpSymbol(OpSymbol sym) {
    switch(sym) {
        case plus(): return "+";
        case minus(): return "-";
        case times(): return "*";
        case divide(): return "/";
        case modulo(): return "%";
        case power(): return "**";
        case eq(): return "=";
        case neq(): return "not-equal";
        case lt(): return "less-than";
        case gt(): return ">";
        case leq(): return "less-equal";
        case geq(): return ">=";
        case arrow(): return "->";
        case bigArrow(): return "=>";
        case equiv(): return "≡";
    }
}

public str generateType(Type tp) {
    switch(tp) {
        case typeInt():
            return "Int";

        case typeBool():
            return "Bool";

        case typeChar():
            return "Char";

        case typeString():
            return "String";

        case typeUser(str name):
            return name;

        case typeArrow(Type left, Type right):
            return generateType(left) + " -> " + generateType(right);
    }
}

public str generateAttributeBlock(AttributeBlock block) {
    switch(block) {
        case attributeBlock(list[Attribute] attrs): {
            if (isEmpty(attrs)) {
                return "[]";
            }
            list[str] parts = [];
            for (a <- attrs) {
                parts = parts + [generateAttribute(a)];
            }
            return "[" + intercalate(" ", parts) + "]";
        }
    }
}

public str generateAttribute(Attribute a) {
    switch(a) {
        case attrSimple(str name):
            return name;

        case attrWithId(str key, str val):
            return key + ":" + val;

        case attrWithSym(str key, str emptyVal):
            return key + ":" + emptyVal;

        case attrWithOp(str key, OpSymbol op):
            return key + ":" + generateOpSymbol(op);
    }
}

public str generateVarDecl(DefVar v) {
    switch(v) {
        case defvar(list[VarDef] vars): {
            list[str] parts = [];
            for (x <- vars) {
                parts = parts + [generateVarDef(x)];
            }
            return "  - Variables: " + intercalate(", ", parts) + "\n";
        }
    }
}

public str generateVarDef(VarDef v) {
    switch(v) {
        case vardef(str name, Type tp):
            return name + " : " + generateType(tp);
    }
}

public str generateRule(DefRule r) {
    switch(r) {
        case defrule(OperatorApp lhs, OperatorApp rhs):
            return "  - Rule: " + generateOperatorApp(lhs) + " -> " + generateOperatorApp(rhs) + "\n";
    }
}

public str generateOperatorApp(OperatorApp app) {
    switch(app) {
        case opapp(str name, list[Arg] args): {
            if (isEmpty(args)) {
                return "(" + name + ")";
            }
            list[str] parts = [];
            for (a <- args) {
                parts = parts + [generateArg(a)];
            }
            return "(" + name + " " + intercalate(" ", parts) + ")";
        }
    }
}

public str generateArg(Arg a) {
    switch(a) {
        case argId(str name):
            return name;

        case argOp(OperatorApp op):
            return generateOperatorApp(op);
    }
}

public str generateExpressionDecl(DefExpression e) {
    switch(e) {
        case defexpressionSimple(Expression expr):
            return "  - Expression: " + generateExpression(expr) + "\n";

        case defexpressionAttrs(Expression expr, AttributeBlock attrs):
            return "  - Expression: " + generateExpression(expr) + " " + generateAttributeBlock(attrs) + "\n";
    }
}

public str generateExpression(Expression e) {
    switch(e) {
        case quantExpr(QuantifiedExpr q):
            return generateQuantified(q);

        case logExpr(LogicalExpr l):
            return generateLogical(l);
    }
}

public str generateQuantified(QuantifiedExpr q) {
    switch(q) {
        case forallExpr(str var, str domain, Expression body):
            return "forall " + var + " in " + domain + " . " + generateExpression(body);

        case existsExpr(str var, str domain, Expression body):
            return "exists " + var + " in " + domain + " . " + generateExpression(body);
    }
}

public str generateLogical(LogicalExpr l) {
    switch(l) {
        case equivExpr(LogicalExpr leftExpr, LogicalExpr rightExpr):
            return generateLogical(leftExpr) + " ≡ " + generateLogical(rightExpr);

        case implExpr(LogicalExpr leftExpr, LogicalExpr rightExpr):
            return generateLogical(leftExpr) + " => " + generateLogical(rightExpr);

        case orExpr(LogicalExpr leftExpr, LogicalExpr rightExpr):
            return generateLogical(leftExpr) + " or " + generateLogical(rightExpr);

        case andExpr(LogicalExpr leftExpr, LogicalExpr rightExpr):
            return generateLogical(leftExpr) + " and " + generateLogical(rightExpr);

        case negExpr(LogicalExpr negatedExpr):
            return "neg " + generateLogical(negatedExpr);

        case relBase(RelExpr relExpr):
            return generateRel(relExpr);
    }
}

public str generateRel(RelExpr r) {
    switch(r) {
        case relExpr(Term leftTerm, RelOp relOp, Term rightTerm):
            return generateTerm(leftTerm) + " " + generateRelOp(relOp) + " " + generateTerm(rightTerm);

        case infixApp(Term leftTerm, InfixOp infixOp, Term rightTerm):
            return generateTerm(leftTerm) + " " + generateInfixOp(infixOp) + " " + generateTerm(rightTerm);

        case termBase(Term term):
            return generateTerm(term);
    }
}

public str generateRelOp(RelOp op) {
    switch(op) {
        case relEq(): return "=";
        case relLt(): return "less-than";
        case relGt(): return ">";
        case relLeq(): return "less-equal";
        case relGeq(): return ">=";
        case relNeq(): return "not-equal";
    }
}

public str generateInfixOp(InfixOp op) {
    switch(op) {
        case infixId(str name):
            return name;
    }
}

public str generateTerm(Term t) {
    switch(t) {
        case termOp(OperatorApp app):
            return generateOperatorApp(app);

        case termId(str name):
            return name;

        case termParen(Expression expr):
            return "(" + generateExpression(expr) + ")";

        case termInt(int intVal):
            return "<intVal>";

        case termBool(BoolLit boolVal):
            return generateBool(boolVal);

        case termChar(str charVal):
            return charVal;

        case termString(str stringVal):
            return stringVal;

        case termFloat(real floatVal):
            return "<floatVal>";
    }
}

public str generateBool(BoolLit b) {
    switch(b) {
        case trueLit():
            return "true";

        case falseLit():
            return "false";
    }
}