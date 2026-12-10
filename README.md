# CormeX Finance Pay — aplicativo Flutter

Aplicativo web/PWA separado do backend. A base usa `get_it`, `go_router`, Signals planejados para estado por feature e Dio centralizado em `Core/api`. Tema: preto `#101410`, musgo `#354C36`, branco e fundo `#F5F7F4`; navegação compacta em mobile.

## Executar

Instale Flutter estável e configure `API_BASE_URL` para o BFF do ambiente. O padrão local é `http://localhost:8080/api`; configure o BFF para permitir exatamente a origem do app. Em produção, prefira servir `/api` na mesma origem.

```sh
flutter pub get
flutter run -d chrome --dart-define=APP_ENV=development --dart-define=API_BASE_URL=http://localhost:8080/api
```

O build web/PWA não deve armazenar respostas autenticadas. Para produção, use `flutter build web --release --pwa-strategy=none` até definir política de cache offline que exclua sessão, dados pessoais e documentos.

Não inclua Master Key, segredos de provedores, tokens, source maps ou credenciais no bundle web. A sessão usa cookie HttpOnly do BFF; não persista token Parse no navegador. Dados do dashboard aparecem como indisponíveis até a API responder.

## Estrutura

`lib/Src/App` contém tema e composição; `Core` contém config, roteamento, sessão e transporte; `Features` contém telas por domínio. Contratos estão em `docs/api/`. A interface é somente orientação: a autorização efetiva é do backend.

## Escopo desta base

Login, cadastro público com aceite de termos e confirmação de e-mail, recuperação de senha, onboarding persistido, shell responsivo, dashboard conectado e telas de consulta para agenda, caixa, notas e agentes. Clientes, ajuda e assinatura têm rotas-base; os módulos operacionais seguem a evolução dos contratos UI-001 a UI-102 no backend. Emissão fiscal, pagamentos e comunicação externa não são simulados como concluídos.
