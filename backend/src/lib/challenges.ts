import { type AppLocale, pickCopy } from "./locale";

export const PLACES = [
  "street",
  "home",
  "store",
  "cafe",
  "park",
  "work",
  "campus",
  "mall",
  "transit",
  "restaurant",
] as const;

export type PlaceSlug = (typeof PLACES)[number];

export const PLACE_LABELS: Record<PlaceSlug, string> = {
  street: "Street",
  home: "Home",
  store: "Store",
  cafe: "Cafe",
  park: "Park",
  work: "Work",
  campus: "Campus",
  mall: "Mall",
  transit: "Transit",
  restaurant: "Restaurant",
};

const ALIASES: Record<string, PlaceSlug> = {
  rua: "street",
  casa: "home",
  mercado: "store",
  supermarket: "store",
  grocery: "store",
  cafe: "cafe",
  parque: "park",
  trabalho: "work",
  faculdade: "campus",
  university: "campus",
  shopping: "mall",
  onibus: "transit",
  metro: "transit",
  subway: "transit",
  padaria: "restaurant",
  bakery: "restaurant",
};

type Template = {
  title: string;
  description: string;
  minutes: number;
  category: string;
  proof: "PHOTO" | "VIDEO";
  rules: string;
};

const bank: Record<PlaceSlug, Template[]> = {
  store: [
    {
      title: "Blue label hunt",
      description: "Walk a few aisles and pick up one item with a blue label. Photo of the item in your hand. No other people in frame.",
      minutes: 5,
      category: "comida",
      proof: "PHOTO",
      rules: "Put it back if you are not buying it. Do not block the aisle.",
    },
    {
      title: "Ten aisles, one color",
      description: "In 10 minutes, pass ten aisles and find something with a blue label. Photo of the product and an empty aisle behind it.",
      minutes: 10,
      category: "comida",
      proof: "PHOTO",
      rules: "Walk, do not run. Skip crowded aisles.",
    },
    {
      title: "Would never buy",
      description: "Find a product you would never buy. Film 8 seconds saying why, pointing only at the item.",
      minutes: 8,
      category: "comida",
      proof: "VIDEO",
      rules: "No faces. Just the product and your voice.",
    },
    {
      title: "Three-ingredient plate",
      description: "Build an imaginary meal from three items in the store. Photo of the three together in a cart or basket.",
      minutes: 12,
      category: "comida",
      proof: "PHOTO",
      rules: "You can put back anything you will not buy.",
    },
  ],
  home: [
    {
      title: "One page out loud",
      description: "Open any book or a reading app and read one page out loud. Film only the page or screen for 15 seconds.",
      minutes: 10,
      category: "aleatorio",
      proof: "VIDEO",
      rules: "Do not film anyone else at home without consent.",
    },
    {
      title: "Fridge remix",
      description: "Open the fridge and cook something with only what is already there. Photo of the finished plate. You do not need to appear.",
      minutes: 20,
      category: "comida",
      proof: "PHOTO",
      rules: "No delivery. Only what you already have.",
    },
    {
      title: "Window now",
      description: "Go to a window and film 10 seconds of what is happening outside. No zoom on neighbors.",
      minutes: 5,
      category: "fotografia",
      proof: "VIDEO",
      rules: "Sky, street, trees. No faces in other homes.",
    },
    {
      title: "One line on paper",
      description: "Write one line about your day and photograph only the paper.",
      minutes: 8,
      category: "criatividade",
      proof: "PHOTO",
      rules: "Ugly handwriting counts. Writing is the point.",
    },
  ],
  street: [
    {
      title: "First yellow thing",
      description: "Step outside and photograph the first yellow thing that catches your eye.",
      minutes: 8,
      category: "aleatorio",
      proof: "PHOTO",
      rules: "Public space. Do not aim the camera at anyone's face.",
    },
    {
      title: "Fifteen minutes, no headphones",
      description: "Walk with no headphones and no scrolling. At the end, film 8 seconds of the ground and the street you used.",
      minutes: 15,
      category: "cidade",
      proof: "VIDEO",
      rules: "Stay on public sidewalks.",
    },
    {
      title: "Public bench",
      description: "Sit on a public bench for a few minutes and photograph the view, not the people.",
      minutes: 12,
      category: "cidade",
      proof: "PHOTO",
      rules: "No photos of anyone sitting nearby.",
    },
  ],
  work: [
    {
      title: "Different water stop",
      description: "Get water or coffee from a spot you almost never use. Photo of the cup in the new place.",
      minutes: 8,
      category: "cidade",
      proof: "PHOTO",
      rules: "No screens, badges, or documents in the shot.",
    },
    {
      title: "Hallway hello",
      description: "Greet someone politely. Then film 6 seconds of an empty hallway and say only: done.",
      minutes: 6,
      category: "social",
      proof: "VIDEO",
      rules: "Do not record the other person.",
    },
  ],
  park: [
    {
      title: "Sky check",
      description: "Stop in an open public spot and film the sky for 10 seconds.",
      minutes: 8,
      category: "natureza",
      proof: "VIDEO",
      rules: "Public area only. No drones.",
    },
    {
      title: "Unexpected green",
      description: "Find a plant in a place you did not expect and photograph it up close.",
      minutes: 10,
      category: "natureza",
      proof: "PHOTO",
      rules: "Do not pick leaves. Just look.",
    },
    {
      title: "Faster twenty steps",
      description: "Walk a faster loop and film your feet for 8 seconds at the end.",
      minutes: 10,
      category: "fitness",
      proof: "VIDEO",
      rules: "Do not block runners or pets.",
    },
  ],
  cafe: [
    {
      title: "Never ordered that",
      description: "Order something you have never tried. Photo of the cup or plate on the table.",
      minutes: 15,
      category: "comida",
      proof: "PHOTO",
      rules: "Small is fine. No other tables in the shot.",
    },
    {
      title: "Staff pick",
      description: "Ask what is selling most today and order that. Photo of the order.",
      minutes: 12,
      category: "comida",
      proof: "PHOTO",
      rules: "Keep it short. Do not film staff.",
    },
  ],
  transit: [
    {
      title: "Window ride",
      description: "Film 8 seconds of the view through the window. No passengers in frame.",
      minutes: 5,
      category: "cidade",
      proof: "VIDEO",
      rules: "Low volume. No flash. No faces.",
    },
    {
      title: "Sound of the trip",
      description: "Record 10 seconds of the train, bus, or tram with the camera on the floor or window.",
      minutes: 6,
      category: "criatividade",
      proof: "VIDEO",
      rules: "Do not film people. Do not block the aisle.",
    },
  ],
  campus: [
    {
      title: "Unused path",
      description: "Take a ramp, path, or hallway you almost never use. Photo of the path, no one in the center.",
      minutes: 10,
      category: "exploracao",
      proof: "PHOTO",
      rules: "Public campus areas only.",
    },
    {
      title: "New bench",
      description: "Sit on a bench you have never used and photograph the view.",
      minutes: 8,
      category: "cidade",
      proof: "PHOTO",
      rules: "No photos of people studying nearby.",
    },
  ],
  mall: [
    {
      title: "Wrong window",
      description: "Find a storefront you never enter and photograph only the window display.",
      minutes: 8,
      category: "exploracao",
      proof: "PHOTO",
      rules: "No shoppers in the shot.",
    },
    {
      title: "Skip the escalator",
      description: "Take the stairs instead of the escalator. Film 8 seconds of your feet halfway up or down.",
      minutes: 6,
      category: "fitness",
      proof: "VIDEO",
      rules: "Do not block anyone climbing.",
    },
  ],
  restaurant: [
    {
      title: "Off-menu for you",
      description: "Order a dish or drink that is not your usual. Photo on the table.",
      minutes: 15,
      category: "comida",
      proof: "PHOTO",
      rules: "No other tables. No staff on camera.",
    },
    {
      title: "Today's special",
      description: "Ask what people are ordering most and get that. Photo of the item.",
      minutes: 10,
      category: "social",
      proof: "PHOTO",
      rules: "Short question. Do not film staff.",
    },
  ],
};

