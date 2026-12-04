// Pre-pass: split `const a=1,b=2;` into separate statements (TSTL hoists preceding statements of
// later declarators above earlier ones, which breaks declarations that depend on each other).
const ts = require("typescript");
const fs = require("fs");
const [,, inp, outp] = process.argv;
const src = fs.readFileSync(inp, "utf8");
const sf = ts.createSourceFile(inp, src, ts.ScriptTarget.ESNext, true, ts.ScriptKind.JS);
const transformer = (ctx) => {
  const visit = (node) => {
    if (ts.isBlock(node) || ts.isSourceFile(node) || ts.isCaseClause(node) || ts.isDefaultClause(node)) {
      const stmts = [];
      for (const st of node.statements) {
        const v = ts.visitNode(st, visit);
        if (ts.isVariableStatement(v) && v.declarationList.declarations.length > 1) {
          for (const d of v.declarationList.declarations) {
            stmts.push(ts.factory.createVariableStatement(v.modifiers, ts.factory.createVariableDeclarationList([d], v.declarationList.flags)));
          }
        } else stmts.push(v);
      }
      if (ts.isBlock(node)) return ts.factory.updateBlock(node, stmts);
      if (ts.isSourceFile(node)) return ts.factory.updateSourceFile(node, stmts);
      if (ts.isCaseClause(node)) return ts.factory.updateCaseClause(node, node.expression, stmts);
      return ts.factory.updateDefaultClause(node, stmts);
    }
    return ts.visitEachChild(node, visit, ctx);
  };
  return (n) => ts.visitNode(n, visit);
};
const res = ts.transform(sf, [transformer]);
const out = ts.createPrinter({ newLine: ts.NewLineKind.LineFeed }).printFile(res.transformed[0]);
fs.writeFileSync(outp, out);
