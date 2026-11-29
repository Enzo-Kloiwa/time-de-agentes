# SPEC — {{PROJETO}}

## Objetivo
A definir (uma frase).

## Escopo
### Entra
- 
### Não entra (por enquanto)
- 

## Telas
| Tela | Rota/arquivo | O que tem | Estados (vazio, carregando, erro, sucesso) |
|---|---|---|---|

## Regras de negócio
- 

## Contratos
Cada rota registra: método, URL, request e response em JSON de exemplo, códigos de erro. Front e Back seguem EXATAMENTE isto.

Modelo:
### POST /api/exemplo
- Request:
```json
{ "campo": "valor" }
```
- 201:
```json
{ "id": 1, "campo": "valor" }
```
- 422: `{ "detail": "campo obrigatório" }`

## Dados
| Entidade | Campos (tipo) | Observações |
|---|---|---|