type LocalizedCopy = { title: string; description: string; rules: string };

const PLACE_I18N: Record<PlaceSlug, Record<AppLocale, string>> = {
  street: { en: "Street", pt: "Rua", es: "Calle" },
  home: { en: "Home", pt: "Casa", es: "Casa" },
  store: { en: "Store", pt: "Loja", es: "Tienda" },
  cafe: { en: "Cafe", pt: "Café", es: "Café" },
  park: { en: "Park", pt: "Parque", es: "Parque" },
  work: { en: "Work", pt: "Trabalho", es: "Trabajo" },
  campus: { en: "Campus", pt: "Campus", es: "Campus" },
  mall: { en: "Mall", pt: "Mall", es: "Mall" },
  transit: { en: "Transit", pt: "Transporte", es: "Transporte" },
  restaurant: { en: "Restaurant", pt: "Restaurante", es: "Restaurante" },
};

const QUEST_I18N: Record<string, Record<Exclude<AppLocale, "en">, LocalizedCopy>> = {
  "Blue label hunt": {
    pt: { title: "Caça ao rótulo azul", description: "Passe por alguns corredores e pegue um item com rótulo azul. Foto do item na mão. Sem outras pessoas no quadro.", rules: "Devolva se não for comprar. Não bloqueie o corredor." },
    es: { title: "Caza de etiqueta azul", description: "Recorre unos pasillos y toma un artículo con etiqueta azul. Foto del artículo en la mano. Sin otras personas en el encuadre.", rules: "Devuélvelo si no lo compras. No bloquees el pasillo." },
  },
  "Ten aisles, one color": {
    pt: { title: "Dez corredores, uma cor", description: "Em 10 minutos, passe por dez corredores e ache algo com rótulo azul. Foto do produto e de um corredor vazio atrás.", rules: "Ande, não corra. Pule corredores cheios." },
    es: { title: "Diez pasillos, un color", description: "En 10 minutos, pasa por diez pasillos y encuentra algo con etiqueta azul. Foto del producto y un pasillo vacío detrás.", rules: "Camina, no corras. Salta pasillos llenos." },
  },
  "Would never buy": {
    pt: { title: "Nunca compraria", description: "Ache um produto que você nunca compraria. Filme 8 segundos dizendo o porquê, apontando só para o item.", rules: "Sem rostos. Só o produto e a sua voz." },
    es: { title: "Nunca lo compraría", description: "Encuentra un producto que nunca comprarías. Graba 8 segundos diciendo por qué, señalando solo el artículo.", rules: "Sin caras. Solo el producto y tu voz." },
  },
  "Three-ingredient plate": {
    pt: { title: "Prato de três itens", description: "Monte um prato imaginário com três itens da loja. Foto dos três juntos no carrinho ou cesta.", rules: "Pode devolver o que não for comprar." },
    es: { title: "Plato de tres ingredientes", description: "Arma un plato imaginario con tres artículos de la tienda. Foto de los tres juntos en el carrito o cesta.", rules: "Puedes devolver lo que no vayas a comprar." },
  },
  "One page out loud": {
    pt: { title: "Uma página em voz alta", description: "Abra qualquer livro ou app de leitura e leia uma página em voz alta. Filme só a página ou a tela por 15 segundos.", rules: "Não filme ninguém em casa sem consentimento." },
    es: { title: "Una página en voz alta", description: "Abre cualquier libro o app de lectura y lee una página en voz alta. Graba solo la página o la pantalla durante 15 segundos.", rules: "No grabes a nadie en casa sin consentimiento." },
  },
  "Fridge remix": {
    pt: { title: "Remix da geladeira", description: "Abra a geladeira e prepare algo só com o que já está lá. Foto do prato pronto. Você não precisa aparecer.", rules: "Sem delivery. Só o que você já tem." },
    es: { title: "Remix de la nevera", description: "Abre la nevera y cocina algo solo con lo que ya hay. Foto del plato listo. No tienes que salir.", rules: "Sin delivery. Solo lo que ya tienes." },
  },
  "Window now": {
    pt: { title: "Janela agora", description: "Vá até uma janela e filme 10 segundos do que está acontecendo lá fora. Sem zoom em vizinhos.", rules: "Céu, rua, árvores. Sem rostos em outras casas." },
    es: { title: "Ventana ahora", description: "Ve a una ventana y graba 10 segundos de lo que pasa afuera. Sin zoom a vecinos.", rules: "Cielo, calle, árboles. Sin caras en otras casas." },
  },
  "One line on paper": {
    pt: { title: "Uma linha no papel", description: "Escreva uma linha sobre o seu dia e fotografe só o papel.", rules: "Letra feia vale. Escrever é o ponto." },
    es: { title: "Una línea en papel", description: "Escribe una línea sobre tu día y fotografía solo el papel.", rules: "La letra fea cuenta. Escribir es el punto." },
  },
  "First yellow thing": {
    pt: { title: "Primeira coisa amarela", description: "Saia e fotografe a primeira coisa amarela que chamar sua atenção.", rules: "Espaço público. Não aponte a câmera para o rosto de ninguém." },
    es: { title: "La primera cosa amarilla", description: "Sal y fotografía la primera cosa amarilla que te llame la atención.", rules: "Espacio público. No apuntes la cámara a la cara de nadie." },
  },
  "Fifteen minutes, no headphones": {
    pt: { title: "Quinze minutos sem fone", description: "Ande sem fone e sem scroll. No fim, filme 8 segundos do chão e da rua que você usou.", rules: "Fique nas calçadas públicas." },
    es: { title: "Quince minutos sin auriculares", description: "Camina sin auriculares y sin scroll. Al final, graba 8 segundos del suelo y de la calle que usaste.", rules: "Quédate en aceras públicas." },
  },
  "Public bench": {
    pt: { title: "Banco público", description: "Sente em um banco público por alguns minutos e fotografe a vista, não as pessoas.", rules: "Sem fotos de quem estiver sentado perto." },
    es: { title: "Banco público", description: "Siéntate en un banco público unos minutos y fotografía la vista, no a la gente.", rules: "Sin fotos de quien esté sentado cerca." },
  },
  "Different water stop": {
    pt: { title: "Outra parada de água", description: "Pegue água ou café em um lugar que você quase não usa. Foto do copo no lugar novo.", rules: "Sem telas, crachás ou documentos na foto." },
    es: { title: "Otra parada de agua", description: "Toma agua o café en un lugar que casi nunca usas. Foto del vaso en el sitio nuevo.", rules: "Sin pantallas, credenciales ni documentos en la foto." },
  },
  "Hallway hello": {
    pt: { title: "Oi no corredor", description: "Cumprimente alguém com educação. Depois filme 6 segundos de um corredor vazio e diga só: feito.", rules: "Não grave a outra pessoa." },
    es: { title: "Hola en el pasillo", description: "Saluda a alguien con educación. Luego graba 6 segundos de un pasillo vacío y di solo: hecho.", rules: "No grabes a la otra persona." },
  },
  "Sky check": {
    pt: { title: "Check do céu", description: "Pare em um espaço público aberto e filme o céu por 10 segundos.", rules: "Só área pública. Sem drone." },
    es: { title: "Chequeo del cielo", description: "Párate en un espacio público abierto y graba el cielo durante 10 segundos.", rules: "Solo área pública. Sin dron." },
  },
  "Unexpected green": {
    pt: { title: "Verde inesperado", description: "Ache uma planta em um lugar que você não esperava e fotografe de perto.", rules: "Não arranque folhas. Só olhe." },
    es: { title: "Verde inesperado", description: "Encuentra una planta en un lugar que no esperabas y fotografíala de cerca.", rules: "No arranques hojas. Solo mira." },
  },
  "Faster twenty steps": {
    pt: { title: "Vinte passos mais rápidos", description: "Faça um loop mais rápido e filme seus pés por 8 segundos no fim.", rules: "Não atrapalhe quem corre ou passeia com pet." },
    es: { title: "Veinte pasos más rápidos", description: "Haz un loop más rápido y graba tus pies 8 segundos al final.", rules: "No bloquees a quien corre o pasea con mascota." },
  },
  "Never ordered that": {
    pt: { title: "Nunca pedi isso", description: "Peça algo que você nunca experimentou. Foto do copo ou do prato na mesa.", rules: "Pequeno vale. Sem outras mesas no quadro." },
    es: { title: "Nunca lo pedí", description: "Pide algo que nunca hayas probado. Foto de la taza o el plato en la mesa.", rules: "Pequeño vale. Sin otras mesas en el encuadre." },
  },
  "Staff pick": {
    pt: { title: "Escolha da casa", description: "Pergunte o que mais vende hoje e peça isso. Foto do pedido.", rules: "Seja breve. Não filme a equipe." },
    es: { title: "La del día", description: "Pregunta qué se vende más hoy y pide eso. Foto del pedido.", rules: "Sé breve. No grabes al personal." },
  },
  "Window ride": {
    pt: { title: "Janela do caminho", description: "Filme 8 segundos da vista pela janela. Sem passageiros no quadro.", rules: "Volume baixo. Sem flash. Sem rostos." },
    es: { title: "Ventana del viaje", description: "Graba 8 segundos de la vista por la ventana. Sin pasajeros en el encuadre.", rules: "Volumen bajo. Sin flash. Sin caras." },
  },
  "Sound of the trip": {
    pt: { title: "Som da viagem", description: "Grave 10 segundos do trem, ônibus ou bonde com a câmera no chão ou na janela.", rules: "Não filme pessoas. Não bloqueie o corredor." },
    es: { title: "Sonido del viaje", description: "Graba 10 segundos del tren, bus o tranvía con la cámara en el suelo o la ventana.", rules: "No grabes personas. No bloquees el pasillo." },
  },
  "Unused path": {
    pt: { title: "Caminho que você não usa", description: "Pegue uma rampa, trilha ou corredor que você quase nunca usa. Foto do caminho, sem ninguém no centro.", rules: "Só áreas públicas do campus." },
    es: { title: "Camino que no usas", description: "Toma una rampa, sendero o pasillo que casi nunca usas. Foto del camino, sin nadie en el centro.", rules: "Solo áreas públicas del campus." },
  },
  "New bench": {
    pt: { title: "Banco novo", description: "Sente em um banco que você nunca usou e fotografe a vista.", rules: "Sem fotos de quem estiver estudando perto." },
    es: { title: "Banco nuevo", description: "Siéntate en un banco que nunca hayas usado y fotografía la vista.", rules: "Sin fotos de quien esté estudiando cerca." },
  },
  "Wrong window": {
    pt: { title: "Vitrine errada", description: "Ache uma loja em que você nunca entra e fotografe só a vitrine.", rules: "Sem clientes no quadro." },
    es: { title: "Escaparate equivocado", description: "Encuentra un local al que nunca entras y fotografía solo el escaparate.", rules: "Sin clientes en el encuadre." },
  },
  "Skip the escalator": {
    pt: { title: "Pule a escada rolante", description: "Suba ou desça pela escada comum. Filme 8 segundos dos seus pés no meio do caminho.", rules: "Não bloqueie quem estiver subindo." },
    es: { title: "Salta la escalera mecánica", description: "Usa las escaleras normales. Graba 8 segundos de tus pies a mitad de camino.", rules: "No bloquees a quien sube." },
  },
  "Off-menu for you": {
    pt: { title: "Fora do seu usual", description: "Peça um prato ou bebida que não seja o seu de sempre. Foto na mesa.", rules: "Sem outras mesas. Sem equipe na câmera." },
    es: { title: "Fuera de lo habitual", description: "Pide un plato o bebida que no sea lo de siempre. Foto en la mesa.", rules: "Sin otras mesas. Sin personal en cámara." },
  },
  "Today's special": {
    pt: { title: "O especial de hoje", description: "Pergunte o que mais estão pedindo e peça isso. Foto do item.", rules: "Pergunta curta. Não filme a equipe." },
    es: { title: "El especial de hoy", description: "Pregunta qué se pide más y pide eso. Foto del plato.", rules: "Pregunta corta. No grabes al personal." },
  },
};

