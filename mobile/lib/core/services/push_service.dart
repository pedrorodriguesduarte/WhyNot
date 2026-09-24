/// Registro do token FCM.
///
/// O app guarda notificações na API e está pronto para receber push.
/// Quando o projeto Firebase existir, adicione `firebase_messaging`, inicialize
/// o app e chame [registerToken] com o token do dispositivo.
class PushService {
  const PushService();

  static const configured = false;
}
