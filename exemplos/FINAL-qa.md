# QA FINAL (main: T-006, T-015, BUG-001)
resultado: aprovado

## Ambiente
- `app/` na main, HEAD 32d99a1 (merge T-015), `git status` limpo. Servidor próprio em `127.0.0.1:8001` com `STUDYING_DB` em arquivo temporário; a porta 8000 e `app/back/data/studying.db` não foram usados. Ao final: servidor parado, banco temporário apagado, Edge de teste (porta 9333) encerrado só pelo PID.
- Back: `pytest -q` → 85 passed (1 aviso do anyio, inofensivo). Front: `npm run lint` ok; `npm test` 8 arquivos / 70 testes ok; `npm run build` ok (JS 232 kB, Progresso 430 kB em chunk lazy, 3 woff2 latin).

## BUG-001 (SQLite entre threads): corrigido
- 40 rodadas × 5 chamadas paralelas (/api/materias, /atividades, /hoje, /progresso, /config) = 200 respostas: **200 × HTTP 200, 0 × 500**; nenhum `Traceback` no log do uvicorn (antes: ~9% de 500).
- Recarga de cada tela no portal, 10 vezes por rota (/, /atividades, /materias, /progresso) = 40 cargas: **0 × "Algo deu errado"** (antes: 60–80%).

## T-006 (servir o build): ok
- `/`, `/atividades`, `/materias`, `/progresso` carregam do build pela porta única; `/api/*` responde; título "sTudyIng". Demais verificações da T-006 já estavam aprovadas em handoffs/T-006-qa.md.

## T-015 (polimento): todas as pendências conferidas
| Item | Resultado |
|---|---|
| 4 telas em 360 e 1280, claro e escuro | 16 combinações abertas; sem rolagem horizontal (scrollWidth ≤ largura da janela), sem "Algo deu errado"; fundo certo em cada tema |
| Foco visível ao Tab | O Tab do portal não aciona `:focus-visible` (limitação do portal; o CSS é `tokens.css:99 :focus-visible { outline: 2px solid var(--foco) }`). Conferi em **Edge real via DevTools com teclado real**: 14 Tabs em cada uma das 16 combinações, todo elemento visível focado ficou com `:focus-visible` e `outline: solid 2px` (claro `#2F4CC0`, escuro `#8DA4FF`). Zero elementos sem anel. Screenshot confirma o anel na barra lateral |
| prefers-reduced-motion | Emulado: `.revela`, `.cabecalho` sem animação, `.tela-entra` e folha com 0,01 ms, transições 0,01 ms. Sem a preferência: `revela` com `view()`, cabeçalho com `scroll(root)`, folha 0,32 s. Folha abre e fecha (Esc) nos dois modos |
| Console | 0 erros/avisos: portal (logs vazios em todas as rotas) e Edge (Runtime + Log, 16 combinações + estado reduzido) |
| Matérias em 3 colunas no 1280 | `grid-template-columns: 314.7px × 3` com 4 matérias (a 4ª desce para a 2ª linha) |
| Progresso em 1040px | `max-width: 1040px` em `/`, `/materias`, `/progresso`; 720px em `/atividades` e em `/progressoxyz` (não alarga). Largura renderizada no 1280 fica em 953–968px porque a janela menos a barra lateral (248px) e o preenchimento é menor que 1040 |
| "Nada para hoje." só com atrasadas | Com 1 atrasada e nenhuma para hoje/próximos/concluída: o bloco "Para hoje" mostra "Nada para hoje." e "Atrasadas" aparece com o item |
| Uma chamada a /api/hoje em `/` | `/` → `/api/hoje` ×1; `/progresso` → só `/api/progresso` ×1 (0 de /hoje); `/atividades` e `/materias` → 1 de /hoje cada (chip) |
| Resumo do Hoje | Coluna fixa à direita (x 953–1233, 280px) no 1280; vira cartão no topo no 360 |
| "Editar meta" no estado vazio | Banco novo: Progresso mostra "Conclua sua primeira atividade…" + "Ir para Hoje" + **Editar meta**; 85 → "Informe um número inteiro de 0 a 80"; 12 → salva (`GET /api/config` = 12) e fecha |
| Gráficos legíveis nos 2 temas | Texto dos eixos e rótulos: contraste 6,8:1 (claro) e 6,5:1 (escuro). Barras: cinza 3,7 / 4,2, verde 3,0 / 5,6, azul 3,3 / 5,2 (mínimo 3:1). Linha da meta tracejada com rótulo "Meta 10 h" |

## Fluxo completo (pela interface, 1280, banco vazio)
1. Matérias → "+ Matéria": salvar vazio mostra "Informe o nome (até 60 caracteres)"; "Redes de Computadores" + Azul → card criado, toast "criada".
2. Atividades → "+ Atividade": título vazio → "Informe o título (até 120 caracteres)"; criada "Ler capítulo 3…" (leitura, hoje, 30 min), toast.
3. Concluir → folha "Quanto tempo levou?" → atalho 45 min → "+18 pontos" com "Desfazer" (10 base + 5 no prazo + 3 por 45 min = 18, confere com a SPEC). Chip: "Nv 1 · 18 pts"; `/api/hoje`: horas 0,8, sequência 1, concluiu_hoje true.
4. Depois, com 6 conclusões antigas (datas ajustadas no banco temporário) e uma nova pela UI (exercício, 60 min no prazo: +24): chip "Nv 2 · 133 pts"; Hoje: nível 2, 33/100, "Faltam 67 pontos", 1 h / 10 h, sequência 1 dia; Progresso: 1/10 h, 7 no total · 7,1 h, sequência 1 (recorde 1), nível 2 · 33/100 · 133 pts, gráficos com as 8 semanas, horas por matéria (30 dias) só com as matérias dentro da janela.
5. Reabrir + excluir pela API e voltar à tela: pontos e blocos atualizam.

## Falhas
Nenhuma contra o critério de aceite.

## Observações (não bloqueiam)
1. 1280px, Matérias: "Editar / Arquivar / Excluir" quebram em 2 linhas dentro do card de 315px (nada cortado, só estética).
2. Progresso, "Horas por matéria": nomes longos truncam com reticências ("Redes de Compu…") no 1280.
3. Contraste da barra verde no tema claro é 3,0:1, exatamente no limite de 3:1 para gráficos.
4. Os screenshots do portal saem com pouca resolução (limitação do portal); por isso os visuais nítidos vieram do Edge headless.
5. `curl` no Git Bash manda acentos fora de UTF-8 (400 na API); não é bug da API (UTF-8 via Python deu 201).

## Evidências
- Screenshots nítidos (Edge): `scratchpad/shots/v-{1280,360}-{claro,escuro}-{hoje,atividades,materias,progresso}.png` e `foco-*.png` (ver scratchpad da sessão do QA).
- Comandos: `for ... curl` em paralelo ×40; `maestri portal navigate/evaluate` ×10 por rota; scripts CDP `cdp.mjs` (Tab ×14 × 16) e `rm.mjs` (reduced-motion) no scratchpad.
