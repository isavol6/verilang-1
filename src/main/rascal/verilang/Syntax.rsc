module verilang::Syntax


layout Layout = WhitespaceAndComment* !>> [\ \t\n\r];
lexical WhitespaceAndComment = [\ \t\n\r] | @category="Comment" "#" ![\n]* $;


start syntax Module
    = verilangModule: 'defmodule' ID name Import* imports Declaration* decls 'end';


syntax Import
    = using: 'using' ID name;


syntax Declaration
    = DefSpace
    | DefOperator
    | DefVar
    | DefRule
    | DefExpression;


syntax DefSpace
    = defspaceSimple: 'defspace' ID name 'end'
    | defspaceSub:    'defspace' ID name '\<' ID base 'end';


syntax DefOperator
    = defoperatorSimple: 'defoperator' OperatorName op ':' Type tp 'end'
    | defoperatorAttrs:  'defoperator' OperatorName op ':' Type tp AttributeBlock attrs 'end';

syntax OperatorName
    = opNameId:  ID name
    | opNameSym: OpSymbol sym;

syntax OpSymbol
    = plus:     '+'
    | minus:    '-'
    | times:    '*'
    | divide:   '/'
    | modulo:   '%'
    | power:    '**'
    | eq:       '='
    | neq:      '\<\>'
    | lt:       '\<'
    | gt:       '\>'
    | leq:      '\<='
    | geq:      '\>='
    | arrow:    '-\>'
    | bigArrow: '=\>'
    | equiv:    '\u2261';

syntax Type
    = typeBase:  ID name
    | typeArrow: ID name '-\>' Type next;


syntax AttributeBlock
    = attributeBlock: '[' Attribute+ attrs ']';

syntax Attribute
    = attrSimple:  ID name
    | attrWithId:  ID key ':' ID val
    | attrWithSym: ID key ':' EMPTY
    | attrWithOp:  ID key ':' OpSymbol op;

lexical EMPTY = "\u2205";


syntax DefVar
    = defvar: 'defvar' {VarDef ","}+ vars 'end';

syntax VarDef
    = vardef: ID name ':' Type tp;

syntax DefRule
    = defrule: 'defrule' OperatorApp lhs '-\>' OperatorApp rhs 'end';

syntax OperatorApp
    = opapp: '(' ID name Arg* args ')';

syntax Arg
    = argId: ID name
    | argOp: OperatorApp;


syntax DefExpression
    = defexpressionSimple: 'defexpression' Expression expr 'end'
    | defexpressionAttrs:  'defexpression' Expression expr AttributeBlock attrs 'end';

syntax Expression
    = quantExpr: QuantifiedExpr
    | logExpr:   LogicalExpr;


syntax QuantifiedExpr
    = forallExpr: 'forall' ID var 'in' ID domain '.' Expression body
    | existsExpr: 'exists' ID var 'in' ID domain '.' Expression body;

syntax LogicalExpr
    = equivExpr: LogicalExpr '\u2261' LogicalExpr
    > implExpr:  LogicalExpr '=\>'   LogicalExpr
    > orExpr:    LogicalExpr 'or'    LogicalExpr
    > andExpr:   LogicalExpr 'and'   LogicalExpr
    > negExpr:   'neg' LogicalExpr
    | relBase:   RelExpr;


syntax RelExpr
    = relExpr:  Term RelOp Term
    | infixApp: Term InfixOp op Term
    | termBase: Term;

syntax InfixOp
    = infixId: ID name;

syntax RelOp
    = eq:  '='
    | lt:  '\<'
    | gt:  '\>'
    | leq: '\<='
    | geq: '\>='
    | neq: '\<\>';


syntax Term
    = termOp:   OperatorApp
    | termAtom: AtomicTerm;

syntax AtomicTerm
    = atomId:    ID name
    | atomInt:   INT
    | atomFloat: FLOAT;


lexical INT    = [0-9]+ !>> [0-9.];
lexical FLOAT  = [0-9]+ '.' [0-9]+ !>> [0-9];
lexical ID     = ([a-zA-Z][a-zA-Z0-9\-]* !>> [a-zA-Z0-9\-]) \ Reserved;
lexical STRING = "\"" ![\"\n]* "\"";

keyword Reserved
    = "defmodule" | "using"         | "defspace"     | "defoperator"
    | "defrule"   | "defexpression" | "defvar"        | "forall"
    | "exists"    | "defer"         | "end"
    | "and"       | "or"            | "neg"            | "in";