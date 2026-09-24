# WHY NOT?

Aplicativo de missões para sair da rotina. O usuário recebe um desafio, decide se topa, comprova e ganha XP.

Este repositório tem o MVP completo:

- app Flutter (Android e iOS)
- API Node.js, Express e TypeScript
- PostgreSQL com Prisma
- autenticação JWT
- missões, XP, níveis, conquistas
- criação de missões e desafios de mentor
- sorteio mensal de mentores
- pulo de missão e Mentor Premium em modo de pagamento simulado
- estrutura pronta para Firebase Cloud Messaging e um gateway real

## Requisitos

- Node.js 22+
- Docker
- Flutter com Dart 3.11+ (neste computador o SDK está em `~/Downloads/Flutter Download/flutter`)

## Subir o banco e a API

Na raiz do projeto:

```bash
docker compose up -d
cd backend
cp .env.example .env
npm install
npx prisma migrate deploy
npm run seed
npm run dev
```

A API sobe em `http://localhost:3333`.

`npm test` cobre o cálculo de nível e a revisão de segurança das missões.

## Subir o app

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_URL=http://localhost:3333
```

No emulador Android use `http://10.0.2.2:3333`. Em um celular físico, use o IP da máquina na rede local. O iOS Simulator fala com `localhost`.

## Contas de teste

Senha de todas: `whynot123`

| E-mail | Papel |
| --- | --- |
| ana@whynot.app | Usuária com histórico e XP |
| leo@whynot.app | Mentor Premium |
| bia@whynot.app | Criou uma missão da comunidade |

Há dez usuários no seed, 26 missões do sistema, uma de mentor e uma da comunidade.

## Fluxo principal

1. Entrar ou criar conta.
2. Escolher categorias, tempo e se a localização pode ser usada.
3. Na home, tocar em **WHY NOT?**
4. Aceitar a missão.
5. Comprovar com foto, GPS, confirmação ou a combinação pedida.
6. Receber XP e, quando couber, uma conquista.

Se a localização for negada, o app continua com missões que não dependem de GPS. O GPS só é pedido na hora da missão.

## Preços, XP e sorteio

Nada disso fica espalhado no app. Os valores vivem em `AppConfig`, no banco:

- pulo de missão: R$ 1,99
- Mentor Premium: R$ 39,90
- sorteio: 10% dos usuários ativos, uma vez por mês
- XP por dificuldade do sistema: 50, 100, 200 e 300

Para mudar, atualize a linha em `AppConfig`. A interface lê `GET /config/public`.

O nível usa `level_xp_base` (400) e `level_xp_step` (100). No nível 12 a barra pede 1.500 XP.

## Pagamentos

`PAYMENT_PROVIDER=mock` confirma a compra sem cobrar. O registro fica em `Payment` e, no pulo, também em `SkipTransaction`. Com `stripe` ou `mercadopago` sem integração, a confirmação responde que o pagamento está indisponível.

O ponto de extensão é `backend/src/modules/payments/payments.service.ts`.

## Mentor

- Premium: `POST /payments/create` com `MENTOR_PREMIUM` e depois `POST /payments/:id/confirm`.
- Sorteio: `POST /internal/mentor/lottery` com o header `x-cron-secret`. Roda uma vez por mês, sem repetir a mesma pessoa naquele sorteio, e avisa quem foi escolhido.

## Firebase

Sem as variáveis `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL` e `FIREBASE_PRIVATE_KEY`, as notificações ficam só no app. Com a conta de serviço preenchida, a API envia push pelo FCM HTTP v1. No Flutter, `lib/core/services/push_service.dart` marca onde o token do dispositivo deve ser registrado.

## Mapa

A tela de mapa é um mock funcional: posição, destino quando a missão tem coordenada, distância e uma linha entre os dois. Troque `MapScreen` por Google Maps ou Mapbox quando houver chave.

## Segurança das missões

Texto com invasão, violência, arma, autolesão ou exposição de alguém sem consentimento é recusado. A lista está em `backend/src/lib/moderation.ts` e existe um endpoint interno de moderação manual.

## Documentação da API

Veja [docs/API.md](docs/API.md).
