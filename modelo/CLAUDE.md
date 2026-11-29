# CLAUDE.md — {{PROJETO}}

Lido por TODOS os agentes do time (os worktrees carregam este arquivo da pasta acima). Mantido pelo Orquestrador.

## Projeto
- Objetivo: a definir
- Público: a definir

## Stack (o Orquestrador preenche no 1º pedido)
- Front: a definir
- Back: a definir (ou "sem back-end")
- Banco: a definir

## Comandos (rode a partir da pasta indicada)
| Ação | Pasta | Comando |
|---|---|---|
| Instalar | a definir | a definir |
| Rodar | a definir | a definir |
| Build | a definir | a definir |
| Testar | a definir | a definir |

Portas padrão: front 5173 (Vite) · back 8000 (uvicorn) · site estático 8080 (`py -m http.server 8080`).

## Estrutura do workspace (C:\dev\{{PROJETO}}\)
| Pasta/arquivo | O que é | Quem escreve |
|---|---|---|
| app/ | repositório Git, branch `main` | só o Orquestrador (merge) e o Docs (README) |
| app-front/ | worktree do Front, branch `front` | Front |
| app-back/ | worktree do Back, branch `back` | Back |
| app-dados/ | worktree do Dados & IA, branch `dados` | Dados |
| BRIEFING.md | negócio, público, objetivo, conteúdo, marca | Orquestrador com o usuário |
| ROADMAP.md | MVP e fases de projeto grande | Orquestrador |
| SPEC.md | objetivo, escopo, telas, **Contratos** | Orquestrador |
| TASKS.md | tarefas T-XXX com dono, status e critério de aceite | Orquestrador |
| DESIGN.md | "Escolhas do usuário" + direção, tokens e recursos | usuário (topo) e Design |
| CONTEUDO.md | textos de cada seção e SEO | Copy |
| DEPLOY.md | plataforma, variáveis e passo a passo de publicação | Deploy |
| CHANGELOG.md | uma linha por mudança de SPEC | Orquestrador |
| handoffs/ | entregas de cada agente (nomes em handoffs/LEIA.md) | cada agente o seu |
| referencias/ | prints e links de referência do usuário | usuário |

Memória entre projetos: C:\dev\cofre (ver C:\dev\cofre\00-Indice\Como funciona.md).

## Convenções
- Commits: `T-XXX: <resumo>` ou `BUG-NNN: <resumo>` (executores), `merge(T-XXX): <resumo>` (Orquestrador), `docs(T-XXX): <resumo>` (Docs), `chore(deploy): <resumo>` (Deploy, commitado pelo Orquestrador).
- Antes de começar uma tarefa, o executor sincroniza: `git merge main` no seu worktree.
- Segredos só em `.env` (fora do Git). Sempre manter `.env.example` com os nomes das variáveis.
- Textos da interface em português do Brasil, salvo pedido diferente.

## Ambiente (Windows do usuário)
- Python: `py` (não existe `python`). Venv: `py -m venv .venv`.
- A ferramenta Bash do Claude Code é o Git Bash: use `C:/dev/...` e aspas em caminhos com espaço.
- Disco C: apertado: evite dependências pesadas sem necessidade.
- Detalhes: C:\dev\cofre\Stack\Windows.md e C:\dev\cofre\Stack\Maestri.md.

## Regras
- Nunca fazer `git push` sem o usuário pedir.
- Front, Back e Dados não conversam entre si: o encaixe é garantido pela seção Contratos do SPEC.md.
- Textos de página vêm do CONTEUDO.md; dado de cliente que falta é [PREENCHER], nunca inventado.
- Publicar (deploy) só quando o usuário pedir.
- Responder sempre em português.
