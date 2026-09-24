export const CONFIG_DEFAULTS: { key: string; value: string; description: string }[] = [
  {
    key: "skip_price_cents",
    value: "199",
    description: "Preço para pular uma missão, em centavos de real",
  },
  {
    key: "mentor_premium_price_cents",
    value: "3990",
    description: "Preço do Mentor Premium, em centavos de real",
  },
  {
    key: "mentor_lottery_percent",
    value: "10",
    description: "Percentual de usuários ativos sorteados como Mentor a cada mês",
  },
  {
    key: "xp_easy",
    value: "50",
    description: "XP de missões do sistema com dificuldade fácil",
  },
  {
    key: "xp_medium",
    value: "100",
    description: "XP de missões do sistema com dificuldade média",
  },
  {
    key: "xp_hard",
    value: "200",
    description: "XP de missões do sistema com dificuldade difícil",
  },
  {
    key: "xp_mentor",
    value: "300",
    description: "XP base de referência para desafios de mentor",
  },
  {
    key: "level_xp_base",
    value: "400",
    description: "XP necessário para sair do nível 1",
  },
  {
    key: "level_xp_step",
    value: "100",
    description: "XP adicional exigido a cada nível",
  },
  {
    key: "xp_user_mission_min",
    value: "20",
    description: "XP mínimo de uma missão criada por usuário",
  },
  {
    key: "xp_user_mission_max",
    value: "250",
    description: "XP máximo de uma missão criada por usuário comum",
  },
  {
    key: "xp_mentor_mission_max",
    value: "500",
    description: "XP máximo de um desafio de mentor",
  },
  {
    key: "user_mission_creation_enabled",
    value: "true",
    description: "Libera a criação de missões para usuários comuns",
  },
  {
    key: "auto_approve_missions",
    value: "true",
    description: "Aprova missões que passam na revisão de segurança",
  },
  {
    key: "gps_default_radius_meters",
    value: "150",
    description: "Raio padrão para validar GPS, em metros",
  },
  {
    key: "active_user_days",
    value: "30",
    description: "Janela em dias para considerar um usuário ativo no sorteio",
  },
  {
    key: "video_proof_enabled",
    value: "false",
    description: "Quando false, vídeo ainda não conclui missão; a arquitetura permanece pronta",
  },
];
