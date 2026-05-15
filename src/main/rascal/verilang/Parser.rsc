module verilang::Parser

import ParseTree;
import verilang::Syntax;

// Parsea un modulo VeriLang desde un archivo
public start[Module] parseModule(loc src)
    = parse(#start[Module], src);

// Parsea un modulo VeriLang desde un string (con ubicacion de origen)
public start[Module] parseModule(str src, loc origin)
    = parse(#start[Module], src, origin);

