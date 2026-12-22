<?php
require_once __DIR__ . '/../database.php'; require_once __DIR__ . '/../helpers.php';
exigir_metodo('POST'); exigir_admin();
if (!DATABASE_DISPONIVEL) erro('Serviço temporariamente indisponível.', 503);
$tenant=id_empresa_da_sessao(); if($tenant===null) erro('Sessão sem empresa vinculada.',403);
$b=corpo_json(); $acao=$b['acao']??'editar'; $id=id_para_int($b['id_usuario']??null);
$nome=trim((string)($b['nome']??'')); $login=trim((string)($b['usuario']??'')); $senha=(string)($b['senha']??''); $perfil=id_para_int($b['id_perfil']??null);
if ($acao==='excluir') {
  if ($id===null || $id===(int)(usuario_sessao()['id_usuario']??-1)) erro('Não é possível excluir este usuário.');
  try {
      $pdo->beginTransaction();
      $st = $pdo->prepare('SELECT id_usuario FROM usuario WHERE id_usuario=? AND id_empresa=? AND id_cliente IS NULL FOR UPDATE');
      $st->execute([$id, $tenant]);
      if (!$st->fetchColumn()) {
          $pdo->rollBack();
          erro('Usuário da equipe não encontrado.', 404);
      }
      $pdo->prepare('DELETE FROM usuario_cliente_permissao WHERE id_usuario=?')->execute([$id]);
      $pdo->prepare('DELETE FROM usuario WHERE id_usuario=? AND id_empresa=? AND id_cliente IS NULL')->execute([$id, $tenant]);
      $pdo->commit();
  } catch (Throwable $e) {
      if ($pdo->inTransaction()) $pdo->rollBack();
      falha($e, 'Erro ao excluir usuário.');
  }
  responder();
}
if($nome===''||$login===''||$perfil===null) erro('Nome, usuário e perfil são obrigatórios.');
$st=$pdo->prepare('SELECT 1 FROM perfil WHERE id_perfil=? LIMIT 1'); $st->execute([$perfil]); if(!$st->fetchColumn()) erro('Perfil não encontrado.');
if($acao==='criar'&&$senha==='') erro('Senha é obrigatória.'); if($acao==='editar'&&$id===null) erro('Usuário inválido.');
if($acao==='editar') { $check=$pdo->prepare('SELECT 1 FROM usuario WHERE id_usuario=? AND id_empresa=? AND id_cliente IS NULL'); $check->execute([$id,$tenant]); if(!$check->fetchColumn()) erro('Usuário não encontrado.',404); }
try { $pdo->beginTransaction(); if($acao==='criar') $id=inserir($pdo,'usuario',['nome'=>$nome,'usuario'=>$login,'senha'=>$senha,'id_perfil'=>$perfil,'ativo'=>'S','id_empresa'=>$tenant]); else { $d=['nome'=>$nome,'usuario'=>$login,'id_perfil'=>$perfil]; if($senha!=='')$d['senha']=$senha; atualizar($pdo,'usuario',$d,'id_usuario',$id); } $pdo->commit(); }
catch(Throwable $e){if($pdo->inTransaction())$pdo->rollBack();falha($e,'Erro ao salvar usuário.');} responder(['id_usuario'=>$id]);
