# API WHY NOT

Base local: `http://localhost:3333`

Rotas protegidas usam `Authorization: Bearer <accessToken>`.

O access token dura 15 minutos. O refresh token dura 30 dias. `POST /auth/refresh` gira os dois.

Erros seguem este formato:

```json
{ "error": { "code": "MISSION_EXPIRED", "message": "O tempo dessa missão acabou." } }
```

## Saúde

`GET /health`

## Auth

`POST /auth/register`

```json
{ "name": "Ana", "username": "ana", "email": "ana@whynot.app", "password": "whynot123", "birthDate": "1998-05-12" }
```

`POST /auth/login`

```json
{ "email": "ana@whynot.app", "password": "whynot123" }
```

Resposta de login e cadastro:

```json
{ "user": {}, "tokens": { "accessToken": "", "refreshToken": "", "expiresIn": "15m" } }
```

`POST /auth/refresh` com `{ "refreshToken": "" }`

`POST /auth/logout` com `{ "refreshToken": "" }` → 204

`POST /auth/forgot-password` com `{ "email": "" }`

Em desenvolvimento a resposta pode incluir `resetToken`. Em produção a mensagem é sempre a mesma, para não revelar se o e-mail existe.

`POST /auth/reset-password` com `{ "token": "", "password": "" }`

## Usuário

`GET /users/me`

`PATCH /users/me` com `name`, `avatarUrl` e/ou `fcmToken`

`GET /users/me/preferences`

`PUT /users/me/preferences`

```json
{
  "categorySlugs": ["exploracao", "comida"],
  "availableMinutes": 60,
  "locationEnabled": false,
  "difficulty": null,
  "completeOnboarding": true
}
```

`GET /users/me/history?page=1&limit=20`

`GET /users/me/achievements`

## Catálogo

`GET /categories`

`GET /config/public` devolve preços, XP, percentual do sorteio e se a criação de missões está liberada.

`GET /achievements`

## Missões

`GET /missions/random` oferece uma missão do catálogo ou devolve a que já está aberta.

`POST /missions/request`

```json
{ "minutes": 10, "place": "store" }
```

Gera um desafio para aquele tempo e lugar (`street`, `home`, `store`, `cafe`, `park`, `work`, `campus`, `mall`, `transit`, `restaurant`). A comprovação é foto ou vídeo.

`GET /missions/active`

`GET /missions/explore?category=&source=SYSTEM|USER|MENTOR&page=1&limit=20`

`GET /missions/created`

`POST /missions/create`

```json
{
  "title": "Fotografe um banco de praça",
  "description": "Encontre um banco em uma praça pública e fotografe o lugar.",
  "categorySlug": "cidade",
  "difficulty": "EASY",
  "estimatedMinutes": 20,
  "proofType": "PHOTO",
  "xpReward": 40
}
```

`GET /missions/:id` aceita id da missão ou da atribuição aberta.

`POST /missions/:id/accept`

`POST /missions/:id/complete`

```json
{ "photoUrl": "/uploads/arquivo.jpg", "latitude": -23.5, "longitude": -46.6, "confirmed": true }
```

A prova entra na fila. O XP só entra depois da validação.

`GET /missions/reviews` lista provas de outras pessoas. Qualquer conta autenticada valida. A própria prova não aparece.

`POST /missions/reviews/:assignmentId`

```json
{ "decision": "APPROVED" }
```

`decision` também pode ser `REJECTED`. Duas pessoas na mesma prova: a primeira fecha, a segunda recebe `ALREADY_REVIEWED`. Validar a própria missão responde `SELF_REVIEW`.

`POST /missions/:id/skip` cria o pagamento pendente do pulo. A confirmação é `POST /payments/:id/confirm`, que registra o skip e devolve a próxima missão.

## Mentor

Mentor só cria desafio. Não valida prova e não tem cota diária.

`GET /mentor/status`

`POST /mentor/apply` cria o pagamento do Premium.

`GET /mentor/challenges`

`POST /mentor/challenge` mesmo corpo da criação de missão. Exige mentor ativo.

## Pagamentos

`POST /payments/create`

```json
{ "type": "SKIP", "assignmentId": "uuid" }
```

`type` também pode ser `MENTOR_PREMIUM`.

`POST /payments/:id/confirm`

Com `PAYMENT_PROVIDER=mock`, o status vira `MOCK_CONFIRMED`. Sem gateway configurado, a API responde `PAYMENT_UNAVAILABLE` e não marca o pagamento como pago.

## Notificações e upload

`GET /notifications`

`PATCH /notifications/:id/read`

`POST /uploads/image` com campo `file` (JPG, PNG ou WEBP, até 5 MB). A resposta traz `url` relativa, por exemplo `/uploads/arquivo.jpg`.

## Rotas internas

Header `x-cron-secret` igual a `CRON_SECRET`.

`POST /internal/mentor/lottery`

`POST /internal/missions/:id/moderate`

```json
{ "status": "ACTIVE", "reason": "opcional" }
```

`status` pode ser `REJECTED`.
