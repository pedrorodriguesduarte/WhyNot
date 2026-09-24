import { useEffect, useState, type ReactNode } from "react";
import { APP_STORE_URL, PLAY_STORE_URL } from "./links";

const nav = [
  { href: "#app", label: "O app" },
  { href: "#nivel", label: "Nível" },
  { href: "#como", label: "Como funciona" },
  { href: "#mentor", label: "Mentor" },
];

const levels = [
  { name: "Fácil", xp: "50 XP", text: "Um gesto curto. Uma prova clara." },
  { name: "Médio", xp: "100 XP", text: "Sai do caminho de sempre." },
  { name: "Difícil", xp: "200 XP", text: "Dois pontos. Mais tempo. Mais XP." },
];

const steps = [
  { n: "01", title: "Pede", text: "A missão não aparece sozinha. Você escolhe se vem do app ou de um mentor." },
  { n: "02", title: "Ajusta", text: "No app, define o nível, o tempo e o lugar. Aí sim a missão existe." },
  { n: "03", title: "Prova", text: "Foto ou vídeo. O XP só entra depois que um mentor valida." },
];

const missions = [
  ["Rua", "Médio", "15 min", "Uma rua que você não conhece"],
  ["Casa", "Fácil", "10 min", "Uma página em voz alta"],
  ["Parque", "Difícil", "20 min", "Dois cantos do mesmo parque"],
  ["Café", "Fácil", "8 min", "O balcão que você nunca usa"],
];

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

function Logo() {
  return (
    <span className="logo">
      <img src="/logo.svg" alt="" width={28} height={28} />
      <span>WHY NOT?</span>
    </span>
  );
}

function Phone({ time, children, caption }: { time: string; children: ReactNode; caption: string }) {
  return (
    <figure className="device">
      <div className="bezel">
        <div className="glass">
          <div className="status">
            <span>{time}</span>
            <span className="island" />
            <span className="sig" aria-hidden="true" />
          </div>
          {children}
        </div>
      </div>
      <figcaption>{caption}</figcaption>
    </figure>
  );
}

function HomePreview() {
  return (
    <div className="screen">
      <div className="who">
        <div className="avatar">L<span>3</span></div>
        <div>
          <p>Boa tarde</p>
          <strong>Leo</strong>
          <em>@leo</em>
        </div>
      </div>
      <div className="lane">
        <div className="lane-top"><span>Nível 3</span><span>300 / 600 XP</span></div>
        <div className="track"><div className="fill" /></div>
      </div>
      <button className="cta" type="button">Solicitar missão</button>
      <div className="drop">
        <span>Pronto</span>
        <strong>O mundo espera.</strong>
        <p>Pede um drop. O app ou um mentor escolhe o resto.</p>
      </div>
    </div>
  );
}

function RequestPreview() {
  return (
    <div className="screen sheet">
      <p className="eyebrow">Missão do app</p>
      <h3>Qual o nível?</h3>
      <div className="levels">
        <span>Fácil</span>
        <span className="on">Médio</span>
        <span>Difícil</span>
      </div>
      <p className="eyebrow">Quanto tempo você tem?</p>
      <div className="times">
        <span>5</span><span className="on">10</span><span>15</span><span>20</span>
      </div>
      <p className="eyebrow">Onde você está?</p>
      <div className="places">
        <span className="on">Rua</span><span>Casa</span><span>Parque</span><span>Café</span>
      </div>
      <button className="cta" type="button">Gerar missão</button>
    </div>
  );
}

