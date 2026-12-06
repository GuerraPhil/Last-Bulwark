// TSTL plugin: give untyped JavaScript (allowJs, everything `any`) JavaScript semantics in Lua.
// - bitwise ops / %            -> JS int32 / fmod helpers
// - truthiness (0, "", NaN)    -> __T()
// - || && in value positions   -> temp + if (short-circuit kept)
// - + on non-numbers           -> __ADD (string concat with JS number formatting)
// - obj[idx] on any            -> 0-based -> 1-based adjust (static for numbers, __IX for any)
// - x.length / x.method() on any -> runtime dispatch helpers
const ts = require("typescript");
const lua = require("typescript-to-lua");
const { transformInPrecedingStatementScope } = require("typescript-to-lua/dist/transformation/utils/preceding-statements");

const K = ts.SyntaxKind;
const id = (n) => lua.createIdentifier(n);
const call = (n, args) => lua.createCallExpression(id(n), args);
const num = (v) => lua.createNumericLiteral(v);

function typeOf(ctx, node) { try { return ctx.checker.getTypeAtLocation(node); } catch (e) { return undefined; } }
function flagsOf(t) { return t ? t.flags : ts.TypeFlags.Any; }
function isAnyish(t) {
  if (!t) return true;
  if (t.flags & (ts.TypeFlags.Any | ts.TypeFlags.Unknown)) return true;
  if (t.isUnion && t.isUnion()) return t.types.some(isAnyish) || !t.types.every((x) => sameKind(x, t.types[0]));
  return false;
}
function sameKind(a, b) { return kind(a) === kind(b); }
function kind(t) {
  const f = t.flags;
  if (f & ts.TypeFlags.NumberLike) return "n";
  if (f & ts.TypeFlags.StringLike) return "s";
  if (f & ts.TypeFlags.BooleanLike) return "b";
  if (f & (ts.TypeFlags.Undefined | ts.TypeFlags.Null)) return "u";
  return "o";
}
// 只按语法判断"一定是 Lua 布尔值"的表达式。不能信任 TS 推断的 boolean 类型：
// 例如 const pr=a&&!b 被推断为 boolean，但 a 为 null 时运行期值是 null 哨兵（Lua 中为真值），
// 直接用作条件会把 null 当成 true（曾导致所有按钮常驻"按下"状态）。
const CMP = new Set([K.EqualsEqualsToken, K.EqualsEqualsEqualsToken, K.ExclamationEqualsToken, K.ExclamationEqualsEqualsToken,
  K.LessThanToken, K.LessThanEqualsToken, K.GreaterThanToken, K.GreaterThanEqualsToken, K.InstanceOfKeyword, K.InKeyword]);
function isBool(ctx, node) {
  const e = skipParens(node);
  if (!e) return false;
  if (e.kind === K.TrueKeyword || e.kind === K.FalseKeyword) return true;
  if (e.kind === K.PrefixUnaryExpression && e.operator === K.ExclamationToken) return true;
  if (e.kind === K.BinaryExpression) {
    const op = e.operatorToken.kind;
    if (CMP.has(op)) return true;
    if (op === K.AmpersandAmpersandToken || op === K.BarBarToken) return isBool(ctx, e.left) && isBool(ctx, e.right);
  }
  return false;
}
function isNum(ctx, node) {
  const t = typeOf(ctx, node); if (!t) return false;
  if (t.flags & ts.TypeFlags.NumberLike) return true;
  if (t.isUnion && t.isUnion()) return t.types.every((x) => x.flags & ts.TypeFlags.NumberLike);
  return false;
}
function isStr(ctx, node) {
  const t = typeOf(ctx, node); if (!t) return false;
  if (t.flags & ts.TypeFlags.StringLike) return true;
  if (t.isUnion && t.isUnion()) return t.types.every((x) => x.flags & ts.TypeFlags.StringLike);
  return false;
}
function isArrayType(ctx, node) {
  const t = typeOf(ctx, node); if (!t || isAnyish(t)) return false;
  return ctx.checker.isArrayType(t) || ctx.checker.isTupleType(t);
}
function skipParens(n) { while (n && n.kind === K.ParenthesizedExpression) n = n.expression; return n; }

