# Revisão T-001
veredito: aprovar

Rodei `pytest -q` no worktree do back: 7 passed (1 aviso de depreciação do anyio, inofensivo).

## Bloqueantes
- Nenhum.

## Sugestões (não bloqueantes)
- back/main.py (handler 404): a condição `exc.detail != "Not Found"` aceita qualquer string como `detail`. Isso é útil para as rotas futuras que usarem `HTTPException(404, ...)`. Mesmo assim, para garantir o contrato (`nao_encontrado` sempre), as rotas T-002+ podem usar uma exceção própria ou fixar o código.
- back/main.py: o 405 devolve `metodo_nao_permitido`, que não está nos códigos da SPEC. É inofensivo. Peça ao Orquestrador para incluir esse código nos Contratos, para o front saber que ele existe (`CodigoErro` no front não o tem e cairia em "desconhecido").
- back/main.py (`tratar_validacao`): erros de `model_validator` e `value_error` caem em "Valor inválido". Quando o T-002 trouxer mensagens por campo (ex.: "Informe o nome (até 60 caracteres)"), vai precisar de um mapa por campo, ou de validadores que levantem a mensagem pt-BR.
- back/tests/test_base.py: `test_422_formato_pt_br` registra uma rota de teste no `app` global, que fica lá nos outros testes. Prefira um `FastAPI` local, ou limpe a rota no fim. Imports sem uso: `sqlite3`, `pytest` e `db` (test_base.py), `sqlite3` e `db` já são usados em test_banco_cors.py.
- Falta teste de 404 vindo de rota real e de 405; o de `/api/xyz` já cobre o critério.
- back/db.py: `conectar()` não define `timeout`/`check_same_thread`. Com uma conexão por requisição e um usuário só, funciona. Se o T-006 usar rotas `async`, mantenha as rotas `def` para o FastAPI rodá-las em thread.
- O código está em `back/`. Isso bate com `app/back` depois do merge.

## Para o usuário aprender
`get_conn()` em db.py é uma dependência com `yield` do FastAPI. O que vem antes do `yield` roda quando a requisição chega (abre a conexão). O que vem depois, no `finally`, roda quando a resposta termina (fecha a conexão), mesmo se a rota der erro. Assim cada requisição tem a sua própria conexão e ela nunca fica aberta. As rotas só declaram `conn = Depends(get_conn)`. Note também que `caminho_banco()` lê `STUDYING_DB` a cada chamada, e é isso que deixa os testes apontarem para um banco temporário.
