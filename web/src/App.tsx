import { useEffect, useState, type CSSProperties, type ReactNode } from "react";
import { APP_STORE_URL, PLAY_STORE_URL } from "./links";

const nav = [
  { href: "#nivel", label: "Nível" },
  { href: "#como", label: "Como funciona" },
  { href: "#exemplos", label: "Exemplos" },
  { href: "#mentor", label: "Mentor" },
];

const levels = [
  { name: "Fácil", xp: 50, minutes: "5–10 min", text: "Um gesto curto. Uma prova clara." },
  { name: "Médio", xp: 100, minutes: "10–15 min", text: "Sai do caminho de sempre." },
  { name: "Difícil", xp: 200, minutes: "15–20 min", text: "Dois pontos. Mais tempo. Mais XP." },
];

const steps = [
  { n: "01", title: "Pede", text: "A missão não aparece sozinha. Você escolhe se vem do app ou de um mentor." },
  { n: "02", title: "Ajusta", text: "No app, define o nível, o tempo e o lugar. Aí sim a missão existe." },
  { n: "03", title: "Prova", text: "Foto ou vídeo. O XP só entra depois que alguém da comunidade valida." },
];

const missions = [
  { place: "Rua", level: "Médio", minutes: "15 min", title: "Uma rua que você não conhece", code: "014" },
  { place: "Casa", level: "Fácil", minutes: "10 min", title: "Uma página em voz alta", code: "027" },
  { place: "Parque", level: "Difícil", minutes: "20 min", title: "Dois cantos do mesmo parque", code: "031" },
  { place: "Café", level: "Fácil", minutes: "8 min", title: "O balcão que você nunca usa", code: "042" },
];

const facts = [
  { value: "3", label: "níveis" },
  { value: "10", label: "lugares" },
  { value: "0", label: "na home" },
];

const delay = (index: number) => ({ "--d": index }) as CSSProperties;

function Logo() {
  return (
    <span className="logo">
      <img src="/logo.svg" alt="" width={28} height={28} />
      <span>WHY NOT?</span>
    </span>
  );
}

function StatusIcons() {
  return (
    <span className="ios-icons" aria-hidden="true">
      <svg width="17" height="11" viewBox="0 0 17 11" fill="currentColor">
        <rect x="0" y="7" width="3" height="4" rx="0.7" />
        <rect x="4.6" y="4.8" width="3" height="6.2" rx="0.7" />
        <rect x="9.2" y="2.4" width="3" height="8.6" rx="0.7" />
        <rect x="13.8" y="0" width="3" height="11" rx="0.7" />
      </svg>
      <svg width="15" height="11" viewBox="0 0 15 11" fill="currentColor">
        <path d="M7.5 2.3c2 0 3.8.7 5.2 2l1.1-1.1A9 9 0 0 0 7.5.7 9 9 0 0 0 1.2 3.2l1.1 1.1a7.4 7.4 0 0 1 5.2-2Z" />
        <path d="M7.5 5.4c1.2 0 2.2.4 3 1.1l1.1-1.1a5.8 5.8 0 0 0-8.2 0l1.1 1.1c.8-.7 1.8-1.1 3-1.1Z" />
        <path d="M7.5 8.4c.4 0 .8.1 1 .4L7.5 10.6 6.5 8.8c.2-.3.6-.4 1-.4Z" />
      </svg>
      <svg width="25" height="11" viewBox="0 0 25 11" fill="currentColor">
        <rect x="0.6" y="0.6" width="20.8" height="9.8" rx="2.8" fill="none" stroke="currentColor" strokeOpacity="0.4" strokeWidth="1.1" />
        <rect x="2.1" y="2.1" width="17.8" height="6.8" rx="1.6" />
        <path d="M22.8 3.7v3.6c.7-.3 1.2-1 1.2-1.8s-.5-1.5-1.2-1.8Z" fillOpacity="0.45" />
      </svg>
    </span>
  );
}

function Phone({ children, label }: { children: ReactNode; label: string }) {
  return (
    <figure className="device reveal" aria-label={label}>
      <div className="tilt">
        <div className="iphone">
          <span className="rail rail-l" aria-hidden="true" />
          <span className="rail rail-r" aria-hidden="true" />
          <span className="key key-action" aria-hidden="true" />
          <span className="key key-up" aria-hidden="true" />
          <span className="key key-down" aria-hidden="true" />
          <span className="key key-power" aria-hidden="true" />
          <span className="key key-cam" aria-hidden="true" />
          <div className="shell">
            <span className="ant ant-t" aria-hidden="true" />
            <span className="ant ant-b" aria-hidden="true" />
            <div className="bezel">
              <div className="lcd">
                <span className="island" aria-hidden="true">
                  <i className="mic" />
                  <i className="lens" />
                </span>
                <div className="status">
                  <span className="clock">09:46</span>
                  <StatusIcons />
                </div>
                {children}
                <nav className="dock" aria-hidden="true">
                  <span className="on">Início</span>
                  <span>Explorar</span>
                  <b>+</b>
                  <span>Medalhas</span>
                  <span>Você</span>
                </nav>
                <span className="home-bar" aria-hidden="true" />
                <span className="glare" aria-hidden="true" />
              </div>
            </div>
          </div>
        </div>
      </div>
      <span className="floor" aria-hidden="true" />
    </figure>
  );
}