// Is `node` evaluated only for its truthiness?
function boolCtx(node) {
  let n = node, p = n.parent;
  while (p && p.kind === K.ParenthesizedExpression) { n = p; p = p.parent; }
  if (!p) return false;
  switch (p.kind) {
    case K.IfStatement: case K.WhileStatement: case K.DoStatement: return p.expression === n;
    case K.ForStatement: return p.condition === n;
    case K.ConditionalExpression: return p.condition === n;
    case K.PrefixUnaryExpression: return p.operator === K.ExclamationToken;
    case K.BinaryExpression:
      if (p.operatorToken.kind === K.AmpersandAmpersandToken || p.operatorToken.kind === K.BarBarToken) return boolCtx(p);
      return false;
  }
  return false;
}

// Truthiness of an expression as a Lua boolean
function truthy(ctx, node) {
  const e = skipParens(node);
  if (isBool(ctx, e)) return ctx.transformExpression(e);
  if (e.kind === K.BinaryExpression && (e.operatorToken.kind === K.AmpersandAmpersandToken || e.operatorToken.kind === K.BarBarToken)) {
    const l = truthy(ctx, e.left);
    const r = transformInPrecedingStatementScope(ctx, () => truthy(ctx, e.right));
    if (r.precedingStatements.length) {
      // fall back to temp form
      const tmp = id(ctx.createTempName("jb"));
      ctx.addPrecedingStatements(lua.createVariableDeclarationStatement(tmp, l));
      const isAnd = e.operatorToken.kind === K.AmpersandAmpersandToken;
      ctx.addPrecedingStatements(lua.createIfStatement(isAnd ? tmp : lua.createUnaryExpression(tmp, lua.SyntaxKind.NotOperator),
        lua.createBlock([...r.precedingStatements, lua.createAssignmentStatement(tmp, r.result)])));
      return tmp;
    }
    return lua.createBinaryExpression(l, r.result, e.operatorToken.kind === K.AmpersandAmpersandToken ? lua.SyntaxKind.AndOperator : lua.SyntaxKind.OrOperator);
  }
  if (e.kind === K.PrefixUnaryExpression && e.operator === K.ExclamationToken) {
    return lua.createUnaryExpression(truthy(ctx, e.operand), lua.SyntaxKind.NotOperator);
  }
  return ctx.transformExpression(e); // leaf visitors wrap themselves in boolean context
}
function wrapIfBool(node, ctx, expr) {
  if (!boolCtx(node) || isBool(ctx, node)) return expr;
  return call("__T", [expr]);
}

const BIT = {
  [K.BarToken]: "__BOR", [K.AmpersandToken]: "__BAND", [K.CaretToken]: "__BXOR",
  [K.LessThanLessThanToken]: "__SHL", [K.GreaterThanGreaterThanToken]: "__SHR", [K.GreaterThanGreaterThanGreaterThanToken]: "__USHR",
  [K.PercentToken]: "__MOD",
};
const BITASSIGN = {
  [K.BarEqualsToken]: "__BOR", [K.AmpersandEqualsToken]: "__BAND", [K.CaretEqualsToken]: "__BXOR",
  [K.LessThanLessThanEqualsToken]: "__SHL", [K.GreaterThanGreaterThanEqualsToken]: "__SHR",
  [K.GreaterThanGreaterThanGreaterThanEqualsToken]: "__USHR", [K.PercentEqualsToken]: "__MOD",
};

const METHODS = new Set(["push", "pop", "shift", "unshift", "map", "filter", "forEach", "sort", "indexOf", "includes", "join", "slice",
  "splice", "some", "every", "find", "findIndex", "flat", "fill", "reduce", "concat", "reverse", "toFixed", "padStart", "split",
  "replace", "startsWith", "endsWith", "repeat", "trim", "toUpperCase", "toLowerCase", "charAt", "substring", "lastIndexOf",
  "has", "get", "set", "delete", "keys", "values", "entries", "flatMap"]);

function adjustIndex(ctx, argNode) {
  const a = skipParens(argNode);
  if (a.kind === K.NumericLiteral) return num(Number(a.text) + 1);
  if (isNum(ctx, a)) return lua.createBinaryExpression(ctx.transformExpression(a), num(1), lua.SyntaxKind.AdditionOperator);
  if (isStr(ctx, a)) return ctx.transformExpression(a);
  return call("__IX", [ctx.transformExpression(a)]);
}

