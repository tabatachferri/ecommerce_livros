// Intervenção: testes reais de navegador em banco isolado, com relatório de execução persistido.
const { defineConfig } = require('cypress');
const fs = require('node:fs');
const path = require('node:path');

module.exports = defineConfig({
  video: true,
  screenshotsFolder: 'output/testes/screenshots',
  videosFolder: 'output/testes/videos',
  viewportWidth: 1280,
  viewportHeight: 900,
  e2e: {
    baseUrl: 'http://localhost:8081',
    supportFile: 'cypress/support/e2e.js',
    specPattern: 'cypress/e2e/**/*.cy.js',
    // Gráfico e chat real têm executores PostgreSQL próprios e tarefas SQL; não rodam na regressão H2.
    excludeSpecPattern: ['cypress/e2e/grafico.cy.js', 'cypress/e2e/chatbot.cy.js'],
    setupNodeEvents(on) {
      // Intervenção: guarda totais e nomes RF/RN para apresentação sem depender de demonstração manual.
      on('after:run', (results) => {
        fs.mkdirSync('output/testes', { recursive: true });
        fs.writeFileSync(path.join('output/testes', 'resultado.json'), JSON.stringify(results, null, 2));
      });
    },
  },
});