export function resolvePlace(value: string): PlaceSlug | null {
  const key = value.trim().toLowerCase();
  if ((PLACES as readonly string[]).includes(key)) return key as PlaceSlug;
  return ALIASES[key] ?? null;
}

export type QuestDifficulty = "EASY" | "MEDIUM" | "HARD";

function tierOf(minutes: number): QuestDifficulty {
  if (minutes <= 8) return "EASY";
  if (minutes <= 12) return "MEDIUM";
  return "HARD";
}

const DIFFICULTY_FLOOR: Record<QuestDifficulty, number> = { EASY: 5, MEDIUM: 10, HARD: 15 };

const INTENSITY: Record<QuestDifficulty, Record<AppLocale, string>> = {
  EASY: {
    en: "Light version. One clear proof is enough.",
    pt: "Versão leve. Uma prova clara basta.",
    es: "Versión ligera. Una prueba clara basta.",
  },
  MEDIUM: { en: "", pt: "", es: "" },
  HARD: {
    en: "Hard mode: do it in two different spots before you record.",
    pt: "Modo difícil: faça em dois pontos diferentes antes de gravar.",
    es: "Modo difícil: hazlo en dos puntos distintos antes de grabar.",
  },
};

export function pickChallenge(
  place: PlaceSlug,
  minutes: number,
  locale: AppLocale = "en",
  difficulty?: QuestDifficulty,
) {
  const all = bank[place];
  const fitting = all.filter((item) => item.minutes <= minutes);
  const base = fitting.length > 0 ? fitting : [...all].sort((a, b) => a.minutes - b.minutes).slice(0, 1);
  const matched = difficulty ? base.filter((item) => tierOf(item.minutes) === difficulty) : base;
  const list = matched.length > 0 ? matched : base;
  const picked = list[Math.floor(Math.random() * list.length)];
  const localized = locale === "en" ? null : QUEST_I18N[picked.title]?.[locale];
  const chosen = difficulty ?? tierOf(picked.minutes);
  const floor = DIFFICULTY_FLOOR[chosen];
  const rules = localized?.rules ?? picked.rules;
  const spice = INTENSITY[chosen][locale];
  return {
    ...picked,
    title: localized?.title ?? picked.title,
    description: localized?.description ?? picked.description,
    rules: spice ? `${rules} ${spice}` : rules,
    difficulty: chosen,
    estimatedMinutes: difficulty
      ? Math.max(floor, Math.min(minutes, picked.minutes))
      : Math.min(minutes, Math.max(picked.minutes, 5)),
    place,
    placeLabel: pickCopy(locale, PLACE_I18N[place]),
  };
}

export function isPlace(value: string): value is PlaceSlug {
  return resolvePlace(value) != null;
}