export default function App() {
  const time = useClock();
  const [open, setOpen] = useState(false);

  useEffect(() => {
    document.body.style.overflow = open ? "hidden" : "";
    return () => {
      document.body.style.overflow = "";
    };
  }, [open]);

  return (
    <>
      <header className="header">
        <div className="wrap bar">
          <a className="brand" href="#topo" onClick={() => setOpen(false)}>
            <Logo />
          </a>
          <nav className={open ? "nav open" : "nav"}>
            {nav.map((item) => (
              <a key={item.href} href={item.href} onClick={() => setOpen(false)}>{item.label}</a>
            ))}
            <a className="lime nav-cta" href="#baixar" onClick={() => setOpen(false)}>Baixar</a>
          </nav>
          <a className="lime desk" href="#baixar">Baixar</a>
          <button className={open ? "burger on" : "burger"} type="button" aria-expanded={open} aria-label={open ? "Fechar menu" : "Abrir menu"} onClick={() => setOpen((value) => !value)}>
            <span /><span /><span />
          </button>
        </div>
      </header>

      <main id="topo">
        <section className="hero">
          <div className="glow" aria-hidden="true" />
          <div className="wrap hero-grid">
            <div>
              <p className="kicker">Missões no mundo real</p>
              <h1>Pede a missão.<br />Escolhe o nível.</h1>
              <p className="lede">Nada aparece na home antes do pedido. Se a missão vier do app, você define dificuldade, tempo e lugar. O XP espera a validação de um mentor.</p>
              <div className="actions">
                <a className="lime big" href="#baixar">Baixar o app</a>
                <a className="quiet" href="#nivel">Ver os níveis</a>
              </div>
            </div>
            <Phone time={time} caption="Início, antes do pedido">
              <HomePreview />
            </Phone>
          </div>
        </section>

        <section id="nivel" className="section">
          <div className="wrap split">
            <div>
              <p className="kicker">Missão do app</p>
              <h2>O nível é escolha sua.</h2>
              <p className="lede">Fácil, médio ou difícil. O tempo e o lugar vêm junto. A missão gerada respeita esse nível.</p>
              <div className="level-list">
                {levels.map((level) => (
                  <article key={level.name}>
                    <strong>{level.name}</strong>
                    <span>{level.xp}</span>
                    <p>{level.text}</p>
                  </article>
                ))}
              </div>
            </div>
            <Phone time={time} caption="Pedido">
              <RequestPreview />
            </Phone>
          </div>
        </section>

        <section id="como" className="section tight">
          <div className="wrap">
            <p className="kicker">Como funciona</p>
            <h2>Três gestos.</h2>
            <div className="steps">
              {steps.map((step) => (
                <article key={step.n}>
                  <span>{step.n}</span>
                  <h3>{step.title}</h3>
                  <p>{step.text}</p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section id="app" className="section">
          <div className="wrap">
            <p className="kicker">Exemplos</p>
            <h2>O lugar muda. O nível também.</h2>
            <div className="tickets">
              {missions.map(([place, level, minutes, title]) => (
                <article key={title}>
                  <header>
                    <span>{place}</span>
                    <span>{level}</span>
                  </header>
                  <h3>{title}</h3>
                  <footer>{minutes}</footer>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section id="mentor" className="section tight">
          <div className="wrap mentor">
            <div>
              <p className="kicker">Mentor</p>
              <h2>A prova não se valida sozinha.</h2>
              <p className="lede">Quem é mentor vê o nome, a missão e a foto ou o vídeo. Cinco validações por dia. Premium ou sorteio mensal.</p>
            </div>
            <div className="prices">
              <article>
                <span>Premium</span>
                <strong>R$ 39,90</strong>
                <p>Publica missão e entra na fila de validação.</p>
              </article>
              <article>
                <span>Pular</span>
                <strong>R$ 1,99</strong>
                <p>Encerra essa missão e volta para a home.</p>
              </article>
            </div>
          </div>
        </section>

        <section id="baixar" className="closer">
          <div className="wrap closer-box">
            <p className="kicker">iPhone e Android</p>
            <h2>Topa?</h2>
            <div className="actions">
              <a className="store" href={APP_STORE_URL} target="_blank" rel="noreferrer">App Store</a>
              <a className="store" href={PLAY_STORE_URL} target="_blank" rel="noreferrer">Google Play</a>
            </div>
          </div>
        </section>
      </main>

      <footer>
        <div className="wrap foot">
          <Logo />
          <span>A missão só existe depois do pedido.</span>
        </div>
      </footer>
    </>
  );
}
