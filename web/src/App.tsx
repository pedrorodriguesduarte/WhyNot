import { useEffect, useState, type ReactNode } from "react";
import { APP_STORE_URL, PLAY_STORE_URL } from "./links";

const nav = [
  { href: "#app", label: "O app" },
  { href: "#como", label: "Como funciona" },
  { href: "#missoes", label: "Missões" },
  { href: "#mentor", label: "Mentor" },
];

const tabs = ["Início", "Explorar", "Criar", "Conquistas", "Perfil"];

const steps = [
  {
    n: "01",
    title: "Escolhe o ritmo",
    text: "Você diz o tempo livre e se pode sair. Na maior parte das vezes, a missão que aparece é lá fora.",
  },
  {
    n: "02",
    title: "Toca em WHY NOT?",
    text: "Uma missão aparece na hora. Você aceita ou deixa passar. Sem feed e sem lista para enrolar.",
  },
  {
    n: "03",
    title: "Comprova e ganha XP",
    text: "Foto, mapa ou um ok. A barra sobe, o nível acompanha e a conquista entra quando couber.",
  },
];

const outside = [
  ["Exploração", "Fácil", "45 min", "50 XP", "Foto", "Ache um lugar novo"],
  ["Comida", "Fácil", "30 min", "50 XP", "Foto", "Peça o que você nunca pede"],
  ["Social", "Fácil", "15 min", "50 XP", "Ok", "Diga oi de verdade"],
  ["Cidade", "Fácil", "20 min", "50 XP", "Ok", "Quinze minutos sem fone"],
  ["Natureza", "Médio", "45 min", "100 XP", "Foto + GPS", "Ache água"],
  ["Exploração", "Médio", "40 min", "100 XP", "Foto + GPS", "Uma rua que você não conhece"],
  ["Cidade", "Fácil", "15 min", "50 XP", "Ok", "Dez minutos num banco de praça"],
  ["Comida", "Fácil", "25 min", "50 XP", "Foto", "Café em outro balcão"],
] as const;

const home = [
  ["Casa", "Fácil", "20 min", "50 XP", "Ok", "Leia a Bíblia"],
  ["Casa", "Fácil", "40 min", "50 XP", "Foto", "Mexidão da geladeira"],
] as const;

function MissionCard({ mission }: { mission: readonly [string, string, string, string, string, string] }) {
  const [tag, level, minutes, xp, proof, title] = mission;
  return (
    <article>
      <header>
        <span>{tag}</span>
        <span>{level}</span>
      </header>
      <h3>{title}</h3>
      <footer>
        <span>{minutes}</span>
        <span>{proof}</span>
        <strong>{xp}</strong>
      </footer>
    </article>
  );
}

function useClock() {
  const [time, setTime] = useState(() => formatTime(new Date()));
  useEffect(() => {
    const id = window.setInterval(() => setTime(formatTime(new Date())), 10000);
    return () => window.clearInterval(id);
  }, []);
  return time;
}

function formatTime(date: Date) {
  return date.toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" });
}

function Phone({
  time,
  tab,
  caption,
  children,
}: {
  time: string;
  tab?: number;
  caption: string;
  children: ReactNode;
}) {
  return (
    <figure className="device">
      <div className="bezel">
        <div className="glass">
          <div className="status">
            <span>{time}</span>
            <span className="sig" aria-hidden="true" />
          </div>
          <div className="glass-body">{children}</div>
          {tab !== undefined && (
            <div className="dock">
              {tabs.map((label, index) => (
                <span key={label} className={index === tab ? "on" : ""}>
                  <i />
                  {label}
                </span>
              ))}
            </div>
          )}
        </div>
      </div>
      <figcaption>{caption}</figcaption>
    </figure>
  );
}

function HomeScreen() {
  return (
    <div className="ui">
      <div className="ui-top">
        <strong>WHY NOT?</strong>
        <span className="bell" />
      </div>
      <p className="dim">Boa tarde</p>
      <h3>Ana</h3>
      <p className="lvl">Level 4</p>
      <div className="xp-bar"><i style={{ width: "60%" }} /></div>
      <p className="xp">420 / 700 XP</p>
      <div className="pair">
        <p><b>12</b><span>concluídas</span></p>
        <p><b>1</b><span>criadas</span></p>
      </div>
      <div className="ticket">
        <span>Exploração · Fácil</span>
        <strong>Ache um lugar novo</strong>
        <em>Esperando a sua decisão</em>
      </div>
      <div className="go">WHY NOT?</div>
      <p className="hint">Uma missão. Uma decisão.</p>
    </div>
  );
}

