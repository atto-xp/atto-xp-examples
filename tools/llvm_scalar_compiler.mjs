import {readFileSync,writeFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {pathToFileURL} from 'node:url';

/* Independent, intentionally restricted AttoLang scalar LLVM frontend.
 * This is NOT oreslang-llvmc. Fails closed for every unsupported construct.
 * Grammar: pub fnc f(int a, ...) : int { return EXPR; }
 * Expressions: checked i64 literals, params, calls, (), +, -, *, / (checked signed quotient).
 * Each function may have up to 16 immutable `const` or type-first `int` locals before return.
 * Max 16 functions, 8 params each, 8192 source bytes, depth <= 32.
 */
const MAX=(1n<<63n)-1n;
const MIN=-(1n<<63n);
function fail(message){throw new SyntaxError('atto-llvm-scalar: '+message);}
function lex(source){
  if(typeof source!=='string' || Buffer.byteLength(source,'utf8')>8192 ||
     !source.trim())fail('source quota or empty source');
  const out=[],rx=/\s+|\/\/[^\n]*|[A-Za-z_][A-Za-z_0-9]*|[0-9]+|[():;,={}+\-*/]/gy;
  let offset=0;
  while(offset<source.length) {
    rx.lastIndex=offset;
    const match=rx.exec(source);
    if(!match)fail('unsupported token at character '+offset);
    const token=match[0];
    if(!/^\s/.test(token) && !token.startsWith('//'))out.push(token);
    if(out.length>2048)fail('token quota');
    offset=rx.lastIndex;
  }
  out.push('<EOF>');
  return out;
}
class Parser {
  constructor(tokens){this.tokens=tokens;this.index=0;}
  peek(){return this.tokens[this.index];}
  take(){return this.tokens[this.index++];}
  expect(x){if(this.take()!==x)fail('expected '+x+' at token '+(this.index-1));}
  name(n=this.take()){
    if(!/^[A-Za-z_][A-Za-z_0-9]*$/.test(n) ||
       ['pub','fnc','int','return','define','module','end','val','let','mut','const','set'].includes(n))
      fail('invalid identifier');
    return n;
  }
  atom(depth){
    if(depth>32)fail('expression nesting quota');
    if(this.peek()==='('){
      this.take();const e=this.expr(0,depth+1);this.expect(')');return e;
    }
    if(this.peek()==='-'){
      this.take();
      const next=this.peek();
      if(/^[0-9]+$/.test(next)){
        this.take();const n=-BigInt(next);
        if(n<MIN)fail('literal out of signed i64 range');
        return {kind:'const',n};
      }
      return {kind:'bin',op:'-',left:{kind:'const',n:0n},right:this.atom(depth+1)};
    }
    const word=this.take();
    if(/^[0-9]+$/.test(word)){
      const n=BigInt(word);
      if(n>MAX)fail('literal out of signed i64 range');
      return {kind:'const',n};
    }
    if(!/^[A-Za-z_][A-Za-z_0-9]*$/.test(word))fail('expected scalar expression');
    if(this.peek()!=='(')return {kind:'param',name:word};
    this.take();
    const args=[];
    if(this.peek()!==')'){
      while(true){
        if(args.length===8)fail('call argument quota');
        args.push(this.expr(0,depth+1));
        if(this.peek()!==',')break;
        this.take();
      }
    }
    this.expect(')');
    return {kind:'call',name:word,args};
  }
  expr(min,depth){
    if(depth>32)fail('expression nesting quota');
    let lhs=this.atom(depth);
    while(['+','-','*','/'].includes(this.peek())){
      const op=this.peek(),prec=(op==='*'||op==='/')?2:1;
      if(prec<min)break;
      this.take();
      lhs={kind:'bin',op,left:lhs,right:this.expr(prec+1,depth+1)};
    }
    return lhs;
  }
  file(){
    const defs=new Map();
    while(this.peek()!=='<EOF>'){
      if(defs.size===16)fail('function quota');
      this.expect('pub');this.expect('fnc');
      const name=this.name();this.expect('(');
      const params=[];
      if(this.peek()!==')'){
        while(true){
          if(params.length===8)fail('parameter quota');
          const first=this.take();
          let param;
          if(first==='int')param=this.name();
          else {
            param=this.name(first);this.expect(':');this.expect('int');
          }
          if(params.includes(param))fail('duplicate parameter');
          params.push(param);
          if(this.peek()!==',')break;
          this.take();
        }
      }
      this.expect(')');this.expect(':');this.expect('int');
      this.expect('{');
      const locals=[];
      while(['const','int'].includes(this.peek())){
        const binding=this.take();
        if(binding==='const' && this.peek()==='int')this.take();
        if(locals.length===16)fail('local binding quota');
        const local=this.name();
        if(params.includes(local)||locals.some(l=>l.name===local))
          fail('duplicate or shadowed local binding');
        this.expect('=');
        const value=this.expr(0,0);
        this.expect(';');
        locals.push({name:local,value});
      }
      this.expect('return');
      const expression=this.expr(0,0);
      this.expect(';');this.expect('}');
      if(defs.has(name))fail('duplicate function');
      defs.set(name,{params,locals,expression});
    }
    if(!defs.has('main') || defs.get('main').params.length!==0)
      fail('main() required');
    return defs;
  }
}
function calls(ast,defs,params,edges){
  if(ast.kind==='const')return;
  if(ast.kind==='param'){
    if(!params.includes(ast.name))fail('unknown parameter '+ast.name);
    return;
  }
  if(ast.kind==='bin'){
    calls(ast.left,defs,params,edges);calls(ast.right,defs,params,edges);return;
  }
  if(!defs.has(ast.name))fail('unknown function '+ast.name);
  if(ast.name==='main')fail('main() cannot be a subcall');
  if(defs.get(ast.name).params.length!==ast.args.length)fail('call arity mismatch');
  edges.add(ast.name);
  for(const a of ast.args)calls(a,defs,params,edges);
}
function validate(defs){
  const graph=new Map();
  for(const [name,def] of defs){
    const edge=new Set();
    const visible=[...def.params];
    for(const local of def.locals){
      calls(local.value,defs,visible,edge);
      visible.push(local.name);
    }
    calls(def.expression,defs,visible,edge);
    graph.set(name,edge);
  }
  const done=new Set(),visiting=new Set();
  function dfs(n){
    if(visiting.has(n))fail('recursive or cyclic call graph');
    if(done.has(n))return;
    visiting.add(n);
    for(const k of graph.get(n))dfs(k);
    visiting.delete(n);done.add(n);
  }
  for(const n of graph.keys())dfs(n);
}
function emitFn(name,def){
  const lines=[],params=def.params;
  const bindings=new Map(params.map((p,i)=>[p,'%arg'+i]));
  let counter=0;
  function unique(prefix){return prefix+(++counter);}
  function expression(ast){
    if(ast.kind==='const')return ast.n.toString();
    if(ast.kind==='param')return bindings.get(ast.name);
    if(ast.kind==='call'){
      const args=ast.args.map(a=>'i64 '+expression(a));
      const v='%'+unique('call');
      lines.push('  '+v+' = call i64 @atto_fn_'+ast.name+'('+args.join(', ')+')');
      return v;
    }
    const left=expression(ast.left),right=expression(ast.right);
    if(ast.op==='/'){
      const tag=unique('div'),p='%'+tag;
      lines.push('  '+p+'_zero = icmp eq i64 '+right+', 0');
      lines.push('  '+p+'_min = icmp eq i64 '+left+', -9223372036854775808');
      lines.push('  '+p+'_negone = icmp eq i64 '+right+', -1');
      lines.push('  '+p+'_overflow = and i1 '+p+'_min, '+p+'_negone');
      lines.push('  '+p+'_bad = or i1 '+p+'_zero, '+p+'_overflow');
      lines.push('  br i1 '+p+'_bad, label %'+tag+'_trap, label %'+tag+'_ok');
      lines.push(tag+'_trap:','  call void @llvm.trap()','  unreachable',tag+'_ok:');
      lines.push('  '+p+'_v = sdiv i64 '+left+', '+right);
      return p+'_v';
    }
    const op={'+':'sadd','-':'ssub','*':'smul'}[ast.op];
    const tag=unique('checked'),pair='%'+tag;
    const value='%'+tag+'_v',overflow='%'+tag+'_o';
    const failLabel=tag+'_trap',okLabel=tag+'_ok';
    lines.push('  '+pair+' = call { i64, i1 } @llvm.'+op+
      '.with.overflow.i64(i64 '+left+', i64 '+right+')');
    lines.push('  '+value+' = extractvalue { i64, i1 } '+pair+', 0');
    lines.push('  '+overflow+' = extractvalue { i64, i1 } '+pair+', 1');
    lines.push('  br i1 '+overflow+', label %'+failLabel+', label %'+okLabel);
    lines.push(failLabel+':','  call void @llvm.trap()','  unreachable',okLabel+':');
    return value;
  }
  for(const local of def.locals)bindings.set(local.name,expression(local.value));
  const result=expression(def.expression);
  lines.push('  ret i64 '+result);
  return 'define i64 @atto_fn_'+name+'('+
    params.map((_,i)=>'i64 %arg'+i).join(', ')+') {\nentry:\n'+
    lines.join('\n')+'\n}';
}
export function compileAttoScalar(source){
  const parser=new Parser(lex(source));
  const defs=parser.file();
  validate(defs);
  const declarations=[
    'declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64)',
    'declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64)',
    'declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64)',
    'declare void @llvm.trap()'
  ];
  const bodies=[...defs].map(([n,d])=>emitFn(n,d));
  return [
    '; Generated from AttoLang restricted scalar syntax, NOT official oreslang-llvmc.',
    ...declarations,...bodies,
    'define i32 @main() {\nentry:\n  %result = call i64 @atto_fn_main()\n  %exit = trunc i64 %result to i32\n  ret i32 %exit\n}',
    ''
  ].join('\n\n');
}
if(process.argv[1] && import.meta.url===pathToFileURL(resolve(process.argv[1])).href){
  try{
    if(process.argv.length!==4)fail('usage: node llvm_scalar_compiler.mjs src.atto output.ll');
    const source=readFileSync(process.argv[2],'utf8');
    const ir=compileAttoScalar(source);
    writeFileSync(process.argv[3],ir,{flag:'wx'});
  }catch(error){
    process.stderr.write(String(error.message||error)+'\n');
    process.exitCode=2;
  }
}
