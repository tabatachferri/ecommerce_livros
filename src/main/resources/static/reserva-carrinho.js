// Intervenção RN0044: exibe o cronômetro usando o tempo informado pelo servidor, sem confiar no relógio civil do navegador.
(() => {
  const area = document.querySelector('[data-reserva]');
  if (!area) return;
  let restante = Number(area.dataset.segundos || 0);
  let recebidoEm = performance.now();
  const contador = area.querySelector('[data-cy="tempo-reserva"]');
  const aviso = area.querySelector('[data-cy="aviso-reserva"]');
  function mostrarTempo() {
    const segundos = Math.max(0, restante - Math.floor((performance.now() - recebidoEm) / 1000));
    contador.textContent = `${Math.floor(segundos / 60)}:${String(segundos % 60).padStart(2, '0')}`;
    if (segundos === 0) document.querySelectorAll('[data-cy="iniciar-compra"], [data-cy="finalizar"]').forEach(botao => { botao.disabled = true; });
  }
  // Intervenção RN0032/RNF0042: atualiza aviso e lista automaticamente se o servidor ajustar ou retirar itens.
  let consultando = false;
  // RN0044/RF0038: uma resposta de polling não pode substituir a navegação do envio
  // do checkout. O pedido pode estar confirmado enquanto o redirect ainda está em trânsito.
  let navegando = false;
  let controlador = null;
  function interromperConsulta() { navegando = true; controlador?.abort(); }
  document.addEventListener('submit', interromperConsulta);
  window.addEventListener('pagehide', interromperConsulta);
  async function consultar() {
    if (consultando || navegando) return;
    consultando = true;
    try {
      const consulta = area.dataset.pedido ? `?pedidoId=${encodeURIComponent(area.dataset.pedido)}` : '';
      controlador = new AbortController();
      const resposta = await fetch(`/carrinho/reserva${consulta}`, { credentials: 'same-origin', cache: 'no-store', signal: controlador.signal });
      if (!resposta.ok || !resposta.headers.get('content-type')?.includes('application/json')) return;
      const estado = await resposta.json();
      if (navegando) return; // Ignora também a resposta que já tinha terminado antes do abort().
      restante = Number(estado.segundosRestantes); recebidoEm = performance.now();
      aviso.textContent = estado.aviso || ''; aviso.hidden = !estado.aviso;
      if (estado.assinatura !== area.dataset.assinatura) {
        if (location.pathname === '/checkout' && estado.bloqueado) location.replace('/carrinho');
        else location.reload();
        return;
      }
      mostrarTempo();
    } catch (_) {
      // Intervenção: uma falha transitória não remove dados da tela; o próximo envio continua validado no servidor.
    } finally { consultando = false; }
  }
  mostrarTempo(); setInterval(mostrarTempo, 1000); setInterval(consultar, 2000);
})();
