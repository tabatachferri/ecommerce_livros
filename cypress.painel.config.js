// Testes do painel usam servidor isolado. As respostas simuladas verificam interface, não a qualidade da IA.
const {defineConfig}=require('cypress');
module.exports=defineConfig({video:false,viewportWidth:1100,viewportHeight:700,screenshotsFolder:'output/testes/painel/screenshots',e2e:{baseUrl:'http://localhost:8084',supportFile:false,specPattern:'cypress/painel/*.cy.js'}});