function MissionScreen() {
  return (
    <div className="ui">
      <p className="back">← Missão</p>
      <p className="tag">Exploração</p>
      <h3 className="title">Ache um lugar novo</h3>
      <div className="chips">
        <span>Fácil</span>
        <span>45 min</span>
        <span>Foto</span>
      </div>
      <p className="copy">Você tem 45 minutos. Encontre um lugar que nunca visitou e fotografe algo interessante.</p>
      <p className="reward">+50 XP</p>
      <div className="go slim">Aceitar</div>
      <div className="ghost">Ver mapa</div>
      <div className="ghost">Pular missão</div>
    </div>
  );
}

function MapScreen() {
  return (
    <div className="ui">
      <p className="back">← Mapa</p>
      <h3 className="title sm">Ache um lugar novo</h3>
      <div className="map" aria-hidden="true">
        <span className="you" />
        <span className="route" />
        <span className="pin" />
      </div>
      <div className="pair tight">
        <p><b>1,2 km</b><span>até o ponto</span></p>
        <p><b>18 min</b><span>a pé</span></p>
      </div>
      <div className="go slim">Comprovar</div>
    </div>
  );
}

function BadgesScreen() {
  const items = [
    ["Primeira Missão", "Conclua a primeira", true],
    ["10 Missões", "Conclua 10", false],
    ["Explorador", "3 de exploração", false],
    ["Mentor", "Vire mentor", false],
  ] as const;
  return (
    <div className="ui">
      <h3 className="title sm">Conquistas</h3>
      <p className="dim">1 de 7</p>
      <div className="badges">
        {items.map(([name, detail, on]) => (
          <div key={name} className={on ? "badge on" : "badge"}>
            <span />
            <p>
              <strong>{name}</strong>
              <em>{detail}</em>
            </p>
          </div>
        ))}
      </div>
    </div>
  );
}

