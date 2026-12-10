# Contrato de sessão e início

O navegador conversa com o BFF da mesma origem em `/api`. O BFF mantém o token Parse em cookie `Secure; HttpOnly; SameSite` e o encaminha somente para Cloud Functions permitidas. Não gravar token em localStorage/sessionStorage. Escritas exigem verificação de origem/CSRF no BFF.

## Operações

| Método e caminho | Corpo | Resultado |
|---|---|---|
| POST `/api/auth/signup` | `name`, `email`, `password`, `termsAccepted`, `termsVersion` | Aceite neutro e confirmação de e-mail, sem criar sessão |
| POST `/api/auth/recover` | `email` | Resposta neutra; envia instruções se a conta existir |
| POST `/api/auth/login` | `email`, `password` | Cookie de sessão e `{ userId, displayName, companyId, companyName }` |
| GET `/api/auth/me` | — | Sessão e membership/empresa autorizada |
| POST `/api/auth/logout` | — | Revoga sessão Parse e limpa cookie |
| POST `/api/functions/v1-companies-create` | nome e segmento | Cria empresa e membership inicial |
| POST `/api/functions/v1-dashboard-summary` | filtros de competência permitidos | Indicadores exclusivamente da empresa autorizada |

Envelope de função: `result: { ok: true, data, meta: { correlationId } }` ou `result: { ok: false, error: { code, message, correlationId, details? } }`. O cliente nunca envia papel, plano ou permissão como autoridade.

Erros: `UNAUTHENTICATED`, `FORBIDDEN`, `VALIDATION_ERROR`, `CONFLICT`, `RATE_LIMITED`, `UNAVAILABLE`. O front mostra texto seguro e correlationId de suporte; nunca stack trace.
