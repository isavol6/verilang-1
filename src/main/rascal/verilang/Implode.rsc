module verilang::Implode

import verilang::Syntax;
import verilang::AST;
import ParseTree;
import Node;

public Module implodeModule(Tree pt) = implode(#Module, pt);
