import {readFileSync,writeFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {pathToFileURL} from 'node:url';

/* Independent, intentionally restricted AttoLang scalar LLVM frontend.
 * This is NOT oreslang-llvmc. Fails closed for every unsupported construct.
 * Grammar: pub fnc f(int a, ...) : int { STATEMENTS return EXPR; }
 * Statements: const/int/mut bindings, set, if/else, while.
 * Expressions: checked i64 literals, params, calls, (), checked + - * / %,
 * comparisons (yield i64 0/1), && and || (eager, both sides evaluated).
 * Each function may have up to 16 bindings (params + locals), 8 params each,
 * 8192 source bytes, expression depth <= 32, statement nesting <= 8.
 * Max 16 functions. return is the single final statement of each function.
 */
const MAX=(1n<<63n)-1n;
const MIN=-(1n<<63n);
function fail(message){throw new SyntaxError('atto-llvm-scalar: '+message);}
function lex(source){
  if(typeof source!=='string' || Buffer.byteLength(source,'utf8')>8192 ||
     !source.trim())fail('source quota or empty source');
  const out=[],rx=/\s+|\/\/[^\n]*|==|!=|<=|>=|&&|\|\||[A-Za-z_][A-Za-z_0-9]*|[0-9]+|[():;,={}+\-*/%<>!&|]/gy;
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
const KEYWORDS=['pub','fnc','int','return','define','module','end','val','let','mut','const','set','if','else','while'];
class Parser {
  constructor(tokens){this.tokens=tokens;this.index=0;}
  peek(){return this.tokens[this.index];}
  take(){return this.tokens[this.index++];}
  expect(x){if(this.take()!==x)fail('expected '+x+' at token '+(this.index-1));}
  name(n=this.take()){
    if(!/^[A-Za-z_][A-Za-z_0-9]*$/.test(n) || KEYWORDS.includes(n))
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
    const prec={'||':1,'&&':2,'==':3,'!=':3,'<':3,'<=':3,'>':3,'>=':3,'+':4,'-':4,'*':5,'/':5,'%':5};
    let lhs=this.atom(depth);
    while(this.peek() in prec){
      const op=this.peek(),p=prec[op];
      if(p<min)break;
      this.take();
      lhs={kind:'bin',op,left:lhs,right:this.expr(p+1,depth+1)};
    }
    return lhs;
  }
  statement(depth){
    if(depth>8)fail('statement nesting quota');
    const t=this.peek();
    if(t==='const'||t==='int'||t==='mut'){
      const binding=this.take();
      if(this.peek()==='int')this.take();
      const name=this.name();
      this.expect('=');const value=this.expr(0,0);this.expect(';');
      return {kind:binding==='mut'?'mut':'const',name,value};
    }
    if(t==='set'){
      this.take();const name=this.name();
      this.expect('=');const value=this.expr(0,0);this.expect(';');
      return {kind:'set',name,value};
    }
    if(t==='if'){
      this.take();const cond=this.expr(0,0);this.expect('{');
      const then=this.block(depth+1);
      let els=null;
      if(this.peek()==='else'){this.take();this.expect('{');els=this.block(depth+1);}
      return {kind:'if',cond,then,els};
    }
    if(t==='while'){
      this.take();const cond=this.expr(0,0);this.expect('{');
      return {kind:'while',cond,body:this.block(depth+1)};
    }
    fail('unsupported statement: '+t);
  }
  block(depth){
    const stmts=[];
    while(this.peek()!=='}'){
      if(this.peek()==='return')fail('return must be the final statement of a function');
      stmts.push(this.statement(depth));
    }
    this.expect('}');
    return stmts;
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
          else {param=this.name(first);this.expect(':');this.expect('int');}
          if(params.includes(param))fail('duplicate parameter');
          params.push(param);
          if(this.peek()!==',')break;
          this.take();
        }
      }
      this.expect(')');this.expect(':');this.expect('int');
      this.expect('{');
      const stmts=[];
      while(this.peek()!=='return')stmts.push(this.statement(0));
      this.expect('return');
      const expression=this.expr(0,0);
      this.expect(';');this.expect('}');
      if(defs.has(name))fail('duplicate function');
      defs.set(name,{params,stmts,expression});
    }
    if(!defs.has('main') || defs.get('main').params.length!==0)
      fail('main() required');
    return defs;
  }
}
function calls(ast,defs,visible,edges){
  if(ast.kind==='const')return;
  if(ast.kind==='param'){
    if(!visible.has(ast.name))fail('unknown parameter '+ast.name);
    return;
  }
  if(ast.kind==='bin'){
    calls(ast.left,defs,visible,edges);calls(ast.right,defs,visible,edges);return;
  }
  if(!defs.has(ast.name))fail('unknown function '+ast.name);
  if(ast.name==='main')fail('main() cannot be a subcall');
  if(defs.get(ast.name).params.length!==ast.args.length)fail('call arity mismatch');
  edges.add(ast.name);
  for(const a of ast.args)calls(a,defs,visible,edges);
}
function validateBlock(stmts,defs,visible,edges,topLevel){
  const scope=topLevel?visible:new Set(visible);
  for(const s of stmts){
    if(s.kind==='const'||s.kind==='mut'){
      if(scope.has(s.name))fail('duplicate or shadowed local binding');
      if(scope.size>=16)fail('local binding quota');
      calls(s.value,defs,scope,edges);
      scope.add(s.name);
    } else if(s.kind==='set'){
      if(!scope.has(s.name))fail('set of unknown binding '+s.name);
      // set targets are checked against mutability in a second pass below
      calls(s.value,defs,scope,edges);
    } else if(s.kind==='if'){
      calls(s.cond,defs,scope,edges);
      validateBlock(s.then,defs,scope,edges,false);
      if(s.els)validateBlock(s.els,defs,scope,edges,false);
    } else if(s.kind==='while'){
      calls(s.cond,defs,scope,edges);
      validateBlock(s.body,defs,scope,edges,false);
    }
  }
  return scope;
}
function mutNames(stmts,into=new Set()){
  for(const s of stmts){
    if(s.kind==='mut')into.add(s.name);
    if(s.kind==='if'){mutNames(s.then,into);if(s.els)mutNames(s.els,into);}
    if(s.kind==='while')mutNames(s.body,into);
  }
  return into;
}
function validate(defs){
  const graph=new Map();
  for(const [name,def] of defs){
    const edge=new Set();
    const visible=new Map(def.params.map(p=>[p,'param']));
    const muts=mutNames(def.stmts);
    // set targets must be mut locals declared somewhere in this function
    const checkSets=(stmts)=>{
      for(const s of stmts){
        if(s.kind==='set' && !muts.has(s.name))fail('set of non-mutable binding '+s.name);
        if(s.kind==='if'){checkSets(s.then);if(s.els)checkSets(s.els);}
        if(s.kind==='while')checkSets(s.body);
      }
    };
    checkSets(def.stmts);
    const scope=validateBlock(def.stmts,defs,new Set(def.params),edge,true);
    calls(def.expression,defs,scope,edge);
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
  const muts=mutNames(def.stmts);
  const bindings=new Map(params.map((p,i)=>[p,{kind:'ssa',value:'%arg'+i}]));
  for(const m of muts)bindings.set(m,{kind:'alloca',slot:'%mut_'+m});
  let counter=0;
  function unique(prefix){return prefix+(++counter);}
  function block(label){lines.push(label+':');}
  function expression(ast){
    if(ast.kind==='const')return ast.n.toString();
    if(ast.kind==='param'){
      const b=bindings.get(ast.name);
      if(b.kind==='ssa')return b.value;
      const v='%'+unique('load');
      lines.push('  '+v+' = load i64, ptr '+b.slot);
      return v;
    }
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
    if(ast.op==='%'){
      const tag=unique('rem'),p='%'+tag;
      lines.push('  '+p+'_zero = icmp eq i64 '+right+', 0');
      lines.push('  br i1 '+p+'_zero, label %'+tag+'_trap, label %'+tag+'_ok');
      lines.push(tag+'_trap:','  call void @llvm.trap()','  unreachable',tag+'_ok:');
      lines.push('  '+p+'_v = srem i64 '+left+', '+right);
      return p+'_v';
    }
    if(['==','!=','<','<=','>','>='].includes(ast.op)){
      const pred={'==':'eq','!=':'ne','<':'slt','<=':'sle','>':'sgt','>=':'sge'}[ast.op];
      const c='%'+unique('cmp'),v='%'+unique('cmpv');
      lines.push('  '+c+' = icmp '+pred+' i64 '+left+', '+right);
      lines.push('  '+v+' = zext i1 '+c+' to i64');
      return v;
    }
    if(ast.op==='&&'||ast.op==='||'){
      const l='%'+unique('bool'),r='%'+unique('bool'),c='%'+unique('bool'),v='%'+unique('boolv');
      lines.push('  '+l+' = icmp ne i64 '+left+', 0');
      lines.push('  '+r+' = icmp ne i64 '+right+', 0');
      lines.push('  '+c+' = '+(ast.op==='&&'?'and':'or')+' i1 '+l+', '+r);
      lines.push('  '+v+' = zext i1 '+c+' to i64');
      return v;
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
  function statements(stmts){
    for(const s of stmts){
      if(s.kind==='const'){
        bindings.set(s.name,{kind:'ssa',value:expression(s.value)});
      } else if(s.kind==='mut'){
        lines.push('  store i64 '+expression(s.value)+', ptr '+bindings.get(s.name).slot);
      } else if(s.kind==='set'){
        lines.push('  store i64 '+expression(s.value)+', ptr '+bindings.get(s.name).slot);
      } else if(s.kind==='if'){
        const cond=expression(s.cond);
        const thenL=unique('if_then'),elseL=unique('if_else'),mergeL=unique('if_merge');
        const c='%'+unique('cond');
        lines.push('  '+c+' = icmp ne i64 '+cond+', 0');
        lines.push('  br i1 '+c+', label %'+thenL+', label %'+(s.els?elseL:mergeL));
        block(thenL);statements(s.then);
        lines.push('  br label %'+mergeL);
        if(s.els){block(elseL);statements(s.els);lines.push('  br label %'+mergeL);}
        block(mergeL);
      } else if(s.kind==='while'){
        const condL=unique('while_cond'),bodyL=unique('while_body'),exitL=unique('while_exit');
        lines.push('  br label %'+condL);
        block(condL);
        const cond=expression(s.cond);
        const c='%'+unique('cond');
        lines.push('  '+c+' = icmp ne i64 '+cond+', 0');
        lines.push('  br i1 '+c+', label %'+bodyL+', label %'+exitL);
        block(bodyL);statements(s.body);
        lines.push('  br label %'+condL);
        block(exitL);
      }
    }
  }
  block('entry');
  for(const m of muts)lines.push('  '+bindings.get(m).slot+' = alloca i64');
  statements(def.stmts);
  lines.push('  ret i64 '+expression(def.expression));
  return 'define i64 @atto_fn_'+name+'('+
    params.map((_,i)=>'i64 %arg'+i).join(', ')+') {\n'+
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
