// Escopo com modelo real e banco H2 isolado. Não executar contra o banco principal.
const {defineConfig}=require('cypress');const fs=require('node:fs');
module.exports=defineConfig({video:false,viewportWidth:1100,viewportHeight:700,defaultCommandTimeout:120000,responseTimeout:180000,pageLoadTimeout:180000,screenshotsFolder:'output/testes/chatbot-escopo/screenshots',
 e2e:{baseUrl:'http://localhost:8084',supportFile:false,specPattern:'cypress/chatbot-escopo/*.cy.js',setupNodeEvents(on){on('after:run',r=>{fs.mkdirSync('output/testes/chatbot-escopo',{recursive:true});fs.writeFileSync('output/testes/chatbot-escopo/resultado.json',JSON.stringify(r,null,2));});}}});
