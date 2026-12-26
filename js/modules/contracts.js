async function renderTeamContracts() {
  const cid = document.getElementById('ctCli').value;
  await renderContracts(cid, document.getElementById('ctTeamContent'), true);
}
async function renderPContracts() {
  await renderContracts(CCID, document.getElementById('pCtContent'), false);
}
async function renderContracts(cid, container, admin) {
  if (!cid) { container.textContent = 'Selecione um cliente.'; return; }
  const data = await api('contratos/documentos.php' + qs({id_cliente:cid}));
  if (!data.sucesso) return;
  container.replaceChildren();
  if (admin) {
    const upload = document.createElement('label');
    upload.className = 'btn contractUpload';
    upload.textContent = 'Anexar contrato ou proposta';
    const file = document.createElement('input');
    file.type = 'file';
    file.accept = '.pdf,.doc,.docx,.jpg,.png,.webp';
    file.onchange = async () => {
      if (!file.files.length) return;
      const form = new FormData();
      form.set('id_cliente', cid);
      form.set('arquivo', file.files[0]);
      if ((await persist('contratos/documentos.php','POST',form)).sucesso) renderTeamContracts();
    };
    upload.append(file);
    container.append(upload);
  }
  if (!data.contratos.length) container.append(tr('Nenhum documento disponível.','No documents available.'));
  for (const doc of data.contratos) {
    const row = document.createElement('div');
    row.className = 'ctItem';
    row.dataset.aviso = doc.id_contrato;
    const detail = document.createElement('div');
    detail.className = 'ctName';
    detail.textContent = doc.nome;
    const status = document.createElement('span');
    status.textContent = doc.status === 'assinado' ? tr('Assinatura confirmada','Signature confirmed') : tr('Aguardando assinatura','Awaiting signature');
    const download = document.createElement('a');
    download.href = imgUrl(doc.caminho_arquivo);
    download.download = doc.nome;
    download.className = 'btn';
    download.textContent = tr('Baixar','Download');
    row.append(detail,status,download);
    if (admin && doc.status === 'pendente') {
      for (const [acao,label] of [['assinado','Confirmar assinatura'],['arquivado','Arquivar']]) {
        const button = document.createElement('button');
        button.className = 'btn';
        button.textContent = label;
        button.onclick = async () => {
          if (!confirm(label + ' para este documento?')) return;
          const form = new FormData();
          form.set('id_contrato',doc.id_contrato);
          form.set('acao',acao);
          if ((await persist('contratos/documentos.php','POST',form)).sucesso) renderTeamContracts();
        };
        row.append(button);
      }
    }
    container.append(row);
  }
  if (!admin) focusPortalItem('contratos');
}
