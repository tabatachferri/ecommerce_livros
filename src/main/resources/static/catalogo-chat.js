// Painel sem recarregar o catálogo. textContent impede execução de conteúdo da IA.
(() => {
 const panel=document.querySelector('#hf-chat'); if(!panel)return;
 const launch=document.querySelector('#hf-chat-launch'), form=document.querySelector('#hf-chat-form'), input=document.querySelector('#hf-chat-question'), messages=document.querySelector('#hf-chat-messages'), status=document.querySelector('#hf-chat-status'), send=document.querySelector('#hf-chat-send');
 let state=null,busy=false;
 async function api(path,body){const r=await fetch('/catalogo-chat'+path,{method:body?'POST':'GET',headers:body?{'Content-Type':'application/json','X-Chat-CSRF':state.csrf}:{},body:body?JSON.stringify(body):undefined});let data;try{data=await r.json();}catch{throw Error('Não foi possível acessar o assistente. Tente novamente.');}if(!r.ok)throw Error(data.mensagem||data.detail||'Não foi possível concluir. Reabra o assistente e tente novamente.');return data;}
 async function open(){panel.hidden=false;launch.setAttribute('aria-expanded','true');input.focus();try{state=await api('');document.querySelector('#hf-chat-identity').textContent=state.autenticado?'Olá, '+state.nome+'. Suas compras e preferências ajudam nas sugestões.':'Converse sem cadastro. Entre para receber sugestões com seu histórico.';}catch(e){status.textContent=e.message;}}
 launch.onclick=()=>{if(panel.hidden)open();else close();};
 function close(){panel.hidden=true;launch.setAttribute('aria-expanded','false');launch.focus();}
 document.querySelector('#hf-chat-close').onclick=close;
 document.querySelectorAll('[data-open-chat]').forEach(a=>a.onclick=e=>{e.preventDefault();open();});
 panel.addEventListener('keydown',e=>{if(e.key==='Escape')close();});
 function bubble(text,kind){const el=document.createElement('div');el.className='hf-bubble '+kind;el.textContent=text;messages.append(el);messages.scrollTop=messages.scrollHeight;return el;}
 document.querySelectorAll('[data-prompt]').forEach(b=>b.onclick=()=>{if(!busy){input.value=b.dataset.prompt;form.requestSubmit();}});
 input.addEventListener('keydown',e=>{if(e.key==='Enter'&&!e.shiftKey&&!e.isComposing){e.preventDefault();form.requestSubmit();}});
 form.onsubmit=async e=>{e.preventDefault();const question=input.value.trim();if(busy||!question)return;busy=true;send.disabled=true;status.textContent='Consultando o assistente… Pode levar alguns instantes.';
 try{if(!state)state=await api('');bubble(question,'hf-user');input.value='';const data=await api('/mensagem',{pergunta:question});const el=bubble(data.resposta,'hf-assistant');const model=document.createElement('small');model.className='hf-answer-model';model.textContent=data.modelo;el.append(model);
 if(data.id){const votes=document.createElement('div');votes.className='hf-votes';for(const [label,util] of [['Útil',true],['Não útil',false]]){const b=document.createElement('button');b.type='button';b.textContent=label;b.onclick=async()=>{try{await api('/feedback',{mensagemId:data.id,util,correcao:''});status.textContent='Avaliação registrada. Obrigado!';}catch(err){status.textContent=err.message;}};votes.append(b);}el.append(votes);}status.textContent='';
 }catch(err){status.textContent=err.message;input.value=question;}finally{busy=false;send.disabled=false;input.focus();messages.scrollTop=messages.scrollHeight;}};
 const search=document.querySelector('#hf-search');if(search){const cards=[...document.querySelectorAll('[data-cy="livro"]')];const normalize=s=>s.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();const filter=()=>{let count=0;for(const c of cards){c.hidden=!normalize(c.textContent).includes(normalize(search.value.trim()));if(!c.hidden)count++;}document.querySelector('#hf-count').textContent=count+' livros';document.querySelector('#hf-empty').hidden=count!==0;};search.oninput=filter;filter();}
})();