export default function App() {
  const time = useClock();
  const [open, setOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 8);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  useEffect(() => {
    document.body.style.overflow = open ? "hidden" : "";
    return () => {
      document.body.style.overflow = "";
    };
  }, [open]);

  return (
    <>
      <header className={scrolled ? "header on" : "header"}>
        <div className="wrap topbar">
          <a className="brand" href="#topo" onClick={() => setOpen(false)}>
            <span className="mark"><img src="/logo.png" alt="WHY NOT?" /></span>
          </a>
          <nav className={open ? "nav open" : "nav"}>
            {nav.map((item) => (
              <a key={item.href} href={item.href} onClick={() => setOpen(false)}>{item.label}</a>
            ))}
            <a className="btn lime nav-only" href="#baixar" onClick={() => setOpen(false)}>Baixar o app</a>
          </nav>
          <a className="btn lime desk" href="#baixar">Baixar o app</a>
          <button className="burger" type="button" aria-expanded={open} aria-label={open ? "Fechar menu" : "Abrir menu"} onClick={() => setOpen((v) => !v)}>
            <i /><i />
          </button>
        </div>
      </header>

      <main id="topo">
        <section className="hero">
          <div className="wrap hero-grid">
            <div className="hero-main">
              <div className="logo-stage">
                <img src="/logo.png" alt="WHY NOT?" />
              </div>
              <p className="kicker">O app de missões</p>
              <h1>Sai da rotina<br />quando topa<span>.</span></h1>
              <p className="lede">Um desafio por vez, quase sempre para sair de casa. Você topa, vai, comprova e o XP sobe. Em casa, a missão é outra: ler a Bíblia, fazer um mexidão com o que já tem na geladeira.</p>
              <div className="actions">
                <a className="btn lime big" href="#baixar">Baixar o app</a>
                <a className="text" href="#app">Ver as telas</a>
              </div>
              <div className="stores">
                <a href={APP_STORE_URL} target="_blank" rel="noreferrer"><b>App Store</b><span>iPhone</span></a>
                <a href={PLAY_STORE_URL} target="_blank" rel="noreferrer"><b>Google Play</b><span>Android</span></a>
              </div>
            </div>
            <Phone time={time} tab={0} caption="Início">
              <HomeScreen />
            </Phone>
          </div>
        </section>

        <section id="app" className="band">
          <div className="wrap head">
            <p className="kicker">Por dentro</p>
            <h2>O app é preto, direto e cabe numa mão.</h2>
            <p>A home entrega a missão. O detalhe diz como comprovar. O mapa só aparece quando o lugar importa. As conquistas ficam no histórico.</p>
          </div>
          <div className="wrap phones">
            <Phone time={time} caption="Missão">
              <MissionScreen />
            </Phone>
            <Phone time={time} caption="Mapa">
              <MapScreen />
            </Phone>
            <Phone time={time} tab={3} caption="Conquistas">
              <BadgesScreen />
            </Phone>
          </div>
        </section>

        <section id="como" className="section">
          <div className="wrap head">
            <p className="kicker">Como funciona</p>
            <h2>Três passos. Nenhum feed.</h2>
          </div>
          <div className="wrap steps">
            {steps.map((step) => (
              <article key={step.n}>
                <span>{step.n}</span>
                <h3>{step.title}</h3>
                <p>{step.text}</p>
              </article>
            ))}
          </div>
        </section>

        <section id="missoes" className="section">
          <div className="wrap head">
            <p className="kicker">Catálogo</p>
            <h2>Quase tudo te tira de casa.</h2>
            <p>A missão típica é sair: um lugar novo, um balcão diferente, um banco de praça. Em casa entra pouca coisa, e bem concreta.</p>
          </div>
          <div className="wrap cards">
            <h3 className="group-title">Para sair de casa</h3>
            {outside.map((mission) => (
              <MissionCard key={mission[5]} mission={mission} />
            ))}
            <h3 className="group-title">Em casa, de vez em quando</h3>
            {home.map((mission) => (
              <MissionCard key={mission[5]} mission={mission} />
            ))}
          </div>
        </section>

        <section className="section">
          <div className="wrap numbers">
            <article><strong>10</strong><span>categorias</span><p>A maior parte coloca você na rua. As de casa são a exceção.</p></article>
            <article><strong>26</strong><span>missões para começar</span><p>Tempo, dificuldade e comprovação já definidos.</p></article>
            <article><strong>50–300</strong><span>XP por missão</span><p>Fácil 50, médio 100, difícil 200, mentor 300. No nível 12 a barra pede 1.500 XP.</p></article>
            <article><strong>1</strong><span>decisão por vez</span><p>Aceitar, comprovar ou pular. O resto espera.</p></article>
          </div>
        </section>

        <section className="section">
          <div className="wrap guard">
            <div>
              <p className="kicker">Limite</p>
              <h2>Desafio sim. Exposição, não.</h2>
            </div>
            <div>
              <p><strong>Texto revisado.</strong> Invasão, violência, arma, autolesão ou exposição de alguém sem consentimento não passa.</p>
              <p><strong>GPS só na hora.</strong> A localização é escolha. O mapa abre quando a missão pede lugar.</p>
              <p><strong>Sem palco.</strong> A prova costuma ser o lugar, o prato ou o papel. O rosto não precisa entrar.</p>
            </div>
          </div>
        </section>

        <section id="mentor" className="section">
          <div className="wrap head">
            <p className="kicker">Mentor</p>
            <h2>Quem topa também desafia.</h2>
          </div>
          <div className="wrap prices">
            <article>
              <span>Premium</span>
              <strong>R$ 39,90</strong>
              <p>Entra como Mentor WHY NOT e publica missão para a comunidade.</p>
            </article>
            <article className="hot">
              <span>Sorteio</span>
              <strong>10%</strong>
              <p>Uma vez por mês, entre quem está ativo. Sem repetir a mesma pessoa.</p>
            </article>
            <article>
              <span>Pulo</span>
              <strong>R$ 1,99</strong>
              <p>Passa a missão da vez e recebe outra. Fica no histórico.</p>
            </article>
          </div>
        </section>

        <section id="baixar" className="closer">
          <div className="wrap closer-box">
            <img src="/logo.png" alt="WHY NOT?" />
            <div>
              <p className="kicker">iPhone e Android</p>
              <h2>Topa<span>?</span></h2>
              <p>Baixa, escolhe o ritmo e espera a próxima missão.</p>
              <div className="actions">
                <a className="btn dark" href={APP_STORE_URL} target="_blank" rel="noreferrer">App Store</a>
                <a className="btn dark" href={PLAY_STORE_URL} target="_blank" rel="noreferrer">Google Play</a>
              </div>
            </div>
          </div>
        </section>
      </main>

      <footer>
        <div className="wrap foot">
          <a className="brand" href="#topo"><span className="mark"><img src="/logo.png" alt="WHY NOT?" /></span></a>
          <span>Uma missão. Uma decisão.</span>
          <span>© {new Date().getFullYear()}</span>
        </div>
      </footer>
    </>
  );
}