function HomePreview() {
  return (
    <div className="app">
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
      <span className="app-cta">Solicitar missão</span>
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
    <div className="app sheet">
      <p className="eyebrow">Missão do app</p>
      <h3>Qual o nível?</h3>
      <div className="chips">
        <span>Fácil</span>
        <span className="on">Médio</span>
        <span>Difícil</span>
      </div>
      <p className="eyebrow">Quanto tempo você tem?</p>
      <div className="chips">
        <span>5</span><span className="on">10</span><span>15</span><span>20</span>
      </div>
      <p className="eyebrow">Onde você está?</p>
      <div className="chips">
        <span className="on">Rua</span><span>Casa</span><span>Parque</span><span>Café</span>
      </div>
      <span className="app-cta">Gerar missão</span>
    </div>
  );
}

function SectionHead({ kicker, title, text }: { kicker: string; title: string; text?: string }) {
  return (
    <header className="section-head reveal">
      <p className="kicker">{kicker}</p>
      <h2>{title}</h2>
      {text ? <p className="lede">{text}</p> : null}
    </header>
  );
}

export default function App() {
  const [open, setOpen] = useState(false);

  useEffect(() => {
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduce) {
      document.querySelectorAll(".reveal").forEach((node) => node.classList.add("show"));
      return;
    }

    let frame = 0;
    const paint = () => {
      frame = 0;
      const height = window.innerHeight;
      document.querySelectorAll<HTMLElement>(".reveal:not(.show)").forEach((node) => {
        const box = node.getBoundingClientRect();
        if (box.top < height * 0.88 && box.bottom > 0) node.classList.add("show");
      });
      document.querySelectorAll<HTMLElement>(".tilt").forEach((tilt) => {
        const box = tilt.getBoundingClientRect();
        const offset = Math.max(-1, Math.min(1, (box.top + box.height / 2 - height / 2) / height));
        tilt.style.setProperty("--scroll-y", (offset * -14).toFixed(2));
        tilt.style.setProperty("--scroll-x", (3 + offset * 3).toFixed(2));
      });
      document.documentElement.style.setProperty("--scroll", String(window.scrollY));
    };
    const onScroll = () => {
      if (!frame) frame = window.requestAnimationFrame(paint);
    };

    const fine = window.matchMedia("(hover: hover) and (pointer: fine)").matches;
    const onPointer = (event: PointerEvent) => {
      const card = (event.target as HTMLElement).closest<HTMLElement>("[data-tilt]");
      if (!card) return;
      const box = card.getBoundingClientRect();
      const x = (event.clientX - box.left) / box.width;
      const y = (event.clientY - box.top) / box.height;
      card.style.setProperty("--rx", ((0.5 - y) * 4).toFixed(2));
      card.style.setProperty("--ry", ((x - 0.5) * 5).toFixed(2));
      card.style.setProperty("--mx", `${(x * 100).toFixed(1)}%`);
      card.style.setProperty("--my", `${(y * 100).toFixed(1)}%`);
    };
    const onLeave = (event: PointerEvent) => {
      const card = (event.target as HTMLElement).closest<HTMLElement>("[data-tilt]");
      if (!card || card.contains(event.relatedTarget as Node | null)) return;
      card.style.setProperty("--rx", "0");
      card.style.setProperty("--ry", "0");
    };

    paint();
    window.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", onScroll);
    if (fine) {
      document.addEventListener("pointermove", onPointer);
      document.addEventListener("pointerout", onLeave);
    }
    return () => {
      window.removeEventListener("scroll", onScroll);
      window.removeEventListener("resize", onScroll);
      document.removeEventListener("pointermove", onPointer);
      document.removeEventListener("pointerout", onLeave);
      if (frame) window.cancelAnimationFrame(frame);
    };
  }, []);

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
            <a className="btn btn-lime nav-cta" href="#baixar" onClick={() => setOpen(false)}>Baixar</a>
          </nav>
          <a className="btn btn-lime btn-sm desk" href="#baixar">Baixar</a>
          <button className={open ? "burger on" : "burger"} type="button" aria-expanded={open} aria-label={open ? "Fechar menu" : "Abrir menu"} onClick={() => setOpen((value) => !value)}>
            <span /><span /><span />
          </button>
        </div>
      </header>

      <main id="topo">
        <section className="hero">
          <div className="aura" aria-hidden="true" />
          <div className="grid-floor" aria-hidden="true" />
          <div className="wrap hero-grid">
            <div className="hero-copy">
              <p className="badge reveal"><span className="dot" />Missões no mundo real</p>
              <h1 className="reveal" style={delay(1)}>Pede a missão.<br /><span>Escolhe o nível.</span></h1>
              <p className="lede reveal" style={delay(2)}>Nada aparece na home antes do pedido. Se a missão vier do app, você define dificuldade, tempo e lugar. O XP espera a validação da comunidade.</p>
              <div className="actions reveal" style={delay(3)}>
                <a className="btn btn-lime" href="#baixar">Baixar o app</a>
                <a className="btn btn-glass" href="#nivel">Ver os níveis</a>
              </div>
              <dl className="facts reveal" style={delay(4)}>
                {facts.map((fact) => (
                  <div key={fact.label}>
                    <dt>{fact.value}</dt>
                    <dd>{fact.label}</dd>
                  </div>
                ))}
              </dl>
            </div>
            <Phone label="Tela inicial do app antes do pedido">
              <HomePreview />
            </Phone>
          </div>
        </section>

        <section id="nivel" className="section">
          <div className="wrap split">
            <Phone label="Tela de pedido de missão">
              <RequestPreview />
            </Phone>
            <div>
              <SectionHead
                kicker="Missão do app"
                title="O nível é escolha sua."
                text="Fácil, médio ou difícil. O tempo e o lugar vêm junto. A missão gerada respeita esse nível."
              />
              <div className="levels">
                {levels.map((level, index) => (
                  <article key={level.name} className="card level reveal" data-tilt style={delay(index)}>
                    <div className="level-top">
                      <strong>{level.name}</strong>
                      <span>{level.xp} XP</span>
                    </div>
                    <div className="meter"><i style={{ width: `${(level.xp / 200) * 100}%` }} /></div>
                    <p>{level.text}</p>
                    <small>{level.minutes}</small>
                  </article>
                ))}
              </div>
            </div>
          </div>
        </section>

        <section id="como" className="section">
          <div className="wrap">
            <SectionHead kicker="Como funciona" title="Três gestos." />
            <ol className="steps">
              {steps.map((step, index) => (
                <li key={step.n} className="card step reveal" data-tilt style={delay(index)}>
                  <span className="step-n">{step.n}</span>
                  <h3>{step.title}</h3>
                  <p>{step.text}</p>
                </li>
              ))}
            </ol>
          </div>
        </section>

        <section id="exemplos" className="section">
          <div className="wrap">
            <SectionHead kicker="Exemplos" title="O lugar muda. O nível também." />
            <div className="tickets">
              {missions.map((mission, index) => (
                <article key={mission.code} className="ticket reveal" data-tilt style={delay(index)}>
                  <header>
                    <span>{mission.place}</span>
                    <span className="tag">{mission.level}</span>
                  </header>
                  <h3>{mission.title}</h3>
                  <footer>
                    <span>{mission.minutes}</span>
                    <span>#{mission.code}</span>
                  </footer>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section id="mentor" className="section">
          <div className="wrap mentor">
            <SectionHead
              kicker="Mentor"
              title="Mentor cria o desafio."
              text="Premium ou sorteio mensal. O mentor publica a missão. Qualquer pessoa valida a prova. Não precisa ser mentor e não existe cota."
            />
            <div className="prices">
              <article className="card price featured reveal" data-tilt>
                <span className="price-label">Premium</span>
                <strong>R$ 39,90<small>/mês</small></strong>
                <p>Publica desafios para a comunidade.</p>
              </article>
              <article className="card price reveal" data-tilt style={delay(1)}>
                <span className="price-label">Pular</span>
                <strong>R$ 1,99</strong>
                <p>Encerra essa missão e volta para a home.</p>
              </article>
            </div>
          </div>
        </section>

        <section id="baixar" className="closer">
          <div className="wrap">
            <div className="closer-box reveal">
              <div>
                <p className="kicker">iPhone e Android</p>
                <h2>Topa?</h2>
                <p className="lede">Baixe, peça a primeira missão e veja onde ela leva.</p>
              </div>
              <div className="actions">
                <a className="btn btn-lime btn-lg" href={APP_STORE_URL} target="_blank" rel="noreferrer">App Store</a>
                <a className="btn btn-glass btn-lg" href={PLAY_STORE_URL} target="_blank" rel="noreferrer">Google Play</a>
              </div>
            </div>
          </div>
        </section>
      </main>

      <footer className="footer">
        <div className="wrap foot">
          <Logo />
          <span>A missão só existe depois do pedido.</span>
        </div>
      </footer>
    </>
  );
}
