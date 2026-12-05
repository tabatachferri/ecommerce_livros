// Intervenção RF0055/RNF0043: consulta sem cache e gráfico de linhas por mês com uma cor e legenda por categoria.
(() => {
  const form=document.querySelector('#filtros-historico'), result=document.querySelector('#resultado-historico');
  const svg=document.querySelector('#grafico-historico'), error=document.querySelector('#erro-historico');
  // Intervenção RNF0011: prepara uma vez o formatador monetário e o reutiliza em eixos, pontos e tabela.
  const formatoReais=new Intl.NumberFormat('pt-BR',{style:'currency',currency:'BRL'});
  const reais=n=>formatoReais.format(n);
  const node=(tag,attrs,text)=>{const e=document.createElementNS('http://www.w3.org/2000/svg',tag);Object.entries(attrs).forEach(([k,v])=>e.setAttribute(k,v));if(text!==undefined)e.textContent=text;svg.append(e);return e;};
  const cell=(row,text,tag='td')=>{const e=document.createElement(tag);e.textContent=text;row.append(e);};
  function draw(data) {
    // Intervenção: uma nova consulta não conserva o tooltip do resultado anterior.
    document.querySelector('#valor-ponto-historico').hidden=true;
    svg.replaceChildren(); document.querySelector('#legenda-historico').replaceChildren();
    const max=Math.max(1,...data.series.flatMap(s=>s.valores)), x=i=>105+(data.meses.length===1?410:i*820/(data.meses.length-1)), y=v=>350-v/max*290;
    node('line',{x1:105,y1:60,x2:105,y2:350,stroke:'#333'});node('line',{x1:105,y1:350,x2:940,y2:350,stroke:'#333'});
    node('text',{x:20,y:25,fill:'#111'},'Vendas (R$)');node('text',{x:470,y:420,fill:'#111'},'Mês/ano');
    for(let i=0;i<=4;i++){node('text',{x:4,y:y(max*i/4)+5,fill:'#111','font-size':14},reais(max*i/4));}
    data.meses.forEach((m,i)=>node('text',{x:x(i),y:380,'text-anchor':'middle','font-size':14,fill:'#111'},m));
    data.series.forEach((s,k)=>{
      const color=`hsl(${Math.round(k*137.508)%360} 70% 35%)`;
      node('polyline',{points:s.valores.map((v,i)=>`${x(i)},${y(v)}`).join(' '),fill:'none',stroke:color,'stroke-width':3,'data-categoria':s.categoria});
      s.valores.forEach((v,i)=>{const dot=node('circle',{cx:x(i),cy:y(v),r:4,fill:color});const title=document.createElementNS(svg.namespaceURI,'title');title.textContent=`${s.categoria}: ${data.meses[i]} ${reais(v)}`;dot.append(title);
        // Intervenção RNF0046: exibe valor monetário exato no hover/foco, verificável na interface.
        dot.setAttribute('tabindex','0');dot.setAttribute('data-ponto-categoria',s.categoria);
        const tooltip=document.querySelector('#valor-ponto-historico');
        const mostrar=()=>{tooltip.textContent=title.textContent;tooltip.hidden=false;};
        const ocultar=()=>{tooltip.hidden=true;};
        dot.addEventListener('mouseenter',mostrar);dot.addEventListener('focus',mostrar);dot.addEventListener('mouseleave',ocultar);dot.addEventListener('blur',ocultar);});
      const legend=document.createElement('span');legend.textContent=s.categoria;legend.style.cssText=`color:${color};margin-right:24px;font-weight:bold`;document.querySelector('#legenda-historico').append(legend);
    });
    const head=document.querySelector('[data-cy=tabela-historico] thead'), body=document.querySelector('[data-cy=tabela-historico] tbody');head.replaceChildren();body.replaceChildren();
    const hr=document.createElement('tr');cell(hr,'Mês/ano','th');data.series.forEach(s=>cell(hr,s.categoria,'th'));head.append(hr);
    data.meses.forEach((m,i)=>{const row=document.createElement('tr');row.dataset.mes=m;cell(row,m);data.series.forEach(s=>{cell(row,reais(s.valores[i]));row.lastChild.dataset.categoria=s.categoria;row.lastChild.dataset.valor=s.valores[i];});body.append(row);});
    document.querySelector('#situacao-historico').textContent=data.series.every(s=>s.valores.every(v=>Number(v)===0))?'Sem vendas ENTREGUE para os filtros informados.':'Consulta concluída.';
  }
  form.addEventListener('submit',async event=>{
    event.preventDefault();error.textContent='';result.hidden=true;svg.replaceChildren();
    const begin=performance.now();const button=form.querySelector('button');button.disabled=true;
    try {
      const response=await fetch('/admin/grafico/dados?'+new URLSearchParams(new FormData(form)),{cache:'no-store'});
      const respostaRecebida=performance.now();
      if(!response.ok){let body={};try{body=await response.json();}catch{} throw new Error(body.erro||'Não foi possível consultar. Confira o acesso e as datas.');}
      const data=await response.json();const dadosLidos=performance.now();draw(data);result.hidden=false;
      // Intervenção RNF0011: mede também consulta HTTP, leitura da resposta e atualização do gráfico no navegador.
      const fim=performance.now();result.dataset.tempoMs=(fim-begin).toFixed(2);
      // Intervenção RNF0011: discrimina os tempos para diagnosticar a primeira consulta sem alterar o limite do teste.
      result.dataset.tempoHttpMs=(respostaRecebida-begin).toFixed(2);
      result.dataset.tempoLeituraMs=(dadosLidos-respostaRecebida).toFixed(2);
      result.dataset.tempoDesenhoMs=(fim-dadosLidos).toFixed(2);
      result.dataset.tempoServidor=response.headers.get('Server-Timing')||'';
    } catch(e) {error.textContent=e.message;} finally {button.disabled=false;}
  });
})();
