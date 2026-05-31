module Main

import IO;
import ParseTree;
import Syntax;
import AST;
import Checker;
import ToJSON;
import List;
import String;

// Para correr este programa, abrir el REPL de Rascal y ejecutar:
// import Main;
// main(|file:///RUTA/AL/ARCHIVO/ejemplo.vl|);
// Ejemplo:
// main(|file:///C:/Users/TuUsuario/ruta/al/proyecto/src/main/rascal/ejemplo.vl|);

public void main(loc file) {
    Tree pt = parse(#start[Program], file);
    println("[OK] Parse exitoso");
    Program ast = implode(#Program, pt);
    println("[OK] AST construido");
    println("\n=== Resultado ===");
    println(ast);

    println("\n=== Verificando tipos ===");
    TModel tm = veriLangTModel(pt);
    if (isEmpty(tm.messages)) {
        println("[OK] No se encontraron errores de tipos");
    } else {
        println("[ERRORES] Problemas encontrados:");
        for (msg <- tm.messages) {
            println("  - <msg>");
        }
    }
}

// Parsea un archivo .vl, genera el JSON del AST y lo escribe en outputFile.
// Uso desde el REPL:
//   import Main;
//   mainToJSON(|file:///ruta/al/archivo.vl|, |file:///ruta/salida/output.json|);
public void mainToJSON(loc file, loc outputFile) {
    str json = "";
    try {
        Tree pt = parse(#start[Program], file);
        Program ast = implode(#Program, pt);
        json = astToJSON(ast);
        println("[OK] JSON generado correctamente");
    } catch ParseError(loc l): {
        str msg = "Error de parseo en <l.uri> (línea <l.begin.line>, columna <l.begin.column>)";
        json = errorToJSON(msg);
        println("[FAIL] <msg>");
    } catch e: {
        str msg = "Error inesperado: <e>";
        json = errorToJSON(msg);
        println("[FAIL] <msg>");
    }
    writeFile(outputFile, json);
    println("[OK] JSON escrito en: <outputFile>");
}