# Boas práticas e por que cada uma existe

Cada regra abaixo está escrita nas instruções dos agentes (`agentes/`) e/ou nos scripts (`scripts/`). Não é intenção, é configuração.

## 1. Segurança

| Regra | Onde está | Risco que evita |
|---|---|---|
| `push`, publicação e deploy só com pedido explícito; hook do usuário pede confirmação em todo `git push` | `agentes/orquestrador.md` (seção 6), `scripts/instalar.ps1` | código ou site indo ao ar sem o dono saber |
| Agentes nunca digitam senha, token ou código de verificação, nunca criam conta nem aceitam termos | `agentes/deploy.md` | agente agindo em nome do usuário em serviços de terceiros |
| Segredo só em `.env` (fora do Git); `.env.example` só com nomes | `agentes/orquestrador.md`, `modelo-app/.gitignore` | vazamento de chave no histórico |
| Revisor e Segurança em modo leitura; `Write` só para o relatório | `agentes/revisor.md`, `agentes/seguranca.md` | revisor "consertando" escondido o que deveria apontar |
| Relatório de segurança nunca copia o segredo achado: cita só arquivo e linha | `agentes/seguranca.md` | o relatório virar o vazamento |
| Dado de cliente nunca inventado: `[PREENCHER]` + pendência | `agentes/orquestrador.md`, `agentes/copy-seo.md` | depoimento, telefone ou preço falso publicado |
| Nada é apagado fora da pasta do projeto | `agentes/orquestrador.md` | dano ao computador do usuário |
| Memória pessoal (cofre) e backups ficam fora do repositório | `.gitignore` | dados pessoais no GitHub |

## 2. Eficiência de tokens

| Prática | Onde está | Efeito |
|---|---|---|
| Opus só no Orquestrador; Sonnet nos executores; Haiku na documentação | campo `model:` de cada agente | modelo caro só onde decide |
| Só acorda quem a tarefa precisa (Segurança só se tocar formulário, login, dado pessoal, pagamento, upload ou chave) | `agentes/orquestrador.md` | menos sessões ativas |
| Entrega por arquivo (`handoffs/`) e resposta de uma linha ("T-XXX pronto") | todos os agentes | o contexto não é copiado de um agente para outro |
| Contratos no `SPEC.md`: Front, Back e Dados não conversam entre si | `modelo/SPEC.md` | zero troca de mensagens para alinhar interface |
| Tarefas de ~15 min com critério de aceite verificável | `agentes/orquestrador.md` (passo 2) | menos retrabalho |
| No máximo 3 rodadas de correção por tarefa | `agentes/orquestrador.md` (passo 5) | corta loops caros |
| Tarefas independentes em paralelo (`maestri ask --batch`) | `agentes/orquestrador.md` (passo 4) | menos tempo de relógio |
| Documentação atualizada via MCP Context7, em vez de adivinhar a API | `agentes/front-end.md` | menos tentativa e erro |
| Não reler arquivo grande sem necessidade; `/compact` se a sessão pesar | `agentes/orquestrador.md` (seção 6) | contexto enxuto |

## 3. Qualidade e rastreabilidade

- **Verificação independente:** quem implementa não aprova. QA e Revisor (e Segurança, quando cabe) rodam em paralelo e escrevem relatórios próprios.
- **Teste na `main`:** depois do merge, build e testes rodam de novo na `main`; se quebrar, volta para o executor.
- **Bug com teste primeiro:** o executor escreve um teste que falha, depois corrige.
- **Isolamento:** um worktree e uma branch por executor; só o Orquestrador integra.
- **Desfazer seguro:** `git revert -m 1`, que cria um commit novo e preserva o histórico.
- **Trilha de auditoria:** `CHANGELOG.md`, `TASKS.md` e um handoff por tarefa.
- **Aprendizado:** todo relatório final traz um trecho de código para ler e uma tarefa para o usuário implementar sozinho. A IA acelera, mas o usuário continua entendendo o que foi feito.

## 4. O que ainda não está resolvido

- Não há medição de tokens por pedido; faltam números para provar a economia.
- Revisor e Segurança são "só leitura" por instrução e lista de ferramentas, não por sandbox.
- A arquitetura depende de um app de terminais (Maestri) e de caminhos `C:\dev`.
