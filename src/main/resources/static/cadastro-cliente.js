// Cadastro: lista pública do IBGE copiada para o projeto; seleção funciona sem internet.
// Fonte: https://servicodados.ibge.gov.br/api/v1/localidades/municipios?orderBy=nome
document.querySelectorAll('[data-endereco-opcional]').forEach(opcao => {
    const campos=document.getElementById(opcao.dataset.enderecoOpcional);
    const atualizar=()=>{campos.disabled=!opcao.checked;campos.hidden=!opcao.checked;};
    opcao.addEventListener('change',atualizar);atualizar();
});
const estados=[...document.querySelectorAll('[data-estado]')];
if(estados.length) fetch('/municipios-br.json').then(r=>{if(!r.ok)throw Error();return r.json();}).then(municipios=>{
    estados.forEach(estado=>{
        const cidade=document.querySelector(`[data-cidade="${estado.dataset.estado}"]`);
        const atualizar=(preservar=false)=>{
            const anterior=preservar?cidade.value:'';
            cidade.replaceChildren(new Option(estado.value?'Selecione a cidade':'Selecione o estado primeiro',''));
            municipios.filter(m=>m.uf===estado.value).forEach(m=>cidade.add(new Option(m.nome,m.nome)));
            // Preserva valores antigos na edição e na reexibição de erro; trocar UF limpa a cidade.
            if(anterior&&!Array.from(cidade.options).some(o=>o.value===anterior))cidade.add(new Option(anterior,anterior));
            cidade.value=anterior;
        };
        estado.addEventListener('change',()=>atualizar());atualizar(true);
    });
}).catch(()=>{
    // Falha de arquivo local é informada, sem bloquear silenciosamente o cadastro.
    const aviso=document.createElement('p');aviso.setAttribute('role','alert');
    aviso.textContent='Não foi possível carregar as cidades. Atualize a página antes de cadastrar.';
    estados[0].closest('form').prepend(aviso);
});
