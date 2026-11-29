# Time de Agentes: orquestração multiagente com Claude Code

Um orquestrador e 10 agentes especialistas que recebem **um pedido em linguagem natural** e devolvem um projeto **planejado, implementado, testado, revisado, documentado e (se você pedir) publicado**, com trilha de auditoria em arquivos.

> **EN:** a multi-agent software team built on Claude Code. One orchestrator (Opus) delegates to 10 specialists (Sonnet/Haiku) through file-based handoffs, enforces QA + code review + security review gates, and never pushes, publishes or touches secrets without explicit user approval. Prompts and docs are in Brazilian Portuguese.

## Como funciona

```
Pedido ──▶ Orquestrador (Opus)
            ├─ briefing (se for site/app para cliente)
            ├─ stack + SPEC (contratos) + TASKS + CHANGELOG
            ├─ Design ‖ Copy ............................ DESIGN.md + CONTEUDO.md
            ├─ Front ‖ Back ‖ Dados (paralelo) ........... commit no worktree + handoffs/T-XXX.md
            ├─ QA ‖ Revisor (‖ Segurança) ............... handoffs/T-XXX-qa | revisao | seguranca.md
            │     └─ reprovou? volta ao executor (máx. 3 rodadas)
            ├─ merge na main + build/testes na main
            ├─ SEO final · Docs · Deploy (só se pedido)
            └─ relatório final + "para você aprender"
```

Cada agente roda em um terminal próprio (app **Maestri**, um canvas de terminais) e só conversa com o Orquestrador. Front, Back e Dados nunca falam entre si: o encaixe é garantido por **contratos** escritos no `SPEC.md`.

## O time

| Agente | Modelo | Faz |
|---|---|---|
| orquestrador | Opus | briefing, plano, delegação, integração, entrega |
| front-end | Sonnet | telas e tags de SEO no código |
| back-end | Sonnet | API e banco (FastAPI + SQLite) |
| dados-ia | Sonnet | análise, ETL, notebooks, integração com IA |
| pesquisa-design | Sonnet | DESIGN.md com tokens |
| copy-seo | Sonnet | textos, SEO e auditoria |
| qa | Sonnet | build, testes, API, tela; reproduz bugs |
| revisor | Sonnet | revisão do diff (só leitura) |
| seguranca | Sonnet | segredos, injeção, LGPD, CORS (só leitura) |
| docs | Haiku | README e mensagem de commit |
| deploy | Sonnet | prepara e publica quando o usuário pede |

## Boas práticas demonstradas

Detalhes e justificativas em [`docs/BOAS-PRATICAS.md`](docs/BOAS-PRATICAS.md).

**Segurança**
- `git push`, publicação e deploy só com pedido explícito; um hook força confirmação em todo `push`.
- Agentes nunca digitam senha, token ou código de verificação, nem criam conta ou aceitam termos.
- Segredos só em `.env` fora do Git; `.env.example` só com os nomes.
- Revisão de segurança independente (segredos, injeção, autorização, LGPD, CORS, dependências).
- Dado de cliente nunca é inventado: vira `[PREENCHER]` e pendência no relatório.

**Eficiência de tokens**
- Modelo certo por papel: Opus só orquestra; Sonnet executa; Haiku documenta.
- Só acorda o agente que a tarefa precisa.
- Comunicação por arquivo (handoffs) e respostas de uma linha, sem copiar contexto entre agentes.
- Tarefas pequenas, com critério de aceite verificável e limite de 3 rodadas de correção.

**Qualidade e rastreabilidade**
- Um worktree/branch por executor; só o Orquestrador faz merge, e testa na `main` depois.
- Bug só é corrigido depois de existir um teste que falha.
- `desfazer` usa `git revert` (nada se perde).
- Cada entrega inclui um trecho de código para o usuário ler e uma tarefa para ele fazer sozinho.

## Evidência

Em [`exemplos/`](exemplos/) estão handoffs reais de uma execução completa: o time construiu um app web de estudos (FastAPI + React), com 85 testes de back-end e 70 de front-end passando. O relatório `FINAL-seguranca.md` mostra a revisão independente encontrando 1 risco médio e 4 baixos, nenhum alto, e listando o que **não** foi verificado.

## Estrutura

```
agentes/    os 11 agentes (instruções + modelo + ferramentas)
modelo/     "cérebro" de um projeto novo: CLAUDE, BRIEFING, SPEC, TASKS, ROADMAP...
prompts/    14 comandos prontos (briefing, planejar, bug, desfazer, publicar...)
scripts/    instalar, novo-projeto, importar-projeto, liberar-espaco (PowerShell)
exemplos/   handoffs reais (QA, revisão, segurança)
docs/       boas práticas e decisões de projeto
```

## Instalação (Windows)

Requisitos: Windows 10/11, PowerShell, Git, Node.js, Python (`py`), [Claude Code](https://docs.claude.com/en/docs/claude-code) e o app Maestri.

```powershell
git clone <este-repositório> C:\dev\_time
powershell -NoProfile -ExecutionPolicy Bypass -File C:\dev\_time\scripts\instalar.ps1
```

O instalador faz backup antes de trocar qualquer arquivo e pode rodar de novo quando você quiser. Depois, no Maestri, abra um terminal por agente com `claude --agent <nome>` e peça algo ao Orquestrador.

## Limitações (sem enfeite)

- Depende do Maestri e do Windows/PowerShell: os caminhos assumem `C:\dev`.
- Não há medição de custo em tokens por pedido; as práticas de economia são regras, não métricas.
- Onze sessões abertas consomem o limite do plano Claude rapidamente: comece por pedidos pequenos.
- "Só leitura" de Revisor e Segurança é por instrução e lista de ferramentas, não por sandbox.
- Auditoria de performance (Lighthouse) ainda não é automatizada.

## Próximos passos (roadmap)

Em ordem de impacto por esforço:

1. **Medir tokens e custo por pedido.** Registrar, por handoff, modelo usado, tokens de entrada/saída e tempo. Sem isso, "economia de tokens" é regra, não resultado.
2. **Detectar agente travado.** Um watchdog que avisa quando uma tarefa fica em `doing` sem commit nem handoff por mais de X minutos (já aconteceu: a sessão caiu e o pipeline parou em silêncio).
3. **Sandbox real para Revisor e Segurança.** Hoje o "só leitura" é por instrução; trocar por permissões negadas no `settings.json` do agente (`Edit`/`Write` fora de `handoffs/`).
4. **Retomada automática.** Comando `retomar` que lê `TASKS.md` e handoffs e continua do ponto em que parou, sem reexplicar o pedido.
5. **Portabilidade.** Tirar o `C:\dev` fixo (variável de ambiente) e oferecer um modo sem Maestri, usando subagentes do próprio Claude Code.
6. **CI no GitHub Actions** para validar os próprios agentes: frontmatter válido, links entre arquivos, scripts PowerShell sem erro de sintaxe.
7. **Avaliações (evals).** Um conjunto fixo de 5 pedidos pequenos rodado a cada mudança de prompt, comparando aprovação de QA, rodadas de correção e tokens.
8. **Lighthouse automatizado** no QA para sites públicos (performance, acessibilidade, SEO).

## Licença

MIT. Veja [`LICENSE`](LICENSE).