const plugin = {
  visitors: guardAll({
    [K.BinaryExpression]: (node, ctx) => {
      const op = node.operatorToken.kind;
      if (op === K.BarToken && skipParens(node.right).kind === K.NumericLiteral && skipParens(node.right).text === "0")
        return wrapIfBool(node, ctx, call("__TRUNC", [ctx.transformExpression(node.left)]));
      if (BIT[op]) return wrapIfBool(node, ctx, call(BIT[op], [ctx.transformExpression(node.left), ctx.transformExpression(node.right)]));
      if (BITASSIGN[op]) {
        // x op= y  ->  x = F(x, y)  (only simple targets are used in this code base)
        const synth = ts.factory.createBinaryExpression(node.left, ts.SyntaxKind.EqualsToken, node.right);
        ts.setTextRange(synth, node); synth.parent = node.parent;
        const target = ctx.transformExpression(node.left);
        const val = call(BITASSIGN[op], [ctx.transformExpression(node.left), ctx.transformExpression(node.right)]);
        ctx.addPrecedingStatements(lua.createAssignmentStatement(target, val));
        return ctx.transformExpression(node.left);
      }
      if (op === K.EqualsEqualsToken || op === K.ExclamationEqualsToken || op === K.EqualsEqualsEqualsToken || op === K.ExclamationEqualsEqualsToken) {
        const isNullish = (n) => { n = skipParens(n); return n.kind === K.NullKeyword || (n.kind === K.Identifier && n.text === "undefined"); };
        const neg = op === K.ExclamationEqualsToken || op === K.ExclamationEqualsEqualsToken;
        const loose = op === K.EqualsEqualsToken || op === K.ExclamationEqualsToken;
        let other = null, nul = null;
        if (isNullish(node.right)) { other = node.left; nul = node.right; } else if (isNullish(node.left)) { other = node.right; nul = node.left; }
        if (other) {
          const isUndef = skipParens(nul).kind !== K.NullKeyword;
          let e;
          if (loose) e = call("__ISNULL", [ctx.transformExpression(other)]);
          else e = lua.createBinaryExpression(ctx.transformExpression(other), isUndef ? lua.createNilLiteral() : id("NULL"), lua.SyntaxKind.EqualityOperator);
          return neg ? lua.createUnaryExpression(lua.createParenthesizedExpression ? lua.createParenthesizedExpression(e) : e, lua.SyntaxKind.NotOperator) : e;
        }
      }
      if (op === K.LessThanToken || op === K.GreaterThanToken || op === K.LessThanEqualsToken || op === K.GreaterThanEqualsToken) {
        if (!(isNum(ctx, node.left) && isNum(ctx, node.right)) && !(isStr(ctx, node.left) && isStr(ctx, node.right))) {
          const nm = { [K.LessThanToken]: "__LT", [K.GreaterThanToken]: "__GT", [K.LessThanEqualsToken]: "__LE", [K.GreaterThanEqualsToken]: "__GE" }[op];
          return call(nm, [ctx.transformExpression(node.left), ctx.transformExpression(node.right)]);
        }
      }
      if (op === K.PlusToken) {
        if (isNum(ctx, node.left) && isNum(ctx, node.right)) return ctx.superTransformExpression(node);
        if (isStr(ctx, node.left) && isStr(ctx, node.right)) return ctx.superTransformExpression(node);
        return wrapIfBool(node, ctx, call("__ADD", [ctx.transformExpression(node.left), ctx.transformExpression(node.right)]));
      }
      if (op === K.PlusEqualsToken) {
        if (isNum(ctx, node.left) && isNum(ctx, node.right)) return ctx.superTransformExpression(node);
        const target = ctx.transformExpression(node.left);
        const val = call("__ADD", [ctx.transformExpression(node.left), ctx.transformExpression(node.right)]);
        ctx.addPrecedingStatements(lua.createAssignmentStatement(target, val));
        return ctx.transformExpression(node.left);
      }
      if (op === K.AmpersandAmpersandToken || op === K.BarBarToken) {
        if (boolCtx(node)) return truthy(ctx, node);
        // value context
        const isAnd = op === K.AmpersandAmpersandToken;
        const left = ctx.transformExpression(node.left);
        const tmp = id(ctx.createTempName(isAnd ? "ja" : "jo"));
        ctx.addPrecedingStatements(lua.createVariableDeclarationStatement(tmp, left));
        const r = transformInPrecedingStatementScope(ctx, () => ctx.transformExpression(node.right));
        const test = call("__T", [tmp]);
        ctx.addPrecedingStatements(lua.createIfStatement(isAnd ? test : lua.createUnaryExpression(test, lua.SyntaxKind.NotOperator),
          lua.createBlock([...r.precedingStatements, lua.createAssignmentStatement(tmp, r.result)])));
        return tmp;
      }
      return wrapIfBool(node, ctx, ctx.superTransformExpression(node));
    },
    [K.PrefixUnaryExpression]: (node, ctx) => {
      if (node.operator === K.ExclamationToken) return lua.createUnaryExpression(truthy(ctx, node.operand), lua.SyntaxKind.NotOperator);
      if (node.operator === K.TildeToken) return call("__BNOT", [ctx.transformExpression(node.operand)]);
      return wrapIfBool(node, ctx, ctx.superTransformExpression(node));
    },
    [K.NullKeyword]: (node, ctx) => wrapIfBool(node, ctx, id("NULL")),
    [K.ConditionalExpression]: (node, ctx) => wrapIfBool(node, ctx, ctx.superTransformExpression(node)),
    [K.Identifier]: (node, ctx) => wrapIfBool(node, ctx, ctx.superTransformExpression(node)),
    [K.NumericLiteral]: (node, ctx) => wrapIfBool(node, ctx, ctx.superTransformExpression(node)),
    [K.ElementAccessExpression]: (node, ctx) => {
      if (isArrayType(ctx, node.expression)) {
        if (isNum(ctx, node.argumentExpression)) return wrapIfBool(node, ctx, ctx.superTransformExpression(node));
        return wrapIfBool(node, ctx, lua.createTableIndexExpression(ctx.transformExpression(node.expression), adjustIndex(ctx, node.argumentExpression)));
      }
      const objT = typeOf(ctx, node.expression);
      if (objT && !isAnyish(objT) && !(objT.flags & ts.TypeFlags.Object)) return wrapIfBool(node, ctx, ctx.superTransformExpression(node));
      // strings: s[i]
      if (isStr(ctx, node.expression)) return call("__CHAR", [ctx.transformExpression(node.expression), ctx.transformExpression(node.argumentExpression)]);
      const obj = ctx.transformExpression(node.expression);
      return wrapIfBool(node, ctx, lua.createTableIndexExpression(obj, adjustIndex(ctx, node.argumentExpression)));
    },
    [K.PropertyAccessExpression]: (node, ctx) => {
      if (node.name.text === "length") {
        const t = typeOf(ctx, node.expression);
        if (!isArrayType(ctx, node.expression) && !isStr(ctx, node.expression)) return wrapIfBool(node, ctx, call("__LEN", [ctx.transformExpression(node.expression)]));
      }
      return wrapIfBool(node, ctx, ctx.superTransformExpression(node));
    },
    [K.CallExpression]: (node, ctx) => {
      const ex = node.expression;
      if (ex.kind === K.PropertyAccessExpression && METHODS.has(ex.name.text)) {
        const t = typeOf(ctx, ex.expression);
        const tn = t ? ctx.checker.typeToString(t) : "any";
        const known = isArrayType(ctx, ex.expression) || isStr(ctx, ex.expression) || /^(Map|Set|WeakMap|ReadonlyMap)</.test(tn) || (t && t.flags & ts.TypeFlags.NumberLike);
        const builtin = ex.expression.kind === K.Identifier && ["Object", "Math", "JSON", "Array", "Number", "String", "console", "Promise", "Symbol"].includes(ex.expression.text);
        if (!known && !builtin && !/Constructor$/.test(tn) && ex.expression.kind !== K.ThisKeyword) {
          const recv = ctx.transformExpression(ex.expression);
          const args = node.arguments.map((a) => a.kind === K.SpreadElement ? call("table.unpack", [ctx.transformExpression(a.expression)]) : ctx.transformExpression(a));
          return wrapIfBool(node, ctx, call("__CM", [recv, lua.createStringLiteral(ex.name.text), ...args]));
        }
      }
      return wrapIfBool(node, ctx, ctx.superTransformExpression(node));
    },
  }),
};
function guardAll(vs) {
  const busy = new Set();
  const out = {};
  for (const k of Object.keys(vs)) {
    const f = vs[k];
    out[k] = (node, ctx) => {
      if (busy.has(node)) return ctx.superTransformExpression(node);
      busy.add(node);
      try { return f(node, ctx); } finally { busy.delete(node); }
    };
  }
  return out;
}

// Assignments to element access / .length on any need the same index rules; TSTL routes assignment
// targets through the ElementAccessExpression visitor, so nothing extra is needed for obj[i] = v.
module.exports = plugin;
