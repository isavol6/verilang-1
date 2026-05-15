module verilang::Plugin

import IO;
import ParseTree;
import Message;
import util::Reflective;
import util::IDEServices;
import util::LanguageServer;

import verilang::Syntax;
import verilang::Checker;

PathConfig pcfg = getProjectPathConfig(|project://verilang-main|, mode=interpreter());
Language veriLang = language(pcfg, "VeriLang", "vl", "verilang::Plugin", "contribs");

set[LanguageService] contribs() = {
    parser(start[Module] (str program, loc src) {
        return parse(#start[Module], program, src);
    }),
    summarizer(Summary (loc l, start[Module] pt) {
        list[str] errors = checkVeriLang(pt);
        set[Message] msgs = {error(e, l) | e <- errors};
        return summary(l, messages = msgs);
    })
};

// Run in a new Rascal terminal: import verilang::Plugin; main();
void main() {
    registerLanguage(veriLang);
}
