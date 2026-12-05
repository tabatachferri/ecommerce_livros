// Execução portátil; só aceita o ambiente descartável criado por testar-video.ps1.
const path=require('node:path');
const fs=require('node:fs');
const {defineConfig}=require('cypress');
module.exports=function(suite){
 if(process.env.LIVRARIA_VIDEO_ISOLADO!=='confirmado')throw new Error('Use scripts/testar-video.ps1: estes testes alteram apenas a massa acadêmica isolada.');
 const raiz=path.resolve(__dirname,'../..');
 const pasta=path.resolve(process.env.LIVRARIA_VIDEO_SAIDA);
 fs.mkdirSync(pasta,{recursive:true});
 return defineConfig({video:false,viewportWidth:1280,viewportHeight:900,defaultCommandTimeout:20000,responseTimeout:180000,pageLoadTimeout:180000,
 screenshotsFolder:path.join(pasta,suite+'-capturas'),
 e2e:{baseUrl:process.env.LIVRARIA_VIDEO_URL,specPattern:path.join(raiz,'cypress/video/'+suite+'-video.cy.js'),supportFile:path.join(raiz,'cypress/support/e2e.js'),
 setupNodeEvents(on){on('task',{'roteiro:registrar'(dados){fs.appendFileSync(path.join(pasta,'roteiro-etapas.jsonl'),JSON.stringify(dados)+'\n');return null;}});
 on('after:run',r=>fs.writeFileSync(path.join(pasta,suite+'-resultado.json'),JSON.stringify(r,null,2)));}}});
};
