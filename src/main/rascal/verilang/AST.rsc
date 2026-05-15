module verilang::AST

data Module
    = verilangModule(str name, list[Import] imports, list[Declaration] decls)
    ;

data Import
    = using(str name)
    ;

data Declaration
    = declSpace(DefSpace space)
    | declOperator(DefOperator operator)
    | declVar(DefVar var)
    | declRule(DefRule rule)
    | declExpression(DefExpression expr)
    ;

data DefSpace
    = defspaceSimple(str name)
    | defspaceSub(str name, str base)
    ;

data DefOperator
    = defoperatorSimple(OperatorName op, Type tp)
    | defoperatorAttrs(OperatorName op, Type tp, AttributeBlock attrs)
    ;

data OperatorName
    = opNameId(str name)
    | opNameSym(OpSymbol sym)
    ;

data OpSymbol
    = plus()
    | minus()
    | times()
    | divide()
    | modulo()
    | power()
    | eq()
    | neq()
    | lt()
    | gt()
    | leq()
    | geq()
    | arrow()
    | bigArrow()
    | equiv()
    ;

data Type
    = typeInt()
    | typeBool()
    | typeChar()
    | typeString()
    | typeUser(str name)
    | typeArrow(Type left, Type right)
    ;

data AttributeBlock
    = attributeBlock(list[Attribute] attrs)
    ;

data Attribute
    = attrSimple(str name)
    | attrWithId(str key, str val)
    | attrWithSym(str key, str emptyVal)
    | attrWithOp(str key, OpSymbol op)
    ;

data DefVar
    = defvar(list[VarDef] vars)
    ;

data VarDef
    = vardef(str name, Type tp)
    ;

data DefRule
    = defrule(OperatorApp lhs, OperatorApp rhs)
    ;

data OperatorApp
    = opapp(str name, list[Arg] args)
    ;

data Arg
    = argId(str name)
    | argOp(OperatorApp op)
    ;

data DefExpression
    = defexpressionSimple(Expression expr)
    | defexpressionAttrs(Expression expr, AttributeBlock attrs)
    ;

data Expression
    = quantExpr(QuantifiedExpr quant)
    | logExpr(LogicalExpr logic)
    ;

data QuantifiedExpr
    = forallExpr(str var, str domain, Expression body)
    | existsExpr(str var, str domain, Expression body)
    ;

data LogicalExpr
    = equivExpr(LogicalExpr leftExpr, LogicalExpr rightExpr)
    | implExpr(LogicalExpr leftExpr, LogicalExpr rightExpr)
    | orExpr(LogicalExpr leftExpr, LogicalExpr rightExpr)
    | andExpr(LogicalExpr leftExpr, LogicalExpr rightExpr)
    | negExpr(LogicalExpr negatedExpr)
    | relBase(RelExpr relExpr)
    ;

data RelExpr
    = relExpr(Term leftTerm, RelOp relOp, Term rightTerm)
    | infixApp(Term leftTerm, InfixOp infixOp, Term rightTerm)
    | termBase(Term term)
    ;

data InfixOp
    = infixId(str name)
    ;

data RelOp
    = relEq()
    | relLt()
    | relGt()
    | relLeq()
    | relGeq()
    | relNeq()
    ;

data BoolLit
    = trueLit()
    | falseLit()
    ;

data Term
    = termOp(OperatorApp app)
    | termId(str name)
    | termParen(Expression expr)
    | termInt(int intVal)
    | termBool(BoolLit boolVal)
    | termChar(str charVal)
    | termString(str stringVal)
    | termFloat(real floatVal)
    | termIntTyped(int intVal)
    | termBoolTyped(BoolLit boolVal)
    | termCharTyped(str charVal)
    | termStringTyped(str stringVal)
    ;

data AtomicTerm
    = atomId(str name)
    | atomInt(int intVal)
    | atomFloat(real floatVal)
    ;