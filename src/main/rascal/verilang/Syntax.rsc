module verilang::Syntax


layout Layout = WhitespaceAndComment* !>> [\ \t\n\r];
lexical WhitespaceAndComment = [\ \t\n\r] | @category="Comment" "#" ![\n]* $;


start syntax Module
    = verilangModule: 'defmodule' ID name Import* imports Declaration* decls 'end';


syntax Import
    = using: 'using' ID name;


syntax Declaration
    = declSpace: DefSpace space
    | declOperator: DefOperator operator
    | declVar: DefVar var
    | declRule: DefRule rule
    | declExpression: DefExpression expr
    ;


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
    = typeInt: 'Int'
    | typeBool: 'Bool'
    | typeChar: 'Char'
    | typeString: 'String'
    | typeUser: ID name
    > right typeArrow: Type left '-\>' Type right
    ;

// nos permirte aceptar los nuevos tipos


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
    = quantExpr: QuantifiedExpr quant
    | logExpr:   LogicalExpr logic
    ;

syntax QuantifiedExpr
    = forallExpr: 'forall' ID var 'in' ID domain '.' Expression body
    | existsExpr: 'exists' ID var 'in' ID domain '.' Expression body;

syntax LogicalExpr
    = equivExpr: LogicalExpr leftExpr '\u2261' LogicalExpr rightExpr
    > implExpr:  LogicalExpr leftExpr '=\>'   LogicalExpr rightExpr
    > orExpr:    LogicalExpr leftExpr 'or'    LogicalExpr rightExpr
    > andExpr:   LogicalExpr leftExpr 'and'   LogicalExpr rightExpr
    > negExpr:   'neg' LogicalExpr negatedExpr
    | relBase:   RelExpr relExpr
    ;


syntax RelExpr
    = relExpr:  Term leftTerm RelOp relOp Term rightTerm
    | infixApp: Term leftTerm InfixOp infixOp Term rightTerm
    | termBase: Term term
    ;

syntax InfixOp
    = infixId: ID name;

syntax RelOp
    = relEq:  '='
    | relLt:  '\<'
    | relGt:  '\>'
    | relLeq: '\<='
    | relGeq: '\>='
    | relNeq: '\<\>'
    ;

syntax BoolLit
    = trueLit: "true"
    | falseLit: "false"
    ;

syntax Term
    = termOp:          OperatorApp app
    | termId:          ID name
    | termParen:       "(" Expression expr ")"
    | termInt:         INT intVal
    | termBool:        BoolLit boolVal
    | termChar:        CHAR charVal
    | termString:      STRING stringVal
    | termFloat:       FLOAT floatVal
    | termIntTyped:    INT ':' 'Int'
    | termBoolTyped:   BoolLit ':' 'Bool'
    | termCharTyped:   CHAR ':' 'Char'
    | termStringTyped: STRING ':' 'String'
    ;

syntax AtomicTerm
    = atomId:    ID name
    | atomInt:   INT
    | atomFloat: FLOAT;


lexical INT    = [0-9]+ !>> [0-9.];
lexical FLOAT  = [0-9]+ '.' [0-9]+ !>> [0-9];
lexical ID     = ([a-zA-Z][a-zA-Z0-9\-]* !>> [a-zA-Z0-9\-]) \ Reserved;
lexical STRING = "\"" ![\"\n]* "\"";
lexical CHAR = "\'" [a-zA-Z0-9] "\'";

keyword Reserved
    = "defmodule" | "using"         | "defspace"     | "defoperator"
    | "defrule"   | "defexpression" | "defvar"        | "forall"
    | "exists"    | "defer"         | "end"
    | "and"       | "or"            | "neg"            | "in"
    | "Int" | "Bool" | "Char" | "String" | "true" | "false"; 