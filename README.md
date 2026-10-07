# WHY NOT?

Missões curtas para sair da rotina. A pessoa pede um desafio, escolhe se vem do app ou de um mentor, comprova com foto ou vídeo e sobe de nível.

O repositório junta o app, a API e a landing. O banco guarda usuários, missões, XP e conquistas. Os preços e as regras de nível ficam em configuração, não espalhados no código do app.

[Documentação da API](docs/API.md)

## Arquitetura

```mermaid
flowchart LR
  subgraph clientes
    App["App Flutter\niOS e Android"]
    Web["Landing\nReact + Vite"]
  end

  API["API Express\nTypeScript · :3333"]
  DB[("PostgreSQL\nPrisma")]
  Files["Uploads\nfoto e vídeo"]
  Push["FCM\nopcional"]

  App -->|"JWT · Dio"| API
  API --> DB
  API --> Files
  API -.-> Push
```

O app fala só com a API. A landing é uma página pública e não autentica ninguém. O PostgreSQL sobe pelo Docker na porta **5433**.

### App

Flutter, Riverpod e go_router. O idioma segue o do aparelho: inglês, português ou espanhol.

| Aba | O que faz |
| --- | --- |
| Início | Perfil, XP e o pedido de missão |
| Explorar | Jogadores e missões ranqueadas |
| + | Criar desafio. Só mentor |
| Medalhas | Conquistas, rank e ranking |
| Você | Perfil, histórico, validação e mentor |

Pedir uma missão abre duas portas: **missão do app** (tempo + lugar) ou **missão de mentor** (catálogo). A missão em si só aparece depois do pedido.

### API

Node.js, Express e TypeScript. Cada área mora em `backend/src/modules`.

| Rota | Módulo |
| --- | --- |
| `/auth` | Cadastro, login, refresh e senha |
| `/users` | Perfil, preferências, histórico e conquistas |
| `/missions` | Pedido, aceite, prova, validação da comunidade, nota e pulo |
| `/mentor` | Status e criação de desafio |
| `/payments` | Pulo e Mentor Premium |
| `/uploads` | Foto e vídeo |
| `/notifications` | Caixa do app |
| `/internal` | Sorteio mensal e moderação, com segredo de cron |

O access token dura 15 minutos. O refresh dura 30 dias. Erros voltam assim:

```json
{ "error": { "code": "MISSION_EXPIRED", "message": "O tempo dessa missão acabou." } }
```

### Dados

Prisma. O fluxo de uma missão passa por três registros: o desafio (`Mission`), a oferta para uma pessoa (`MissionAssignment`) e a conclusão (`MissionCompletion`), que pode levar nota de 1 a 5.

Conquistas usam critério no banco: quantidade de missões, dias seguidos, dificuldade, categoria, XP ou mentor. As **5 primeiras pessoas** a fechar **500 dias seguidos** entram no mural e ganham o ícone exclusivo.

## Loop

```mermaid
sequenceDiagram
  participant P as Pessoa
  participant App as App
  participant API as API
  participant C as Comunidade

  P->>App: Solicitar missão
  App->>P: App ou mentor
  App->>API: POST /missions/request ou /missions/:id/offer
  API-->>App: Missão oferecida
  P->>App: Aceitar e enviar prova
  App->>API: POST /missions/:id/complete
  API-->>App: Prova na fila
  C->>API: POST /missions/reviews/:id
  API-->>App: XP, nível e conquistas
```

Mentor só publica desafio. A validação é de qualquer conta, menos a da própria prova.

Lugares aceitos no pedido: `street`, `home`, `store`, `cafe`, `park`, `work`, `campus`, `mall`, `transit`, `restaurant`. A API também entende apelidos em português, como `casa` e `rua`.

## Pastas

```text
.
├── mobile/     app Flutter
├── backend/    API, Prisma e seed
├── web/        landing React
├── docs/       contrato da API
└── docker-compose.yml
```

## Subir localmente

Node.js 22+, Docker e Flutter com Dart 3.11+.

```bash
docker compose up -d
cd backend
cp .env.example .env
npm install
npx prisma migrate deploy
npm run seed
npm run dev
```

A API fica em `http://localhost:3333`. `npm test` cobre nível, moderação e o banco de desafios.

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_URL=http://localhost:3333
```

No emulador Android use `http://10.0.2.2:3333`. No iOS Simulator, `localhost` funciona. Em um celular físico, use o IP da máquina na rede.

Landing:

```bash
cd web
npm install
npm run dev
```

## Contas de teste

Senha de todas: `whynot123`

| E-mail | Papel |
| --- | --- |
| ana@whynot.app | Histórico e XP |
| leo@whynot.app | Mentor Premium |
| bia@whynot.app | Missão da comunidade |

O seed também cria outros jogadores, o catálogo de missões e as conquistas.

## O que fica configurável

Preço do pulo, Mentor Premium, percentual do sorteio e XP por dificuldade vivem em `AppConfig`. O app lê `GET /config/public`. O nível usa base 400 e passo 100.

`PAYMENT_PROVIDER=mock` confirma a compra sem cobrar. Sem gateway real, a API recusa a confirmação em vez de marcar como pago. O ponto de extensão é `backend/src/modules/payments/payments.service.ts`.

Sem as variáveis do Firebase, o aviso fica só dentro do app. Com a conta de serviço, a API envia push pelo FCM.

Texto de missão com violência, arma, invasão ou exposição de alguém sem consentimento é recusado em `backend/src/lib/moderation.ts`.
