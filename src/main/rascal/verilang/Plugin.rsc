module verilang::Plugin

import IO;
import ParseTree;
import util::Reflective;
import util::IDEServices;
import util::LanguageServer;

import verilang::Syntax;

PathConfig pcfg = getProjectPathConfig(|project://verilang-main|, mode=interpreter());
Language veriLang = language(pcfg, "VeriLang", "vl", "verilang::Plugin", "contribs");

set[LanguageService] contribs() = {
    parser(start[Module] (str program, loc src) {
        return parse(#start[Module], program, src);
    })
};

// Run in new Rascal terminal
void main() {
    registerLanguage(veriLang);
}
