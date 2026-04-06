module verilang::AST

data Module
    = verilangModule(str name, list[Import] imports, list[Decl] decls);

data Import
    = using(str name);

data Decl
    = spaceDecl(str name, list[str] base)
    | operatorDecl(str opName, Type tp, list[Attribute] attrs)
    | varDecl(list[VarDef] vars)
    | ruleDecl(OperatorApp lhs, OperatorApp rhs)
    | expressionDecl(Expression expr, list[Attribute] attrs);

data Type
    = typeBase(str name)
    | typeArrow(str name, Type next);

data Attribute
    = attrSimple(str name)
    | attrWithVal(str key, str val);

data VarDef
    = vardef(str name, Type tp);

data OperatorApp
    = opapp(str name, list[Arg] args);

data Arg
    = argId(str name)
    | argOp(OperatorApp op);

data AtomicTerm
    = atomId(str name)
    | atomInt(int i)
    | atomFloat(real f);

data Term
    = termOp(OperatorApp op)
    | termAtom(AtomicTerm atom);

data Expression
    = forallExpr(str var, str domain, Expression body)
    | existsExpr(str var, str domain, Expression body)
    | equivExpr(Expression eleft, Expression eright)
    | implExpr(Expression eleft, Expression eright)
    | orExpr(Expression eleft, Expression eright)
    | andExpr(Expression eleft, Expression eright)
    | negExpr(Expression e)
    | relExpr(Term rleft, str op, Term rright)
    | infixApp(Term aleft, str op, Term aright)
    | exprTerm(Term t);