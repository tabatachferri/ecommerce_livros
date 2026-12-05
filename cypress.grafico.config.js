// Intervenção RF0055: executor exclusivo do gráfico, PostgreSQL local isolado e oráculo SQL somente de leitura.
const {defineConfig}=require('cypress');
const {spawnSync}=require('node:child_process');
const fs=require('node:fs');
function sql(text){
 const psql=process.env.LIVRARIA_PSQL||'C:/Program Files/PostgreSQL/18/bin/psql.exe';
 const r=spawnSync(psql,['-X','-w','-h','127.0.0.1','-p','55432','-U','livraria_teste','-d','livraria_grafico_e2e','-At','-c',text],{encoding:'utf8',windowsHide:true});
 if(r.status!==0)throw new Error(r.stderr||'Falha no oráculo PostgreSQL');return JSON.parse(r.stdout.trim());
}
module.exports=defineConfig({video:false,viewportWidth:1280,viewportHeight:900,
 videosFolder:'output/testes/grafico/videos',screenshotsFolder:'output/testes/grafico/screenshots',
 e2e:{baseUrl:'http://localhost:8082',supportFile:'cypress/support/e2e.js',specPattern:['cypress/e2e/grafico.cy.js','cypress/grafico-extra/periodo-final.cy.js'],
 setupNodeEvents(on){
  on('task',{
   'grafico:ambiente':()=>sql("SELECT json_build_object('banco',current_database(),'sgbd',version(),'pedidos',(SELECT count(*) FROM pedido_compra))"),
   // Intervenção: consulta independente do endpoint, com outra expressão de agrupamento e valores persistidos.
   'grafico:oracle':()=>sql(`SELECT coalesce(json_agg(t),'[]'::json) FROM (
    SELECT to_char(p.data_hora,'MM/YYYY') AS mes,c.categoria,sum(i.quantidade*i.preco_unitario)::numeric AS valor
    FROM pedido_compra p JOIN item_pedido i ON i.pedido_id=p.id JOIN item_pedido_categoria c ON c.item_pedido_id=i.id
    WHERE p.status='ENTREGUE' AND p.data_hora>='2026-01-01' AND p.data_hora<'2026-04-01'
    GROUP BY 1,2 ORDER BY 1,2) t`)
  });
  on('after:run',results=>{fs.mkdirSync('output/testes/grafico',{recursive:true});fs.writeFileSync('output/testes/grafico/resultado.json',JSON.stringify(results,null,2));});
 }}});
