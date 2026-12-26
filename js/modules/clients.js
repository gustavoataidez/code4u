// ── CLIENTS ───────────────────────────────────────────────────────────
async function renderClients() {
  const isAdmin = CU && CU.role === 'admin';
  await loadClients();
  const allPosts = await loadPosts({});
  document.getElementById('cgrid').innerHTML = clients.map(c => {
    const cp = allPosts.filter(p => p.cid === c.id);
    const pend = cp.filter(p => p.status === 'aprovacao').length;
    const sched = cp.filter(p => ['agendado', 'agendar'].includes(p.status)).length;
    const logoEl = c.logo ? `<img class="clogoimg" src="${imgUrl(c.logo)}" alt="">` : `<div class="cinit" style="background:${c.color}">${c.name[0]}</div>`;
    if (isAdmin) {
      return `<div class="ccard" onclick="openCliEdit('${c.id}')">${logoEl}<div class="cname">${esc(c.name)}</div><div class="cpass">Usuário: <code>${esc(cliUser(c))}</code></div><div class="cpass">Último acesso · ${c.ultimoAcesso ? fdt(c.ultimoAcesso) : "Sem registro"}</div><div class="cstats"><div class="cstat"><span>${pend}</span>Pendentes</div><div class="cstat"><span>${sched}</span>Agendados</div><div class="cstat"><span>${cp.length}</span>Total</div></div></div>`;
    } else {
      const bib = c.bib || {};
      return `<div class="ccard" onclick="openCliEdit('${c.id}')">${logoEl}<div class="cname">${esc(c.name)}</div>${bib.tom ? `<div style="font-size:11px;color:var(--ml);margin-bottom:4px;"><b style="color:var(--m);">Tom:</b> ${esc(bib.tom.substring(0, 50))}${bib.tom.length > 50 ? '...' : ''}</div>` : ''}<div style="display:flex;gap:4px;flex-wrap:wrap;margin-bottom:8px;">${(bib.cores || []).map(cor => `<div style="width:18px;height:18px;border-radius:4px;background:${cor};border:1px solid var(--b);" title="${cor}"></div>`).join('')}</div><div class="cstats"><div class="cstat"><span>${pend}</span>Pendentes</div><div class="cstat"><span>${cp.length}</span>Total</div></div></div>`;
    }
  }).join('');
}
const cliUser = c => c.user || (c.name || '').split(' ')[0] || '';
function copyCliLink(cid) { navigator.clipboard.writeText(getCliLink(cid)).then(() => toast('Link copiado!')); }
function openBibModal(cid) {
  const c = clients.find(x => x.id === cid); if (!c) return;
  const bib = c.bib || {};
  document.getElementById('moBibT').textContent = `Biblioteca — ${c.name}`;
  const sec = (t, v) => v ? `<div class="bibCard"><h4>${t}</h4><p>${esc(v)}</p></div>` : '';
  let h = `<div class="bibGrid">`;
  h += sec('Tom de voz', bib.tom); h += sec('Persona', bib.persona); h += sec('Público-alvo', bib.publico); h += sec('Concorrentes', bib.conc); h += sec('Fontes', bib.fontes);
  if ((bib.cores || []).length) h += `<div class="bibCard"><h4>Paleta de cores</h4><div style="display:flex;gap:5px;flex-wrap:wrap;">${bib.cores.map(cor => `<div style="width:26px;height:26px;border-radius:6px;background:${cor};border:1.5px solid var(--b);" title="${cor}"></div>`).join('')}</div></div>`;
  const socH = (bib.social || []).filter(Boolean).map(l => `<a href="${esc(l)}" target="_blank" style="color:#18A89A;font-size:13px;display:block;">${esc(l)}</a>`).join('');
  if (socH) h += `<div class="bibCard"><h4>Redes sociais</h4>${socH}</div>`;
  const lksH = (bib.links || []).filter(Boolean).map(l => `<a href="${esc(l)}" target="_blank" style="color:#18A89A;font-size:13px;display:block;">${esc(l)}</a>`).join('');
  if (lksH) h += `<div class="bibCard"><h4>Links importantes</h4>${lksH}</div>`;
  h += '</div>';
  if (c.logo) h += `<div class="bibCard" style="margin-top:10px;"><h4>Logo</h4><img src="${imgUrl(c.logo)}" style="max-height:60px;max-width:160px;object-fit:contain;"></div>`;
  document.getElementById('moBibBody').innerHTML = h;
  document.getElementById('moBib').classList.add('open');
}
