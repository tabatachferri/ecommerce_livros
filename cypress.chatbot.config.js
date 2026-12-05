// RNF0044: PostgreSQL e Ollama reais; não substitui respostas por interceptações.
const {defineConfig}=require('cypress');
const {spawnSync}=require('node:child_process');
const fs=require('node:fs');
// Entrega final: navegador e tarefas SQL compartilham o destino explícito da cópia restaurada.
const banco=process.env.LIVRARIA_DB_NOME||'ecommerce_livros_entrega_final';
if(!/^[a-zA-Z_][a-zA-Z0-9_]*$/.test(banco))throw Error('LIVRARIA_DB_NOME inválido');
function consultar(sql){
 const r=spawnSync(process.env.LIVRARIA_PSQL||'C:/Program Files/PostgreSQL/18/bin/psql.exe',
 ['-X','-w','-v','ON_ERROR_STOP=1','-h',process.env.LIVRARIA_DB_SERVIDOR||'127.0.0.1','-p',process.env.LIVRARIA_DB_PORTA||'5432','-U',process.env.LIVRARIA_DB_USUARIO||'postgres','-d',banco,'-At','-c',sql],
 {encoding:'utf8',windowsHide:true,timeout:20000,env:{...process.env,PGPASSWORD:process.env.LIVRARIA_DB_SENHA??''}});
 if(r.error)throw Error('Não foi possível executar psql: '+r.error.message);
 if(r.status!==0)throw Error(r.stderr||'Falha ao consultar PostgreSQL');
 return JSON.parse(r.stdout.trim());
}
function idValido(id){
 const numero=Number(id);
 if(!Number.isSafeInteger(numero)||numero<=0)throw Error('ID inválido');
 return numero;
}
module.exports=defineConfig({video:false,viewportWidth:1280,viewportHeight:900,
 pageLoadTimeout:180000,defaultCommandTimeout:15000,taskTimeout:30000,
 // Senha acadêmica da cópia, nunca a senha do PostgreSQL. Override não é registrado no log de digitação.
 env:{chatbotBanco:banco,chatbotSenha:process.env.LIVRARIA_CHAT_SENHA||'Entrega@2026',chatbotModelo:process.env.LIVRARIA_IA_MODELO||'livraria-hf-v1'},
 screenshotsFolder:'output/testes/chatbot/screenshots',
 e2e:{baseUrl:process.env.LIVRARIA_CHAT_BASE_URL||'http://localhost:8086',supportFile:false,specPattern:'cypress/e2e/chatbot.cy.js',
 setupNodeEvents(on){
  on('task',{
   // As tarefas continuam somente de leitura; o feedback é criado pela interface autenticada.
   'chatbot:feedback':id=>consultar(`SELECT json_build_object('quantidade',count(*),'util',bool_and(util)) FROM feedback_chat WHERE mensagem_id=${idValido(id)}`),
   'chatbot:ambiente':()=>consultar("SELECT json_build_object('banco',current_database(),'livros',(SELECT count(*) FROM livro),'clientesComCompras',(SELECT count(distinct cliente_id) FROM pedido_compra WHERE status='ENTREGUE'))"),
   'chatbot:mensagem':id=>consultar(`SELECT json_build_object('modelo',modelo,'clienteId',cliente_id) FROM mensagem_chat WHERE id=${idValido(id)}`)
  });
  on('after:run',resultado=>{
   fs.mkdirSync('output/testes/chatbot',{recursive:true});
   fs.writeFileSync('output/testes/chatbot/resultado.json',JSON.stringify(resultado,null,2));
  });
 }}});
