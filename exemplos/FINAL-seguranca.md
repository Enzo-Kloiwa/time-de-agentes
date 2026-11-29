# Segurança FINAL (main)
veredito: riscos encontrados (nenhum alto; 1 médio, 4 baixos)

## Riscos
- [média] back/main.py (app inteiro) — Modo celular (`--host 0.0.0.0`) sem login: qualquer aparelho na mesma rede Wi-Fi lê, edita e apaga todas as matérias e atividades. Só o CORS protege contra sites, não contra quem está na rede. — Usar só em Wi-Fi de casa (já documentado). Opcional: PIN simples ou token em `.env`, ou liberar só a faixa de IP local.
- [baixa] front/package.json (react-router-dom, react-router ≤7.17) — `npm audit --omit=dev` aponta 2 moderadas: open redirect em `<Link>`/`useNavigate` e injeção em `deserializeErrors` (SSR). O app não usa SSR e não redireciona para URL externa, então o risco real é mínimo. — Atualizar para react-router-dom ≥7.18.6 quando houver tempo (mudança grande, rodar os testes).
- [baixa] back/main.py:60-70 — Há `nosniff`, `Referrer-Policy` e `X-Frame-Options`, mas não há `Content-Security-Policy`. Se um dia entrar XSS, nada o limita. Hoje não há `innerHTML` nem `dangerouslySetInnerHTML` no front. — Adicionar CSP `default-src 'self'` (confira fontes e estilos inline do Tailwind e do script de tema do index.html).
- [baixa] back/main.py — Sem validação do cabeçalho Host, então DNS rebinding é teoricamente possível contra o localhost sem login. — Opcional: `TrustedHostMiddleware` com localhost, 127.0.0.1 e o IP do PC.
- [baixa] back/requirements.txt — As versões estão fixas (fastapi 0.115.6, uvicorn 0.34.0, pydantic 2.10.4), mas o `pip-audit` não está instalado e não foi rodado. As versões são antigas. — Rodar `pip-audit` e atualizar o fastapi/starlette.

## Verificado e ok
- Traversal nos estáticos: back/estaticos.py:56-60 usa `resolve()` e `is_relative_to(raiz)`, então `../` não escapa do dist. Ausência de arquivo com extensão ou de asset devolve 404, não HTML. Rotas `/api` ficam fora do fallback.
- SQL: todas as consultas usam parâmetros `?`. Os únicos f-strings em SQL são `UPDATE ... SET {colunas}` (atividades.py:139 e materias.py:82), cujas chaves vêm do schema Pydantic e nunca do cliente, e `LIMIT {int(...)}` (hoje.py:23). Sem injeção.
- Validação de entrada: Pydantic com limites de tamanho (nome 60, título 120, descrição 2000), `Literal` para tipo, área e cor, faixas de inteiros, `extra="ignore"`, `semanas` entre 1 e 26. Não há upload.
- CORS: restrito a localhost:5173 e 127.0.0.1:5173, com métodos e cabeçalhos limitados, sem `*`. POST, PATCH e DELETE com JSON exigem preflight, o que bloqueia CSRF de outros sites.
- Erros: exceções viram 500 genérico (`erro_interno`), sem stack trace na resposta.
- Segredos e Git: `.gitignore` cobre `.env*` (com `!.env.example`), `.venv/`, `data/`, `*.db`, `*.sqlite*`, `dist/` e `node_modules/`. `git ls-files` não lista nenhum `.env`, `.db` nem `.venv`. O `.env.example` só tem o nome `STUDYING_DB=`.
- XSS: não há `innerHTML` nem `dangerouslySetInnerHTML`. O React escapa o texto. O `localStorage` guarda só a preferência de tema.
- LGPD: não há dado pessoal de terceiros, analytics, nem envio a terceiros. Os dados são só de estudo e ficam locais no SQLite. Não há log de conteúdo do usuário.

## Não verificado
- `pip-audit` (não instalado), então as CVEs do back não foram checadas.
- Teste dinâmico (requisições reais com `../`, `%2e%2e` ou bytes nulos). A análise foi só de leitura do código.
- Configuração do firewall do Windows e se a porta 8000 fica exposta fora do Wi-Fi de casa.
- O conteúdo do `dist/` gerado e os arquivos do front fora dos listados (leitura por amostragem, com grep dos padrões perigosos).
